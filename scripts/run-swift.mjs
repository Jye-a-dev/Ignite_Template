import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { spawnSwift } from './win-env.mjs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const rootDir = path.resolve(__dirname, '..');

const swiftArgs = process.argv.slice(2);
if (swiftArgs.length === 0) {
  console.error('[run-swift] No Swift arguments provided.');
  process.exit(1);
}

const child = spawnSwift(swiftArgs, { cwd: rootDir });

child.on('error', (error) => {
  console.error(`[run-swift] Failed to launch swift: ${error.message}`);
  process.exit(1);
});

child.on('exit', (code) => {
  process.exit(code ?? 1);
});
