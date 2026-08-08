[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$terraformDirectory = Join-Path $repositoryRoot 'terraform'

if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw 'Terraform was not found in PATH.'
}

Push-Location $terraformDirectory
try {
    Write-Host 'Checking Terraform formatting...' -ForegroundColor Cyan
    terraform fmt -check -recursive

    Write-Host 'Initializing providers without a remote backend...' -ForegroundColor Cyan
    terraform init -backend=false -input=false

    Write-Host 'Validating Terraform configuration...' -ForegroundColor Cyan
    terraform validate

    Write-Host 'Validation completed successfully.' -ForegroundColor Green
}
finally {
    Pop-Location
}
