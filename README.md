# omp-windows-tau-connector

**Windows-first omp setup, captured as a fork-style repo with a clean SSH
config-forward gateway to the sovereign estate (tau) box.**

[status] foundation — mirrors the live Windows omp agent config + connector
scripts from the author's machine. Private repo; nothing sensitive is stored.

---

## One-line pitch

Install omp on a fresh Windows box, drop this config in `~/.omp/agent/`, run
`scripts/bootstrap.ps1`, and you have the exact agent setup — model roles,
tools, shell quirks, and the SSH-forwarded tau gateway to `pc` — that runs on
this host today.

## What this repo is

A clean, production-shaped capture of the author's whole Windows omp stack,
organized as an **omp fork with Windows-specific additions**:

| Piece | Source of truth | In repo |
|-------|-----------------|---------|
| omp agent config | `C:/Users/beebe/.omp/agent/` | `config/` (redacted) |
| Windows shell/connector helpers | `C:/Users/beebe/.local/bin/` | `scripts/` (verbatim) |
| tau → pc SSH config-forward gateway | `~/.ssh/config` + `estatessh.ts` | `connector/` |
| Permanent ops record | `C:/Users/beebe/recon-ops/` | `recon-ops/` |
| omp upstream source (the 193-line coercion backport lives here) | `C:/Users/beebe/tools/oh-my-pi` | NOT included — upstream pointer only |

The full `tools/oh-my-pi` / `omp-src` monorepo source is **deliberately
excluded** (huge, upstream). It is referenced as the upstream lineage + a
submodule pointer; this repo carries only the config, the connector, the
scripts and the docs that make the Windows setup reproducible.

## Quickstart

1. Install omp on the target box (see `docs/ARCHITECTURE.md`).
2. Copy `config/` into `~/.omp/agent/`, adding your own API keys — the shipped
   copies are `<REDACTED>` placeholders (see `config/README.md`).
3. Run `scripts/bootstrap.ps1` — it lays out the agent config dir, installs the
   `pc` ssh alias, and drops the connector helpers onto PATH placeholders.
4. Verify the tau gateway: `bun connector/pc-connector.ts status` should report
   `pc` reachable and thresher/argos ports up.

## Architecture (ASCII)

    Windows box (this host)                     Sovereign estate box (pc)
    ┌──────────────────────────────┐             ┌──────────────────────────────┐
    │  omp coding agent            │             │  tau (can1357/oh-my-pi fork) │
    │  C:/Users/beebe/.omp/agent   │   SSH 22    │  /home/toxic/...             │
    │  config.yml models.yml ...   │ ──────────▶ │  thresher (mcpproxy) :25127  │
    │    │                          │  pc alias   │  argos              :25254   │
    │    │ scripts/bootstrap.ps1    │             │  estate (root@) 100.72.199.93│
    │    │ connector/pc-connector   │             └──────────────────────────────┘
    │    ▼                          │
    │  estatessh.ts → ssh estate    │   Tailscale: 100.72.199.93 (also reachable
    │  omp-mirror.ps1 → WSL mirror  │   via estate.tailc9ac71.ts.net HTTPS for
    └──────────────────────────────┘   gatehouse/doorbell MCP on :25127)

## The tau → pc config-forward

The estate box `pc` (`awrawr-pc`, `yote`; user `toxic`, Tailscale
`100.72.199.93`) hosts the tau omp fork plus two local services:

- **thresher** (mcpproxy) listening on `:25127` — the MCP proxy the Windows
  omp reaches over the tailnet as `gatehouse`/`doorbell` (HTTPS via
  `estate.tailc9ac71.ts.net:25127/mcp`).
- **argos** listening on `:25254`.

The `pc` ssh alias (`~/.ssh/config`) is the single seam: any tool that needs
an estate/root/tau command runs it through `estatessh`, any MCP needs traverse
the tailnet to `:25127`. The connector dir documents and reproduces this —
see `connector/README.md` for the full config-forward explanation.

## License

MIT — see `LICENSE`.

## Security

No plaintext secrets live in this repo. See `docs/SECURITY.md` for the
redaction policy and what was stripped from the shipped config.