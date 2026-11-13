#!/usr/bin/env bun
/**
 * pc-connector — clean SSH config-forward gateway to the sovereign estate box.
 *
 * Single seam to pc (toxic@100.72.199.93) and estate (root@100.72.199.93),
 * where tau + thresher (mcpproxy :25127) + argos (:25254) live. Adapted from
 * the estatessh.ts helper and documented in connector/README.md.
 *
 * Usage:
 *   pc-connector status                      verify ssh + thresher/argos/tailnet
 *   pc-connector exec <cmd>                  run a command on pc (user toxic)
 *   pc-connector root <cmd>                  run a command on estate (user root)
 *   pc-connector forward <port> [port...]    ssh -L local tunnels to pc for ports
 *   pc-connector -h | --help                 this help
 *
 * The ssh aliases live in ~/.ssh/config (see ssh-config.example).
 */
import { execSync, spawnSync } from "node:child_process";

const DEFAULT_HOST = process.env.PC_HOST ?? "pc";
const DEFAULT_ROOT_HOST = process.env.ESTATE_HOST ?? "estate";
const ESTATE_TUNNEL = "estate.tailc9ac71.ts.net";
const THRESHER_PORT = 25127;
const ARGOS_PORT = 25254;

function sshRaw(host: string, args: string[]): string {
  const res = spawnSync("ssh", ["-o", "BatchMode=yes", host, ...args], {
    encoding: "utf8",
    timeout: 30000,
    stdio: ["ignore", "pipe", "pipe"],
  });
  const out = (res.stdout ?? "") + (res.stderr ?? "");
  if (res.status !== 0) return out.trim() || `ssh ${host} failed (${res.status})`;
  return out.trim();
}

async function checkPort(port: number): Promise<string> {
  try {
    const res = await fetch(`https://${ESTATE_TUNNEL}:${port}/mcp`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ jsonrpc: "2.0", id: 1, method: "initialize", params: {} }),
      signal: AbortSignal.timeout(8000),
    });
    return `thresher :${port} NYC reachable (HTTP ${res.status})`;
  } catch (e) {
    return `thresher :${port} tailnet unreachable (${(e as Error).message.slice(0, 100)})`;
  }
}

function help() {
  console.log(
    `pc-connector — SSH config-forward gateway to the estate.\n\n` +
    `  pc-connector status                       verify ssh + thresher/argos\n` +
    `  pc-connector exec <cmd>                   run command on pc (toxic)\n` +
    `  pc-connector root <cmd>                   run command on estate (root)\n` +
    `  pc-connector forward <port> [port...]     -L forward local -> pc\n` +
    `  pc-connector -h | --help                  this help`
  );
}

const [sub, ...rest] = process.argv.slice(2);

if (!sub || sub === "-h" || sub === "--help") { help(); process.exit(0); }

if (sub === "status") {
  console.log(`[pc] ssh reachability (${DEFAULT_HOST}):`);
  console.log("  " + sshRaw(DEFAULT_HOST, ["echo ok"]));
  console.log(`[pc] service listeners (ss -ltn on :${THRESHER_PORT}/:${ARGOS_PORT}):`);
  console.log("  " + sshRaw(DEFAULT_HOST, [`ss -ltn 2>/dev/null | grep -E '${THRESHER_PORT}|${ARGOS_PORT}' || echo 'none of thresher/argos listening'`]));
  console.log(`[estate] tailnet thresher :${THRESHER_PORT}:`);
  console.log("  " + await checkPort(THRESHER_PORT));
  process.exit(0);
}

if (sub === "exec") {
  if (!rest.length) { console.error("pc-connector: exec needs a command"); process.exit(2); }
  console.log(sshRaw(DEFAULT_HOST, [rest.join(" ")]));
  process.exit(0);
}

if (sub === "root") {
  if (!rest.length) { console.error("pc-connector: root needs a command"); process.exit(2); }
  console.log(sshRaw(DEFAULT_ROOT_HOST, [rest.join(" ")]));
  process.exit(0);
}

if (sub === "forward") {
  if (!rest.length) { console.error("pc-connector: forward needs at least one port"); process.exit(2); }
  const ports = rest.map(Number);
  const lo = ports.map((p) => [
    "-L", `${p}:127.0.0.1:${p}`,
  ]).flat();
  console.log(`Forwarding local ports -> ${DEFAULT_HOST} (127.0.0.1): ${ports.join(", ")}`);
  try {
    // -N -f runs in background per session; -T disables pty.
    execSync(`ssh -o BatchMode=yes -N -T -f ${lo.join(" ")} ${DEFAULT_HOST}`, { stdio: ["ignore", "inherit", "inherit"] });
    console.log("Tunnels established (background ssh sessions).");
  } catch (e) {
    console.error("pc-connector: forward failed: " + String((e as Error)?.message ?? e));
    process.exit(1);
  }
  process.exit(0);
}

// fallback — treat as exec on pc
console.log(sshRaw(DEFAULT_HOST, process.argv.slice(2)));