@echo off
rem pc-connector.cmd — Windows shim so `pc-connector` works from cmd/PowerShell.
bun "%~dp0pc-connector.ts" %*