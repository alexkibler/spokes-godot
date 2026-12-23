# Exports the Web build and serves it at http://localhost:<Port>.
# Web Bluetooth needs Chrome or Edge, and works on localhost without HTTPS.
#
#   .\serve_web.ps1              debug export, then serve
#   .\serve_web.ps1 -Release     release export, then serve
#   .\serve_web.ps1 -NoServe     export only
param(
    [switch]$Release,
    [switch]$NoServe,
    [int]$Port = 8060
)
$ErrorActionPreference = 'Stop'

$godot = (Get-Command godot_console, godot -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (-not $godot) {
    $godot = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine*" -Recurse -Filter '*_console.exe' -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $godot) { throw 'Godot not found. Install it with: winget install GodotEngine.GodotEngine' }

$out = Join-Path $PSScriptRoot 'build\web'
New-Item -ItemType Directory -Force $out | Out-Null
$index = Join-Path $out 'index.html'
$started = Get-Date

$mode = if ($Release) { '--export-release' } else { '--export-debug' }
& $godot --headless --path $PSScriptRoot $mode Web $index
if ($LASTEXITCODE -ne 0) { throw "Export failed (exit code $LASTEXITCODE)" }
if (-not (Test-Path $index) -or (Get-Item $index).LastWriteTime -lt $started) { throw 'Export did not write index.html' }

if ($NoServe) { Write-Host "Exported to $out"; return }
Write-Host "Serving http://localhost:$Port (Ctrl+C to stop)"
python -m http.server $Port --bind 127.0.0.1 --directory $out
