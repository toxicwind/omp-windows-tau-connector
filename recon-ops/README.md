# recon-ops — PERMANENT OPS RECORD (survives laptop restart)

Path: `C:/Users/beebe/recon-ops/` — everything below lives here, NOT in AppData/Local/Temp.

Updated: 2026-11-13 (session: omp coding-agent, DeepSeek v4 Flash default; subagents left ERNIE-5.5-Flash-Preview as spawned)

## Goal (active)
"maximal: (1) subagent figures out LG tasks left + fixes them maximally to path+bin on ssh pc; (2) update all recon docs by reading them again and acting as editor for hypocritical / plain wrong / disproved / still-speculative claims; disproval is last route, must be thorough."

## Deliverable 1 — LG tasks (DONE + verified live on pc)
Subagent `LgTasksFix-3` completed 9m15s, all PATH/bin fixed on pc (`ssh pc` = toxic@100.72.199.93).
- 4 stale path constants fixed (lg-fleet moved `devices/lg-fleet` -> `devices/webos/lg-fleet`)
- 8 broken symlinks relinked + 6 aliases added in `~/.local/bin`
- `ares-package` wrapper pinned (node 22.12.0)
- `.bashrc` idempotent `LG_FLEET PATH` block; 26/26 tools resolve in fresh login shell
- paru NOT needed (no missing Arch binaries)
- Parked items: brian Kotlin->Bun parity vectors extracted as TDD (14 pass); thresher registration already done; tizen lane built; symbiont git home resolved; co.uk recall already documented
- Tests: 55/55 pass (was 34/7)

### Direct verification on pc (2026-11-13, independent of subagent)
- `lg-eval 'return 1+1'` -> `2` (CDP tunnel works)
- Symlinks resolve to `.../devices/webos/lg-fleet/bin/*`
- `luna-mcp` under bun -> valid JSONRPC (initialize + tools/list with luna_call)
- `stream-proxy` live on :8931
- TV 10.0.0.176 reachable (3ms)
- NOTE: the "video playing on TV" probe (currentTime 223) is VOID as evidence — user was actively watching Nuvio; do not count incidental TV state.

## Deliverable 2 — Recon docs editor (IN PROGRESS)
Subagent `ReconDocsEditor-3` running (~42%): verifying claims in iptv-provider-recon, blackbird, ableton, etc. Watch for its completed result.

## omp-windows coercion deployment (the open thread)
- RUNNING omp = standalone 251MB binary `C:/Users/beebe/AppData/Local/omp/omp.exe` (mtime Nov 13 00:04, auto-updated). EMBEDS OLD coercion (no `isMarkdownList`/`parseMarkdownItem`).
- The `install/global/.../dist/cli.js` patch I did earlier was a RED HERRING — the standalone binary embeds its own bundle, does not read that file.
- Source fix exists ONLY in `tools/oh-my-pi/packages/ai/src/dialect/coercion.ts` (193 lines, has fix). `omp-src` is older 137 lines (no fix).
- Build: `cd tools/oh-my-pi/packages/coding-agent && bun run build` -> writes `dist/omp`.
- Build service: `omp-build-bg` (bash bg job). Build log -> `C:/Users/beebe/recon-ops/omp-build.log` (logo; must be permanent).
- CRITICAL CONSTRAINT from user: **do NOT kill the running omp session (PID ~28344, holds session 01a1d2d2) until the replacement is verified.** Restart survival: everything in recon-ops, nothing temp.

## Environment facts (for restart)
- bun (source build): `C:/Users/beebe/.bun/bin/bun.exe` (1.4.3); chocolatey `C:/ProgramData/chocolatey/.../bun.exe` (1.4.4)
- pwsh: `C:/Users/beebe/tools/powershell7/pwsh.exe` (NOT C:/Program Files/PowerShell/7)
- gsudo: `C:/Program Files/gsudo/Current/gsudo.exe` (auto UAC disabled by user)
- Machine: 32 logical / 24 physical cores
- Windows Terminal: `C:/Program Files/WindowsApps/Microsoft.WindowsTerminal_*/WindowsTerminal.exe`; shim `C:/Users/beebe/AppData/Local/Microsoft/WindowsApps/wt.exe`