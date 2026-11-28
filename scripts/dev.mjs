import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { startStaticServer } from './static-server.mjs';
import { rootDir, syncEnv } from './sync-env.mjs';
import { spawnSwift } from './win-env.mjs';

const buildDir = path.join(rootDir, 'Build');
const tailwindBin = path.join(rootDir, 'node_modules', '@tailwindcss', 'cli', 'dist', 'index.mjs');

function runCommand(command, args) {
  return new Promise((resolve, reject) => {
    const child = spawn(command, args, {
      cwd: rootDir,
      stdio: 'inherit',
      env: process.env,
    });

    child.on('error', reject);
    child.on('exit', (code) => {
      if (code === 0) {
        resolve();
      } else {
        reject(new Error(`${command} ${args.join(' ')} exited with code ${code}`));
      }
    });
  });
}

function runSwift(args) {
  return new Promise((resolve, reject) => {
    const child = spawnSwift(args, { cwd: rootDir });
    child.on('error', reject);
    child.on('exit', (code) => {
      if (code === 0) {
        resolve();
      } else {
        reject(new Error(`swift ${args.join(' ')} exited with code ${code}`));
      }
    });
  });
}

async function buildCSS() {
  await runCommand(process.execPath, [
    tailwindBin,
    '-i',
    './src/styles/global.css',
    '-o',
    './Assets/css/tailwind.css',
    '--minify',
  ]);
}

async function buildSite({ cssOnly = false } = {}) {
  const env = syncEnv();
  await buildCSS();
  if (!cssOnly) {
    await runSwift(['run', 'App']);
  } else if (fs.existsSync(path.join(buildDir, 'css'))) {
    fs.copyFileSync(
      path.join(rootDir, 'Assets', 'css', 'tailwind.css'),
      path.join(buildDir, 'css', 'tailwind.css')
    );
  }
  return env;
}

let isBuilding = false;
let pendingBuild = null;

async function triggerRebuild(reason, cssOnly = false) {
  if (isBuilding) {
    pendingBuild = { reason, cssOnly: pendingBuild ? pendingBuild.cssOnly && cssOnly : cssOnly };
    return;
  }

  isBuilding = true;
  console.log(`[dev] Rebuilding (${reason})...`);
  try {
    await buildSite({ cssOnly });
    console.log('[dev] Rebuild complete.');
  } catch (error) {
    console.error(`[dev] Rebuild failed: ${error.message}`);
  } finally {
    isBuilding = false;
    if (pendingBuild) {
      const next = pendingBuild;
      pendingBuild = null;
      await triggerRebuild(next.reason, next.cssOnly);
    }
  }
}

function watchTargets() {
  const targets = [
    { dir: path.join(rootDir, 'Sources'), cssOnly: false },
    { dir: path.join(rootDir, 'Content'), cssOnly: false },
    { dir: path.join(rootDir, 'src', 'styles'), cssOnly: true },
    { dir: path.join(rootDir, '.env'), cssOnly: false },
  ];

  let timer = null;

  for (const target of targets) {
    if (!fs.existsSync(target.dir)) continue;

    const isDir = fs.statSync(target.dir).isDirectory();
    fs.watch(target.dir, { recursive: isDir }, (_eventType, filename) => {
      if (filename && filename.endsWith('GeneratedEnv.swift')) return;

      clearTimeout(timer);
      timer = setTimeout(() => {
        const label = filename
          ? `${path.basename(target.dir)}/${filename}`
          : path.basename(target.dir);
        void triggerRebuild(label, target.cssOnly);
      }, 200);
    });
  }
}

async function main() {
  const env = await buildSite();
  const server = startStaticServer({
    buildDir,
    port: env.PORT,
    host: '0.0.0.0',
    label: 'dev',
  });

  watchTargets();

  const shutdown = () => {
    server.close(() => process.exit(0));
  };

  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);
}

main().catch((error) => {
  console.error(`[dev] Startup failed: ${error.message}`);
  process.exit(1);
});
