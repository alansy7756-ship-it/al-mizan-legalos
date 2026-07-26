const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = 8080;
const ROOT = path.resolve(__dirname);

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.gif': 'image/gif',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.apk': 'application/vnd.android.package-archive',
  '.exe': 'application/x-msdownload',
};

http.createServer((req, res) => {
  let url = req.url.split('?')[0];
  // Route mappings
  const routes = {
    '/download': '/download.html',
    '/download/': '/download.html',
    '/app': '/app/index.html',
    '/app/': '/app/index.html',
  };
  if (routes[url]) url = routes[url];
  
  if (url === '/') url = '/index.html';
  
  const filePath = path.join(ROOT, url);
  
  // Security: prevent directory traversal
  if (!filePath.startsWith(ROOT)) {
    res.writeHead(403);
    res.end('Forbidden');
    return;
  }

  const ext = path.extname(filePath);
  
  fs.readFile(filePath, (err, data) => {
    if (err) {
      // SPA fallback
      const fallback = url.startsWith('/app/') ? '/app/index.html' : '/index.html';
      fs.readFile(path.join(ROOT, fallback), (err2, data2) => {
        if (err2) {
          res.writeHead(404);
          res.end('Not Found');
          return;
        }
        res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
        res.end(data2);
      });
      return;
    }
    res.writeHead(200, { 
      'Content-Type': MIME[ext] || 'application/octet-stream',
      'Access-Control-Allow-Origin': '*',
      'Content-Disposition': ext === '.apk' || ext === '.exe' ? 'attachment' : 'inline'
    });
    res.end(data);
  });
}).listen(PORT, '0.0.0.0', () => {
  console.log(`Server running at http://0.0.0.0:${PORT}/`);
  console.log(`Local: http://localhost:${PORT}/`);
  console.log(`Network: http://10.99.3.116:${PORT}/`);
});