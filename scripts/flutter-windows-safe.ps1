[CmdletBinding()]
param(
  [ValidateSet('build', 'run')]
  [string]$Command = 'run',

  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$FlutterArgs
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $repoRoot

$targetExe = [System.IO.Path]::GetFullPath(
  (Join-Path $repoRoot 'build\windows\x64\runner\Debug\smartsantren.exe')
)

$runningTargets = @()
foreach ($process in (Get-Process smartsantren -ErrorAction SilentlyContinue)) {
  try {
    if ($process.Path -and
        [System.IO.Path]::GetFullPath($process.Path) -ieq $targetExe) {
      $runningTargets += $process
    }
  } catch {
    continue
  }
}

if ($runningTargets.Count -gt 0) {
  Write-Host "Stopping locked debug executable before Flutter $Command..."
  $runningTargets | Stop-Process -Force
  Start-Sleep -Milliseconds 500
}

$flutter = Get-Command flutter.bat -ErrorAction SilentlyContinue
if (-not $flutter) {
  $flutter = Get-Command flutter -ErrorAction SilentlyContinue
}

if (-not $flutter) {
  throw 'Flutter command was not found in PATH.'
}

$baseArgs =
  if ($Command -eq 'build') {
    @('build', 'windows')
  } else {
    @('run', '-d', 'windows')
  }

Write-Host "Running: $($flutter.Source) $($baseArgs -join ' ') $($FlutterArgs -join ' ')"
& $flutter.Source @baseArgs @FlutterArgs
exit $LASTEXITCODE
