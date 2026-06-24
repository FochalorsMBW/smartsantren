$ErrorActionPreference = 'Stop'

$workspace = (Resolve-Path -LiteralPath (Split-Path -Parent $PSScriptRoot)).Path
$laravel = (Resolve-Path -LiteralPath (Join-Path $workspace 'backend')).Path
$lumen = (Resolve-Path -LiteralPath (Join-Path $workspace 'backend_lumen')).Path
$archive = Join-Path $workspace 'backend_laravel_archive'
$final = Join-Path $workspace 'backend'

foreach ($path in @($laravel, $lumen)) {
    if (-not $path.StartsWith($workspace, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Path cutover berada di luar workspace: $path"
    }
}

if (Test-Path -LiteralPath $archive) {
    throw 'backend_laravel_archive sudah ada. Cutover dibatalkan.'
}

$listeners = netstat -ano | Select-String ':8000|:8001'
if ($listeners) {
    throw 'Hentikan server backend pada port 8000 dan 8001 sebelum cutover.'
}

Move-Item -LiteralPath $laravel -Destination $archive

try {
    Move-Item -LiteralPath $lumen -Destination $final
} catch {
    Move-Item -LiteralPath $archive -Destination $final
    throw
}

Write-Host 'Cutover selesai.'
Write-Host "Lumen aktif: $final"
Write-Host "Laravel arsip: $archive"
Write-Host 'Jalankan scripts\start_local_lumen.ps1 untuk membuka API pada port 8000.'
