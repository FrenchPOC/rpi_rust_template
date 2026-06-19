param(
    [ValidateSet("debug", "release")]
    [string]$BuildMode = "release"
)

$ErrorActionPreference = "Stop"

# Usage: .\build.ps1 [debug|release]
# Default mode: release

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

$Target = if ($env:TARGET) { $env:TARGET } else { "aarch64-unknown-linux-gnu" }

function Test-Command {
    param([Parameter(Mandatory = $true)][string]$Name)

    return $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

if (-not (Test-Command "cross")) {
    Write-Error @"
Error: 'cross' is not installed.
Install it with:
  cargo install cross --git https://github.com/cross-rs/cross
"@
}

if (-not (Test-Command "docker")) {
    Write-Error "Error: Docker is required for cross-compilation but was not found."
}

$DockerInfoOutput = docker info 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Error @"
Error: Docker is installed but the daemon is not reachable.
Start Docker, then rerun the build.

$DockerInfoOutput
"@
}

$BinaryDir = Join-Path -Path "target" -ChildPath (Join-Path -Path $Target -ChildPath $BuildMode)
$BinaryPath = Join-Path -Path $BinaryDir -ChildPath "{{crate_name}}"

Write-Host "Building {{crate_name}}"
Write-Host "  target:   $Target"
Write-Host "  mode:     $BuildMode"

$BuildArgs = @("build", "--target", $Target)
if ($BuildMode -eq "release") {
    $BuildArgs += "--release"
}

& cross @BuildArgs
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host ""
Write-Host "Build complete: $BinaryPath"
