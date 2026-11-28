import fs from 'node:fs';
import path from 'node:path';
import { startStaticServer } from './static-server.mjs';
import { loadValidatedEnv, rootDir } from './sync-env.mjs';
import { applyWindowsBuildEnv } from './win-env.mjs';

applyWindowsBuildEnv({ silent: true });

const env = loadValidatedEnv();
const buildDir = path.join(rootDir, 'Build');

if (!fs.existsSync(buildDir)) {
  console.error('[preview] Build/ directory not found. Run `npm run build` first.');
  process.exit(1);
}

const server = startStaticServer({
  buildDir,
  port: env.PORT,
  host: '0.0.0.0',
  label: 'preview',
});

const shutdown = () => {
  server.close(() => process.exit(0));
};

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
