$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$parallelBackend = Join-Path $root 'backend_lumen'
$backend = if (Test-Path $parallelBackend) {
    $parallelBackend
} else {
    Join-Path $root 'backend'
}
$php = 'C:\xampp\php\php.exe'

Set-Location $backend
& $php artisan migrate:fresh --seed

Write-Host 'Database lokal telah dikosongkan.'
Write-Host 'Buat admin baru dengan: php artisan smartsantren:create-admin'
