# SECURITY — redaction policy & what this repo holds

## Policy

This is a **private** repo that describes a real personal agent setup. It ships
the *shape* of the config and the connector, never live credentials.

Rules:
1. **No plaintext secrets.** API keys, tokens, session cookies, ssh private
   keys, and DB files are NEVER committed.
2. **Redact, don't delete.** The file is committed with `<REDACTED>` in place of
   the secret, and the redaction is recorded in `config/README.md`.
3. **Machine-local state stays out.** SQLite DBs (`agent.db`, `history.db`,
   `models.db` + `-wal`/`-shm`), `sessions/`, `blobs/`, `cache/`, `predict/`,
   `mcp.json` (holds live API keys) are gitignored and never shipped.
4. **Verify on change.** Before any commit, scan staged files for accidental
   secrets (`git diff --cached` review + a quick `grep` for `ghp_`, `hyi-`,
   `token=`, `user_session`).

## What was redacted (2026-11-12)

- `config/models.yml` → `providers.freeinference.apiKey` and
  `providers.freeinference-an.apiKey`: original `hyi-…` replaced with
  `<REDACTED>` (both use the same key).

## Known-live secrets that live ONLY in `~/.omp/agent/` (not here)

- `mcp.json` — `X-API-Key` for gatehouse/doorbell on the estate tailnet,
  `FREEINFERENCE_API_KEY` for bge-oracle.
- `models.yml` on the host (the real key, not the redacted copy).
- Browser session cookies in Firefox (do not commit `*.cookie` / `gh-cookie.txt`).

## If a secret leaks

Rotate it immediately (delete + reissue the token / re-login the OAuth), scrub
it from git history (`git filter-repo`), and note it here.