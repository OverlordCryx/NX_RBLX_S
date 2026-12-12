const http = require("http");
const fs = require("fs");
const path = require("path");

const PORT = 3847;
const TOKEN = "NX_BRIDGE";
const LOG = path.join(__dirname, "LOGS", "bridge.log");

let queue = [];
let results = [];
let lastSeen = 0;
let seq = 0;

function log(entry) {
  const line = JSON.stringify({ at: new Date().toISOString(), ...entry });
  fs.appendFileSync(LOG, line + "\n");
}

function readBody(req, cb) {
  let data = "";
  req.on("data", (chunk) => (data += chunk));
  req.on("end", () => cb(data));
}

function json(res, code, value) {
  res.writeHead(code, { "Content-Type": "application/json" });
  res.end(JSON.stringify(value));
}

const server = http.createServer((req, res) => {
  const url = new URL(req.url, `http://127.0.0.1:${PORT}`);
  if (url.searchParams.get("token") !== TOKEN) {
    res.writeHead(401);
    res.end("no");
    return;
  }

  const route = url.pathname;

  if (route === "/ping") {
    lastSeen = Date.now();
    res.writeHead(200);
    res.end("pong");
    return;
  }

  if (route === "/next") {
    lastSeen = Date.now();
    if (queue.length === 0) {
      res.writeHead(204);
      res.end();
      return;
    }
    const command = queue.shift();
    log({ type: "sent", id: command.id });
    return json(res, 200, command);
  }

  if (route === "/result" && req.method === "POST") {
    readBody(req, (data) => {
      let value = {};
      try {
        value = JSON.parse(data);
      } catch {}
      results.push(value);
      if (results.length > 50) results.shift();
      log({ type: "result", ...value });
      json(res, 200, { ok: true });
    });
    return;
  }

  if (route === "/log" && req.method === "POST") {
    readBody(req, (data) => {
      log({ type: "log", text: data });
      json(res, 200, { ok: true });
    });
    return;
  }

  if (route === "/send" && req.method === "POST") {
    readBody(req, (data) => {
      let value = {};
      try {
        value = JSON.parse(data);
      } catch {}
      const command = { id: ++seq, code: String(value.code || "") };
      queue.push(command);
      log({ type: "queued", id: command.id, code: command.code });
      json(res, 200, { id: command.id });
    });
    return;
  }

  if (route === "/status") {
    return json(res, 200, {
      online: Date.now() - lastSeen < 5000,
      lastSeen,
      queue: queue.map((command) => command.id),
      results,
    });
  }

  res.writeHead(404);
  res.end();
});

server.listen(PORT, "127.0.0.1", () => {
  console.log(`NX bridge on http://127.0.0.1:${PORT}`);
  log({ type: "start", port: PORT });
});
