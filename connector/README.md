# connector/ — tau → pc (estate) config-forward gateway

This directory is the **config-forward component**: the SSH channel that
connects the Windows omp agent to the sovereign estate box `pc` where tau,
thresher and argos live.

## What "config-forward" means

The Windows omp runs locally, but it relies on the estate box for three
things normally associated with an agent's *config*:

1. **Tau lineage + home.** tau (the can1357/oh-my-pi fork with the coercion
   backport) lives at `/home/toxic/...` on `pc`. Config work happens there and
   is mirrored back to Windows (see `../scripts/omp-mirror.ps1`).
2. **MCP service proxy.** thresher (mcpproxy) on `:25127` exposes MCP servers;
   the Windows omp connects to it over the tailnet (`gatehouse`/`doorbell` at
   `estate.tailc9ac71.ts.net:25127/mcp`). argos listens on `:25254`.
3. **Estate/root seam.** `estate` (root@) carries kryptos secrets, a NIM
   endpoint and ranch state; the `estatessh` helper reaches it.

Rather than duplicating config on both boxes, the Windows agent *forwards its
config/agent-state questions* over the SSH/Tailscale seam **to** `pc`. That
single channel is the "config-forward": one alias, one hop, everything estate.

## The SSH aliases (single source of truth)

Install `ssh-config.example` into your `~/.ssh/config`:

```
Host pc awrawr-pc yote
    HostName 100.72.199.93
    User toxic
    Port 22
Host pc-ts
    HostName 100.72.199.93
    User toxic
    Port 22
Host estate
    HostName 100.72.199.93
    User root
    Port 22
```

- `pc` / `awrawr-pc` / `yote` — the degenerate host (user `toxic`). This is
  where tau, thresher, argos run.
- `pc-ts` — Tailscale-pinned variant of the same host.
- `estate` — canonical sovereign host (root; kryptos, NIM, ranch). Uses
  `~/.ssh/id_ed25519`.

Ports forwarded / relied on:

| Port | Service | Route |
|------|---------|-------|
| `25127` | thresher (mcpproxy) — MCP gateway | tailnet HTTPS `estate.tailc9ac71.ts.net:25127/mcp` |
| `25254` | argos | local forward via `pc-connector.ts forward 25254` |
| `22` | ssh control | the whole seam |

## pc-connector.ts

`bun connector/pc-connector.ts` is the clean connector (adapted from
`estatessh.ts`). It verifies the tunnel, forwards local ports, and runs
estate/root commands:

```
pc-connector.ts status                 verify ssh + thresher/argos/tailnet reachability
pc-connector.ts exec <cmd>             run a command on pc (user toxic)
pc-connector.ts root  <cmd>            run a command on estate (user root)
pc-connector.ts forward <port> [port]  ssh -L local tunnels to pc for given ports
pc-connector.ts -h | --help            this help
```

Example:

```
bun connector/pc-connector.ts status
bun connector/pc-connector.ts forward 25127 25254
bun connector/pc-connector.ts exec 'ss -ltn | grep -E "25127|25254"'
bun connector/pc-connector.ts root 'systemctl status thresher --no-pager'
```

Run `status` first — it is a pull-and-verify: it checks the ssh hop, then
reports which estate services it can see. It never opens external outbound
connections beyond the configured seam.

## Files

- `README.md` — this file.
- `ssh-config.example` — the `pc`/`estate` aliases to drop into `~/.ssh/config`.
- `pc-connector.ts` — the clean Bun connector (status/exec/root/forward).
- `pc-connector.cmd` — thin Windows shim so `pc-connector` works from cmd/PowerShell.

## Security notes

- The `pc` alias uses your default ssh key; `estate` pins `~/.ssh/id_ed25519`.
  No key material is stored in this repo — `.gitignore` excludes `*.key`,
  `*.pem`, `id_ed25519*`.
- `pc-connector.ts` runs `ssh -o BatchMode=yes` (non-interactive) and will
  fail cleanly if the key/agent is unavailable — no interactive password
  prompts.