# config/ — Windows omp agent config (REDACTED)

Source of truth: `C:/Users/beebe/.omp/agent/` on the host. These files are
shipped as the portable reference config for the Windows omp agent.

## Files

| File | Contents | Redacted? |
|------|----------|-----------|
| `config.yml` | Agent config: model roles, tools, themes, bash behavior, task settings | No secrets found — kept verbatim |
| `models.yml` | Provider definitions (freeinference, freeinference-an), thinking modes | **Yes** — replaced both `apiKey` values with `<REDACTED>` |
| `settings.json` | `shellPath` (Windows Git bash) | No secrets — kept verbatim |
| `SYSTEM.md` | The agent system persona | No secrets — kept verbatim |

## What was redacted

- **`models.yml` → `providers.freeinference.apiKey`** and
  **`providers.freeinference-an.apiKey`**: original value
  `hyi-…Jqs` (freeinference.org API key) replaced with `<REDACTED>`.
  Both entries use the same key; both were replaced.
- No other secrets (tokens, passwords, private ssh keys) were present in these
  four files.

## Using this config

1. Copy these four files into `~/.omp/agent/` on the target box.
2. Replace the `<REDACTED>` API key in `models.yml` with your own
   freeinference key.
3. Adjust `config.yml` `shellPath` / `python.interpreter` to the target
   machine's binaries.

## Intentionally NOT included

- `agent.db`, `history.db`, `models.db` (+ `-wal`/`-shm`): live SQLite state,
  machine-local, gitignored.
- `mcp.json`: contains API keys (`X-API-Key` for gatehouse/doorbell on the
  estate tailnet, `FREEINFERENCE_API_KEY` for bge-oracle). Not shipped; see
  `connector/` for the estate MCP wiring it documents.
- `lsp.json`, `managed-skills/`, `blobs/`, `cache/`, `sessions/`: machine-local
  or covered by the mirror script, not source-of-truth config.