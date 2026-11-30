<#
.SYNOPSIS
  Windows entry point for scripts/sync.py (same flags as install.sh).

.EXAMPLE
  .\scripts\install.ps1
  .\scripts\install.ps1 -Update -IncludePersonal
  .\scripts\install.ps1 -Status
  .\scripts\install.ps1 -Clean

.NOTES
  Needs git and Python 3 on PATH. Skills are linked with symbolic links, or with
  directory junctions when Windows won't allow symlinks, so no admin rights or
  Developer Mode are needed.
#>
[CmdletBinding()]
param(
    [switch]$Update,
    [switch]$AllAgents,
    [switch]$IncludePersonal,
    [switch]$IncludePartner,
    [switch]$Status,
    [switch]$Clean,
    [string[]]$Target
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'git is not on PATH. Install it with: winget install Git.Git'
}

# Find a working Python 3. Skips the Microsoft Store stub, which prints nothing and exits non-zero.
$python = $null
foreach ($candidate in @(@('py', '-3'), @('python'), @('python3'))) {
    $exe = $candidate[0]
    if (-not (Get-Command $exe -ErrorAction SilentlyContinue)) { continue }
    $extra = @($candidate | Select-Object -Skip 1)
    $out = & $exe @extra -c "import sys; print(sys.version_info[0])" 2>$null
    if ($LASTEXITCODE -eq 0 -and $out -eq '3') { $python = @($exe) + $extra; break }
}
if (-not $python) {
    throw 'Python 3 is not on PATH. Install it with: winget install Python.Python.3.12'
}

$sync = Join-Path $PSScriptRoot 'sync.py'
$syncArgs = @()
if ($Update)          { $syncArgs += '--update' }
if ($AllAgents)       { $syncArgs += '--all-agents' }
if ($IncludePersonal) { $syncArgs += '--include-personal' }
if ($IncludePartner)  { $syncArgs += '--include-partner' }
if ($Status)          { $syncArgs += '--status' }
if ($Clean)           { $syncArgs += '--clean' }
foreach ($t in $Target) { $syncArgs += @('--target', $t) }

$pyExe = $python[0]
$pyPre = @($python | Select-Object -Skip 1)
& $pyExe @pyPre $sync @syncArgs
exit $LASTEXITCODE
