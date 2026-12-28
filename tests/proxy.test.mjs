// El lanzador de Claude Desktop, como proceso real contra un servidor HTTP local.
import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { test } from "node:test";
import { fileURLToPath } from "node:url";

const PROXY = fileURLToPath(new URL("../desktop/server/index.js", import.meta.url));
const TOKEN = "vfmcp_" + "s3creto".repeat(6);
const ping = (id) => ({ jsonrpc: "2.0", id, method: "ping" });

async function serve(t, status, body, headers = {}) {
  const seen = [];
  const server = createServer((req, res) => {
    let data = "";
    req.setEncoding("utf8").on("data", (chunk) => (data += chunk));
    req.on("end", () => {
      seen.push({ path: req.url, headers: req.headers, body: data });
      res.writeHead(status, headers).end(body);
    });
  });
  await new Promise((done) => server.listen(0, "127.0.0.1", done));
  t.after(() => server.close());
  return { url: `http://127.0.0.1:${server.address().port}/mcp-json`, seen };
}

function run(lines, env) {
  return new Promise((done) => {
    const child = spawn(process.execPath, [PROXY], { env: { ...process.env, VEGANFIT_TOKEN: TOKEN, ...env } });
    let out = "", err = "";
    child.stdout.setEncoding("utf8").on("data", (chunk) => (out += chunk));
    child.stderr.setEncoding("utf8").on("data", (chunk) => (err += chunk));
    child.stdin.on("error", () => {});
    child.on("close", (code) => {
      assert.ok(!(out + err).includes(TOKEN), "el token no se escribe nunca");
      done({ code, replies: out.split("\n").filter(Boolean).map((line) => JSON.parse(line)) });
    });
    child.stdin.end(lines.map((line) => JSON.stringify(line) + "\r\n").join(""));
  });
}

test("reenvía UTF-8 y cabeceras, aunque el token se pegue con espacios o con Bearer", async (t) => {
  const server = await serve(t, 200, JSON.stringify({ jsonrpc: "2.0", id: 1, result: "piñón €" }));
  const { code, replies } = await run([{ ...ping(1), params: { x: "ñandú ✓" } }], {
    VEGANFIT_URL: server.url,
    VEGANFIT_TOKEN: ` Bearer ${TOKEN}\n`,
  });
  assert.equal(code, 0);
  assert.deepEqual(replies, [{ jsonrpc: "2.0", id: 1, result: "piñón €" }]);
  assert.equal(server.seen[0].headers.authorization, `Bearer ${TOKEN}`);
  assert.equal(JSON.parse(server.seen[0].body).params.x, "ñandú ✓");
});

for (const [status, text] of [[401, "no es válido"], [429, "Espera"], [503, "no está disponible"], [500, "500"]]) {
  test(`un ${status} se explica y conserva el id`, async (t) => {
    const server = await serve(t, status, '{"jsonrpc":"2.0","id":null,"error":{}}');
    const { replies } = await run([ping("a"), ping(0)], { VEGANFIT_URL: server.url });
    assert.deepEqual(replies.map((reply) => reply.id).sort(), [0, "a"]);
    assert.ok(replies.every((reply) => reply.error.message.includes(text)));
  });
}

test("cuerpos raros dan error", async (t) => {
  for (const body of ["", "<html>Cloudflare</html>", "[]"]) {
    const server = await serve(t, 200, body);
    const { replies } = await run([ping(5)], { VEGANFIT_URL: server.url });
    assert.ok(replies[0].id === 5 && replies[0].error, body);
  }
});

test("las notificaciones y la basura no escriben nada", async (t) => {
  const server = await serve(t, 401, "");
  const { replies } = await run([{ jsonrpc: "2.0", method: "notifications/initialized" }, [1], "x"], {
    VEGANFIT_URL: server.url,
  });
  assert.deepEqual(replies, []);
});

test("no sigue redirecciones", async (t) => {
  const server = await serve(t, 302, "", { Location: "/otro" });
  const { replies } = await run([ping(1)], { VEGANFIT_URL: server.url });
  assert.ok(replies[0].error.message.includes("302"));
  assert.equal(server.seen.length, 1);
});

test("servidor caído", async () => {
  const { replies } = await run([ping(3)], { VEGANFIT_URL: "http://127.0.0.1:1/x" });
  assert.ok(replies[0].error.message.includes("No se puede conectar"));
});

test("sin token válido o sin https no arranca", async () => {
  for (const env of [{ VEGANFIT_TOKEN: "" }, { VEGANFIT_TOKEN: "hola" }, { VEGANFIT_URL: "http://veganfit.es/mcp-json" },
    { VEGANFIT_URL: "http://localhost.evil.test/" }, { VEGANFIT_URL: "veganfit.es" }]) {
    const { code, replies } = await run([ping(1)], env);
    assert.notEqual(code, 0);
    assert.deepEqual(replies, []);
  }
});
