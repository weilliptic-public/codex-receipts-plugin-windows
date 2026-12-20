# Points Codex at the Windows hooks in this folder: writes
# %USERPROFILE%\.codex\hooks.json from hooks.json here with this folder's
# path, and turns hooks on in config.toml. Existing files are kept as
# *.receipts-backup; uninstall.ps1 puts them back.
#
#   powershell -ExecutionPolicy Bypass -File install.ps1

$ErrorActionPreference = "Stop"
$pluginDir = $PSScriptRoot -replace '\\', '/'
$utf8 = New-Object System.Text.UTF8Encoding $false

if (-not (Test-Path (Join-Path $PSScriptRoot "bin\codex-audit-hook.exe"))) {
    throw "No bin\codex-audit-hook.exe next to this script: in the receipts repo, run tools\windows\build-plugins.ps1 first"
}

$codexDir = Join-Path $env:USERPROFILE ".codex"
New-Item -ItemType Directory -Force -Path $codexDir | Out-Null

function Backup($path) {
    if ((Test-Path $path) -and -not (Test-Path "$path.receipts-backup")) {
        Copy-Item $path "$path.receipts-backup"
        Write-Host "kept the old file as $path.receipts-backup"
    }
}

$hooks = Join-Path $codexDir "hooks.json"
Backup $hooks
$template = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "hooks.json"))
[IO.File]::WriteAllText($hooks, $template.Replace("__PLUGIN_DIR__", $pluginDir), $utf8)
Write-Host "wrote $hooks"

$config = Join-Path $codexDir "config.toml"
Backup $config
$toml = if (Test-Path $config) { [IO.File]::ReadAllText($config) } else { "" }
if ($toml -match '(?m)^\s*hooks\s*=\s*true') {
    Write-Host "config.toml already turns hooks on"
} elseif ($toml -match '(?m)^\[features\]') {
    [IO.File]::WriteAllText($config, ($toml -replace '(?m)^\[features\]\s*$', "[features]`nhooks = true"), $utf8)
    Write-Host "added hooks = true under [features] in $config"
} else {
    [IO.File]::WriteAllText($config, $toml.TrimEnd() + "`n`n[features]`nhooks = true`n", $utf8)
    Write-Host "added [features] hooks = true to $config"
}
Write-Host "Start codex and trust the hooks when it asks; /hooks lists them."
