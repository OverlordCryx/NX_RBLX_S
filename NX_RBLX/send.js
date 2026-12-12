const http = require("http");
const fs = require("fs");

const PORT = 3847;
const TOKEN = "NX_BRIDGE";
const args = process.argv.slice(2);

function call(method, route, body) {
  return new Promise((resolve, reject) => {
    const data = body ? JSON.stringify(body) : "";
    const req = http.request(
      {
        host: "127.0.0.1",
        port: PORT,
        path: `${route}?token=${TOKEN}`,
        method,
        headers: {
          "Content-Type": "application/json",
          "Content-Length": Buffer.byteLength(data),
        },
      },
      (res) => {
        let out = "";
        res.on("data", (chunk) => (out += chunk));
        res.on("end", () => resolve({ status: res.statusCode, body: out }));
      }
    );
    req.on("error", reject);
    if (data) req.write(data);
    req.end();
  });
}

(async () => {
  try {
    if (args[0] === "--status") {
      const res = await call("GET", "/status");
      console.log(res.body);
      return;
    }
    if (args[0] === "--file") {
      const code = fs.readFileSync(args[1], "utf8");
      const res = await call("POST", "/send", { code });
      console.log(res.body);
      return;
    }
    if (args.length === 0) {
      console.log('usage: node send.js "lua code" | node send.js --status');
      return;
    }
    const code = args.join(" ");
    const res = await call("POST", "/send", { code });
    console.log(res.body);
  } catch (err) {
    console.log("bridge not running:", err.message);
  }
})();
