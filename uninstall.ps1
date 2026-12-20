# Undoes install.ps1: puts back the Codex files it kept as *.receipts-backup,
# or removes hooks.json when there was none before.

$ErrorActionPreference = "Stop"
foreach ($name in "hooks.json", "config.toml") {
    $path = Join-Path $env:USERPROFILE ".codex\$name"
    if (Test-Path "$path.receipts-backup") {
        Move-Item -Force "$path.receipts-backup" $path
        Write-Host "restored $path"
    } elseif ($name -eq "hooks.json" -and (Test-Path $path)) {
        Remove-Item $path
        Write-Host "removed $path"
    }
}
