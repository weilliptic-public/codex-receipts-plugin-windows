# Weilliptic Receipts — Codex Plugin for Windows

AI code provenance on [WeilChain](https://console.weilliptic.ai/dashboard). Every AI-generated code change is cryptographically receipted and persisted on-chain for audit, compliance, and knowledge reuse. This is the Windows build; on macOS use [`codex-receipts-plugin`](https://github.com/weilliptic-public/codex-receipts-plugin).

## Install

In PowerShell:

```powershell
git clone https://github.com/weilliptic-public/codex-receipts-plugin-windows.git "$env:USERPROFILE\.weilliptic\codex-receipts-plugin-windows"
```
```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.weilliptic\codex-receipts-plugin-windows\install.ps1"
```

`-ExecutionPolicy Bypass` lets this one script run; Windows blocks scripts by default. The installer writes `%USERPROFILE%\.codex\hooks.json` pointing at this folder and turns on `[features] hooks = true` in `%USERPROFILE%\.codex\config.toml`. Files it replaces are kept as `*.receipts-backup`.

Then start Codex and trust the hooks when it asks; `/hooks` lists them. Keep the cloned folder: the hooks run from it.

## Prerequisites

- Windows 10 or 11, x64
- [Codex CLI](https://github.com/openai/codex) (or Codex in VS Code)
- [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-windows) (`winget install --id Microsoft.PowerShell --source winget`); Codex runs the hooks in it
- [Git for Windows](https://git-scm.com/download/win)
- Your Weilliptic wallet, exported from the browser extension as `wallet.wc`

The hooks find the wallet in your **Downloads** folder (`C:\Users\<you>\Downloads\wallet.wc`, or wherever Downloads has been moved, for example into OneDrive). To keep it somewhere else, set `WEILLIPTIC_ACCOUNT_FILE` once and open a new terminal:

```powershell
[Environment]::SetEnvironmentVariable("WEILLIPTIC_ACCOUNT_FILE", "C:\path\to\wallet.wc", "User")
```

## Update

Close Codex first (Windows can't replace a running `.exe`), then:

```powershell
git -C "$env:USERPROFILE\.weilliptic\codex-receipts-plugin-windows" pull
```

## Remove

```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.weilliptic\codex-receipts-plugin-windows\uninstall.ps1"
```

This puts back the files the installer kept, or removes `hooks.json` if there was none. Then delete the folder.

## What It Does

Every time Codex writes or edits a file:

1. **PreToolUse** — checks your token balance (blocks if exhausted)
2. **PostToolUse** — builds a TraceRecord with exact line ranges, uploads to cloud storage, posts receipt hash on-chain, debits tokens
3. **Stop** — links the prompt to its receipts for semantic search
4. **git commit** — consolidates all receipts under the commit hash on-chain

## Viewing Receipts

Open the [Weilliptic block explorer](https://console.weilliptic.ai/dashboard) or the [Codensics](https://codensics.weilliptic.ai) dashboard to view receipted changes, session transcripts, and similar prompts.

## Hooks

| Event | Purpose |
|---|---|
| SessionStart | Install the git hooks (`post-commit`, `reference-transaction`), clear stale prompts |
| UserPromptSubmit | Cache prompt for later linkage |
| PreToolUse | Balance gating (free-tier cap / org token balance) |
| PostToolUse | Receipt creation (TraceRecord → cloud storage → on-chain) |
| Stop | Collect receipts, write prompt + receipts to `.prompts` |

`bin\SHA256SUMS.txt` lists the SHA-256 of every `.exe`.

## License

Proprietary — Copyright (c) Weilliptic Inc. All rights reserved.
