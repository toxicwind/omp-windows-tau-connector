#!/usr/bin/env pwsh
# bootstrap.ps1 - one-shot: lay out omp config dir + `pc` ssh alias + connector helpers.
# Idempotent. Requires: omp installed, git installed, pwsh, and your own API keys.
# Usage:  pwsh -File scripts/bootstrap.ps1 [-ConfigDir <path>] [-OmpBin <path>]
[CmdletBinding()]
param(
    [string]$ConfigDir = "$env:USERPROFILE\.omp\agent",
    [string]$OmpBin = "$env:LOCALAPPDATA\omp\omp.exe",
    [switch]$SkipOmpInstall
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot  # .../scripts -> repo root

Write-Host "== omp-windows-tau-connector bootstrap =="

# 1. Omp binary present?
if (-not $SkipOmpInstall) {
    if (-not (Test-Path $OmpBin)) {
        Write-Host "[!] omp not found at $OmpBin"
        Write-Host "    Install it first (see docs/ARCHITECTURE.md) then re-run."
        exit 1
    }
    Write-Host "[ok] omp: $OmpBin"
} else {
    Write-Host "[ok] skipping omp install check"
}

# 2. Lay out agent config dir (redacted placeholders; user adds real keys)
New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null
$configFiles = @("config.yml", "models.yml", "settings.json", "SYSTEM.md")
foreach ($f in $configFiles) {
    $src = Join-Path $RepoRoot "config\$f"
    $dst = Join-Path $ConfigDir $f
    if (-not (Test-Path $dst)) { Copy-Item $src $dst; Write-Host "[ok] config: $f" }
    else { Write-Host "[skip] config exists: $f" }
}
Write-Host "[info] config dir: $ConfigDir"
Write-Host "       EDIT models.yml in-place to replace <REDACTED> API keys."

# 3. Insert the `pc` ssh alias (idempotent append to ~/.ssh/config)
$sshDir = "$env:USERPROFILE\.ssh"
$sshCfg = Join-Path $sshDir "config"
New-Item -ItemType Directory -Force -Path $sshDir | Out-Null
$example = Get-Content -Raw (Join-Path $RepoRoot "connector\ssh-config.example")
if (Test-Path $sshCfg) {
    $cur = Get-Content -Raw $sshCfg
    if ($cur -match "Host pc\b") { Write-Host "[skip] ssh alias 'pc' already present" }
    else {
        Add-Content -Path $sshCfg -Value "`n$example"
        Write-Host "[ok] appended 'pc' ssh alias"
    }
} else {
    Set-Content -Path $sshCfg -Value $example
    Write-Host "[ok] wrote ~/.ssh/config with 'pc' alias"
}

# 4. Drop connector helpers onto PATH (~/.local/bin)
$bindir = "$env:USERPROFILE\.local\bin"
New-Item -ItemType Directory -Force -Path $bindir | Out-Null
foreach ($helper in @("estatessh.cmd","estatessh.ts","fixpath.sh","omp-mirror.ps1")) {
    $src = Join-Path $RepoRoot "scripts\$helper"
    $dst = Join-Path $bindir $helper
    if (Test-Path $src -and -not (Test-Path $dst)) { Copy-Item $src $dst; Write-Host "[ok] helper: $helper" }
    elseif (Test-Path $dst) { Write-Host "[skip] helper exists: $helper" }
    else { Write-Host "[warn] helper not in repo: $helper" }
}
Write-Host ""
Write-Host "bootstrap complete."
Write-Host "Next: run  bun connector/pc-connector.ts status  to verify the tau -> pc gateway."