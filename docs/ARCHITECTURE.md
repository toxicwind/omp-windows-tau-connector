# ARCHITECTURE — Windows omp ↔ sovereign estate (tau) connector

How the pieces connect. This repo is the *Windows half* of the omp↔tau
connector (each side is a fork of the `oh-my-pi` lineage; "omp-windows" and
"the tau connector" are the same entity).

## Two hosts

| Side | Host | Runtime | Key services on `pc` |
|------|------|---------|----------------------|
| **Windows omp** (this) | `awrawr-pc` / `yote`, Tailscale `100.72.199.93` | `AppData/Local/omp/omp.exe` (18.20.0) + the `tools/oh-my-pi` source checkout | — |
| **Tau box** (`pc`) | user `toxic` | `tau` 18.8.4 (fork of oh-my-pi) | `thresher` mcpproxy `:25127`, `argos` `:25254`, the estate pens tree |

## The three layers

1. **Agent config** (`config/` in this repo) — model roles, tools, theme, bash
   behavior. Source of truth: `C:/Users/beebe/.omp/agent/`. Redacted here; you
   add your own API keys.

2. **The `pc` ssh alias** — the single seam. `~/ssh/config` `Host pc`
   (see `connector/ssh-config.example`) lets Windows run any estate/root/tau
   command via `estatessh`. All cross-host tool calls traverse this.

3. **The gateway services on `pc`**:
   - `thresher` (Smart MCP Proxy) — binds `127.0.0.1:25127` and the tailnet.
     The Windows omp reaches it over the tailnet as gatehouse/doorbell
     (HTTPS `estate.tailc9ac71.ts.net:25127/mcp`).
   - `argos` — semantic search engine, binds `:25254` (ES wire-compatible).

## Data flow

    Windows omp
      ├── local tools (bun/bash/pwsh on this host)
      ├── MCP over tailnet HTTPS ──────────────▶ thresher :25127 (+ argos :25254)
      └── `estatessh` (ssh `pc`) ──────────────▶ tau / pens tree on the estate box

## Coercion backport note

The DSML schema-aware coercion fix (markdown-checklist recovery for array-typed
tool args — `isMarkdownList` / `parseMarkdownItem` / `parseCompleteToolName`)
lives in the **source** checkout `tools/oh-my-pi/packages/ai/src/dialect/coercion.ts`
(204 lines). A freshly-built `omp.exe` from that checkout embeds it. The
shipped prebuilt binary is upstream; to run the fix, build from `tools/oh-my-pi`
(`packages/coding-agent` → `bun run scripts/build-binary.ts`).

## Ports

| Port | Service | Host |
|------|---------|------|
| 22 | ssh `pc` | Windows → pc |
| 25127 | thresher (mcpproxy) | pc (tailnet too) |
| 25254 | argos | pc |
| 8931 | lg stream-proxy | pc |
| 18085 | lg livetv-symbiont (JVM) | pc |
| 45955 | lg-cdp CDP tunnel → LG TV | pc → 10.0.0.176 |