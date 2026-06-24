$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$parallelBackend = Join-Path $root 'backend_lumen'
$backend = if (Test-Path $parallelBackend) {
    $parallelBackend
} else {
    Join-Path $root 'backend'
}
$port = if ($backend -eq $parallelBackend) { 8001 } else { 8000 }
$php = 'C:\xampp\php\php.exe'

if (-not (Test-Path $php)) {
    throw 'PHP XAMPP tidak ditemukan di C:\xampp\php\php.exe.'
}

if (-not (Test-Path (Join-Path $backend 'vendor\autoload.php'))) {
    throw 'Dependency backend belum terpasang. Jalankan composer install di folder backend.'
}

Set-Location $backend
& $php -S "127.0.0.1:$port" -t public
