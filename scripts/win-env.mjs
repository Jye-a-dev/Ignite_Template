import { execFileSync, spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const TARGET_ENV_KEYS = new Set([
  'INCLUDE',
  'LIB',
  'LIBPATH',
  'PATH',
  'WindowsSdkDir',
  'WindowsSDKVersion',
  'UniversalCRTSdkDir',
  'UCRTVersion',
  'VCToolsInstallDir',
]);

const WINDOWS_ONLY_ENV_KEYS = [
  'SDKROOT',
  'SWIFTFLAGS',
  'INCLUDE',
  'LIB',
  'LIBPATH',
  'WindowsSdkDir',
  'WindowsSDKVersion',
  'UniversalCRTSdkDir',
  'UCRTVersion',
  'VCToolsInstallDir',
];

let cachedApplied = false;
let cachedWslSwiftAvailable = null;

function findVsWhere() {
  const candidates = [
    path.join(
      process.env['ProgramFiles(x86)'] ?? 'C:\\Program Files (x86)',
      'Microsoft Visual Studio',
      'Installer',
      'vswhere.exe'
    ),
    path.join(
      process.env.ProgramFiles ?? 'C:\\Program Files',
      'Microsoft Visual Studio',
      'Installer',
      'vswhere.exe'
    ),
  ];

  return candidates.find((candidate) => fs.existsSync(candidate)) ?? null;
}

export function findVcvars64() {
  const vswherePath = findVsWhere();
  if (vswherePath) {
    try {
      const installPath = execFileSync(
        vswherePath,
        [
          '-latest',
          '-products',
          '*',
          '-requires',
          'Microsoft.VisualStudio.Component.VC.Tools.x86.x64',
          '-property',
          'installationPath',
        ],
        { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }
      ).trim();

      if (installPath) {
        const candidate = path.join(installPath, 'VC', 'Auxiliary', 'Build', 'vcvars64.bat');
        if (fs.existsSync(candidate)) {
          return candidate;
        }
      }
    } catch {
      // Fall through to static probe paths
    }
  }

  const staticCandidates = [
    'D:\\Visual Studio\\VC\\Auxiliary\\Build\\vcvars64.bat',
    'C:\\Program Files\\Microsoft Visual Studio\\2022\\Community\\VC\\Auxiliary\\Build\\vcvars64.bat',
    'C:\\Program Files\\Microsoft Visual Studio\\2022\\BuildTools\\VC\\Auxiliary\\Build\\vcvars64.bat',
    'C:\\Program Files (x86)\\Microsoft Visual Studio\\2022\\BuildTools\\VC\\Auxiliary\\Build\\vcvars64.bat',
  ];

  return staticCandidates.find((candidate) => fs.existsSync(candidate)) ?? null;
}

export function toWslPath(windowsPath) {
  return path
    .resolve(windowsPath)
    .replace(/^([A-Za-z]):/, (_match, drive) => `/mnt/${drive.toLowerCase()}`)
    .replace(/\\/g, '/');
}

export function hasWslUbuntuSwift() {
  if (process.platform !== 'win32') return false;
  if (cachedWslSwiftAvailable !== null) return cachedWslSwiftAvailable;

  try {
    execFileSync(
      'wsl.exe',
      [
        '-d',
        'Ubuntu',
        '-e',
        'bash',
        '-c',
        '[ -f "$HOME/.local/share/swiftly/env.sh" ] && source "$HOME/.local/share/swiftly/env.sh"; command -v swift >/dev/null 2>&1',
      ],
      { stdio: 'ignore' }
    );
    cachedWslSwiftAvailable = true;
  } catch {
    cachedWslSwiftAvailable = false;
  }

  return cachedWslSwiftAvailable;
}

function mergePath(existingPath, incomingPath) {
  const currentEntries = (existingPath ?? '').split(';').filter(Boolean);
  const incomingEntries = (incomingPath ?? '').split(';').filter(Boolean);
  const seen = new Set(currentEntries.map((entry) => entry.toLowerCase()));
  const merged = [...currentEntries];

  for (const entry of incomingEntries) {
    const key = entry.toLowerCase();
    if (!seen.has(key)) {
      seen.add(key);
      merged.push(entry);
    }
  }

  return merged.join(';');
}

/**
 * Returns a sanitized environment object for spawning `swift`.
 * On Linux/WSL2/macOS, strips Windows toolchain variables that could leak via WSLENV.
 */
export function buildSwiftSpawnEnv(baseEnv = process.env) {
  if (process.platform === 'win32') {
    return baseEnv;
  }

  const sanitized = { ...baseEnv };
  for (const key of Object.keys(sanitized)) {
    if (WINDOWS_ONLY_ENV_KEYS.some((w) => w.toLowerCase() === key.toLowerCase())) {
      delete sanitized[key];
    }
  }
  return sanitized;
}

/**
 * Loads MSVC + Windows SDK environment variables from `vcvars64.bat` on Windows.
 * Falls back cleanly to WSL2 Ubuntu when MSVC is absent and WSL2 Swift is available.
 */
export function applyWindowsBuildEnv({ silent = false } = {}) {
  if (process.platform !== 'win32' || cachedApplied) {
    return { applied: false, vcvarsPath: null, useWsl: false };
  }

  const vcvarsPath = findVcvars64();
  if (!vcvarsPath) {
    const useWsl = hasWslUbuntuSwift();
    if (!silent) {
      if (useWsl) {
        console.log('[win-env] MSVC not found; routing Swift commands to WSL2 Ubuntu.');
      } else {
        console.warn(
          '[win-env] vcvars64.bat not found (missing MSVC C++ Build Tools / Windows SDK).'
        );
      }
    }
    return { applied: false, vcvarsPath: null, useWsl };
  }

  const output = execFileSync('cmd.exe', ['/d', '/s', '/c', `"${vcvarsPath}" >nul 2>&1 && set`], {
    encoding: 'utf8',
    maxBuffer: 1024 * 1024 * 4,
  });

  for (const line of output.split(/\r?\n/)) {
    const eqIndex = line.indexOf('=');
    if (eqIndex <= 0) continue;

    const rawKey = line.slice(0, eqIndex);
    const value = line.slice(eqIndex + 1);
    const matchedKey = [...TARGET_ENV_KEYS].find(
      (target) => target.toLowerCase() === rawKey.toLowerCase()
    );

    if (!matchedKey) continue;

    if (matchedKey === 'PATH') {
      const pathKey = Object.keys(process.env).find((k) => k.toLowerCase() === 'path') ?? 'PATH';
      process.env[pathKey] = mergePath(process.env[pathKey], value);
    } else {
      process.env[matchedKey] = value;
    }
  }

  cachedApplied = true;
  return { applied: true, vcvarsPath, useWsl: false };
}

/**
 * Spawns `swift` natively, or inside WSL2 Ubuntu when running on Windows without MSVC.
 */
export function spawnSwift(args, { cwd, silent = false } = {}) {
  const { useWsl } = applyWindowsBuildEnv({ silent });

  if (useWsl) {
    const wslCwd = toWslPath(cwd);
    const wslScript =
      '[ -f "$HOME/.local/share/swiftly/env.sh" ] && source "$HOME/.local/share/swiftly/env.sh"; cd "$1" && shift && exec swift "$@"';
    return spawn('wsl.exe', ['-d', 'Ubuntu', '-e', 'bash', '-c', wslScript, '_', wslCwd, ...args], {
      cwd,
      stdio: 'inherit',
      env: process.env,
    });
  }

  return spawn('swift', args, {
    cwd,
    stdio: 'inherit',
    env: buildSwiftSpawnEnv(process.env),
  });
}
