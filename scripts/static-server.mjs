import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';

const MIME_TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.gif': 'image/gif',
  '.webp': 'image/webp',
  '.ico': 'image/x-icon',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.ttf': 'font/ttf',
  '.xml': 'application/xml; charset=utf-8',
  '.txt': 'text/plain; charset=utf-8',
};

function resolveFilePath(buildDir, requestPath) {
  const cleanPath = decodeURIComponent(requestPath.split('?')[0] ?? '/');
  const normalized = path.posix.normalize(cleanPath).replace(/^\/+/, '');
  const candidate = path.resolve(buildDir, normalized);

  if (!candidate.startsWith(buildDir)) {
    return null;
  }

  const possibilities = [candidate, path.join(candidate, 'index.html'), `${candidate}.html`];

  for (const target of possibilities) {
    if (fs.existsSync(target) && fs.statSync(target).isFile()) {
      return target;
    }
  }

  return null;
}

export function startStaticServer({ buildDir, port, host = '0.0.0.0', label = 'server' }) {
  const resolvedBuildDir = path.resolve(buildDir);

  const server = http.createServer((req, res) => {
    const urlPath = req.url ?? '/';
    const filePath = resolveFilePath(resolvedBuildDir, urlPath);

    if (filePath) {
      const ext = path.extname(filePath).toLowerCase();
      res.writeHead(200, {
        'Content-Type': MIME_TYPES[ext] ?? 'application/octet-stream',
        'Cache-Control': 'no-cache',
      });
      fs.createReadStream(filePath).pipe(res);
      return;
    }

    const notFoundPath = path.join(resolvedBuildDir, '404.html');
    if (fs.existsSync(notFoundPath) && fs.statSync(notFoundPath).isFile()) {
      res.writeHead(404, { 'Content-Type': 'text/html; charset=utf-8' });
      fs.createReadStream(notFoundPath).pipe(res);
      return;
    }

    res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
    res.end('404 Not Found');
  });

  server.listen(port, host, () => {
    console.log(`[${label}] Listening on http://${host}:${port} (http://localhost:${port})`);
  });

  return server;
}
