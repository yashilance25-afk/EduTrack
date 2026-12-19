// Tiny controlled REST test server (Node 18+, no dependencies).  Run: node server.js
const http = require('http');
const json = (res, code, body) => { res.writeHead(code, { 'Content-Type': 'application/json' }); res.end(JSON.stringify(body)); };
const readBody = (req, cb) => { let d = ''; req.on('data', c => d += c); req.on('end', () => cb(d)); };

const handler = (req, res) => {
  if (req.method === 'GET' && req.url === '/health') return json(res, 200, { message: 'OK' });
  if (req.method === 'GET' && req.url === '/fail') return json(res, 500, { message: 'Internal Server Error (test fixture)' });
  if (req.method === 'POST' && req.url === '/items')
    return readBody(req, d => {
      let b; try { b = JSON.parse(d || '{}'); } catch { return json(res, 400, { message: 'Invalid JSON' }); }
      if (!b.title) return json(res, 400, { message: 'title is required' });
      json(res, 201, { message: 'created' });
    });
  if (req.method === 'POST' && req.url === '/continue') return readBody(req, () => json(res, 200, { message: 'OK after 100 Continue' }));
  json(res, 404, { message: 'Not found' });
};

const server = http.createServer(handler);
// Requests with "Expect: 100-continue" trigger this: send the interim 100, then process normally.
server.on('checkContinue', (req, res) => { res.writeContinue(); handler(req, res); });
server.listen(3000, '0.0.0.0', () => console.log('Test server on :3000'));
