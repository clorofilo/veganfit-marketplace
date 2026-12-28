// Puente stdio -> HTTPS entre Claude Desktop y el MCP de VeganFit. Solo usa lo que trae Node.
// Equivale a mcp-proxy-windows.py del servidor. El token llega en VEGANFIT_TOKEN (lo guarda Claude Desktop).
"use strict";

const { createInterface } = require("node:readline");

const DEFAULT_URL = "https://veganfit.es/mcp-json";
const TIMEOUT_MS = 60_000;
const USER_AGENT = "veganfit-mcpb/0.1.1";
const HTTP_ERRORS = {
  401: "El token de VeganFit no es válido: está mal copiado, ha caducado o se ha revocado. Pide uno nuevo y cámbialo en los ajustes de la extensión.",
  403: "El servidor ha rechazado la conexión (403).",
  413: "La petición es demasiado grande.",
  429: "Demasiadas peticiones seguidas. Espera un minuto.",
  503: "VeganFit no está disponible ahora mismo. Inténtalo en unos minutos.",
};

function fail(message) {
  process.stderr.write(message + "\n");
  process.exit(1);
}

function readToken() {
  // Al copiar de un correo se cuelan espacios, saltos de línea o el propio "Bearer"
  const token = (process.env.VEGANFIT_TOKEN || "").replace(/^\s*Bearer\s+/i, "").replace(/\s/g, "");
  if (!/^vfmcp_[A-Za-z0-9_-]+$/.test(token)) {
    fail("Falta el token de VeganFit o no tiene el formato esperado (vfmcp_...). Revísalo en los ajustes de la extensión.");
  }
  return token;
}

function readUrl() {
  const text = process.env.VEGANFIT_URL || DEFAULT_URL;
  let url;
  try {
    url = new URL(text);
  } catch {
    fail("La dirección del servidor no es válida.");
  }
  const local = ["localhost", "127.0.0.1", "[::1]"].includes(url.hostname);
  if (url.protocol !== "https:" && !(url.protocol === "http:" && local)) {
    fail("La dirección debe empezar por https:// (http solo vale con localhost).");
  }
  return url;
}

// Devuelve [respuesta, null] o [null, mensaje de error]
async function forward(url, token, body) {
  let response, text;
  try {
    response = await fetch(url, {
      method: "POST",
      body,
      redirect: "manual", // una redirección reenviaría el token a otra dirección
      signal: AbortSignal.timeout(TIMEOUT_MS),
      headers: {
        "Content-Type": "application/json",
        Accept: "application/json",
        "User-Agent": USER_AGENT,
        Authorization: `Bearer ${token}`,
      },
    });
    text = await response.text();
  } catch (error) {
    return [null, `No se puede conectar con VeganFit (${error.cause?.code || error.name}).`];
  }
  if (!response.ok) {
    return [null, HTTP_ERRORS[response.status] || `El servidor ha respondido con un error (HTTP ${response.status}).`];
  }
  let reply;
  try {
    reply = JSON.parse(text || "{}"); // a una notificación se responde sin cuerpo
  } catch {
    reply = null;
  }
  if (!reply || typeof reply !== "object" || Array.isArray(reply)) {
    return [null, "El servidor ha dado una respuesta que no se entiende."];
  }
  return [reply, null];
}

async function handle(url, token, line) {
  let message;
  try {
    message = JSON.parse(line);
  } catch {
    return;
  }
  if (!message || typeof message !== "object" || Array.isArray(message)) return;
  let [reply, error] = await forward(url, token, line);
  if (error) process.stderr.write(`${message.method}: ${error}\n`);
  const id = message.id;
  if (id === undefined || id === null) return; // una notificación nunca tiene respuesta
  if (error || Object.keys(reply).length === 0) {
    reply = { jsonrpc: "2.0", error: { code: -32603, message: error || "El servidor no ha respondido a la petición." } };
  }
  reply.id = id;
  process.stdout.write(JSON.stringify(reply) + "\n");
}

const token = readToken();
const url = readUrl();
createInterface({ input: process.stdin, crlfDelay: Infinity }).on("line", (line) => {
  if (line.trim()) handle(url, token, line.trim());
});
