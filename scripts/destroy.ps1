[CmdletBinding()]
param(
    [string]$TerraformDirectory = (Join-Path (Split-Path -Parent $PSScriptRoot) 'terraform')
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

Write-Warning 'This destroys resources managed by the current Terraform state.'
$confirmation = Read-Host 'Type DESTROY PORTFOLIO LAB to continue'

if ($confirmation -cne 'DESTROY PORTFOLIO LAB') {
    Write-Host 'Destroy cancelled. No resources were changed.' -ForegroundColor Yellow
    exit 0
}

Push-Location $TerraformDirectory
try {
    terraform plan -destroy -out destroy.tfplan
    terraform apply destroy.tfplan
    Remove-Item destroy.tfplan -ErrorAction SilentlyContinue
}
finally {
    Pop-Location
}
