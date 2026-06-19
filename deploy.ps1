param(
    [ValidateSet("debug", "release")]
    [string]$BuildMode = "release"
)

$ErrorActionPreference = "Stop"

# Usage: .\deploy.ps1 [debug|release]
# Default mode: release

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

$Target = "aarch64-unknown-linux-gnu"
$RemoteUser = "{{remote_user}}"
$RemoteHost = "{{deploy_ip}}"
$RemotePath = "/home/{{remote_user}}/dev/"

$BinaryPath = Join-Path -Path "target" -ChildPath (Join-Path -Path $Target -ChildPath (Join-Path -Path $BuildMode -ChildPath "{{crate_name}}"))

if (-not (Test-Path -Path $BinaryPath -PathType Leaf)) {
    Write-Error @"
Error: Binary not found at $BinaryPath
Please run .\build.ps1 $BuildMode first
"@
}

if ($null -eq (Get-Command "scp" -ErrorAction SilentlyContinue)) {
    Write-Error "Error: 'scp' was not found. Install or enable OpenSSH Client, then rerun the deploy."
}

$RemoteTarget = "${RemoteUser}@${RemoteHost}:${RemotePath}"

Write-Host "Deploying $BuildMode binary to $RemoteTarget"
& scp $BinaryPath $RemoteTarget
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host "Deployment complete!"
Write-Host "To run on target: ssh $RemoteUser@$RemoteHost './{{crate_name}}'"
