[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[0-9a-fA-F-]{36}$')]
    [string]$SubscriptionId,

    [ValidateSet('eastus', 'centralus', 'westus2')]
    [string]$Location = 'eastus',

    [string]$ResourceGroupName = 'rg-jja-tfstate-eastus',

    [string]$ContainerName = 'tfstate'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

foreach ($command in 'az', 'terraform') {
    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) {
        throw "Required command '$command' was not found in PATH."
    }
}

az account set --subscription $SubscriptionId
$activeSubscription = az account show --query id -o tsv
if ($activeSubscription -ne $SubscriptionId) {
    throw 'Azure CLI did not switch to the requested subscription.'
}

$suffix = (Get-Random -Minimum 100000 -Maximum 999999)
$storageAccountName = "stjjatfstate$suffix"
$resourcesCreated = $false

if ($PSCmdlet.ShouldProcess($ResourceGroupName, 'Create Terraform state resource group and storage account')) {
    az group create `
        --name $ResourceGroupName `
        --location $Location `
        --tags Environment=shared Owner=Jubril-Adams CostCenter=cloud-portfolio ManagedBy=PowerShell | Out-Null

    az storage account create `
        --name $storageAccountName `
        --resource-group $ResourceGroupName `
        --location $Location `
        --sku Standard_LRS `
        --kind StorageV2 `
        --min-tls-version TLS1_2 `
        --allow-blob-public-access false `
        --https-only true | Out-Null

    $storageAccountId = az storage account show `
        --name $storageAccountName `
        --resource-group $ResourceGroupName `
        --query id `
        --output tsv

    $signedInUserObjectId = az ad signed-in-user show --query id --output tsv
    if (-not $signedInUserObjectId) {
        throw 'Azure CLI could not determine the signed-in user object ID.'
    }

    az role assignment create `
        --assignee-object-id $signedInUserObjectId `
        --assignee-principal-type User `
        --role 'Storage Blob Data Contributor' `
        --scope $storageAccountId | Out-Null

    # Use the account key only for initial container creation. Terraform uses
    # Microsoft Entra ID authentication for ongoing backend access.
    az storage container create `
        --name $ContainerName `
        --account-name $storageAccountName `
        --auth-mode key | Out-Null

    $resourcesCreated = $true
}

Write-Host ''
if ($resourcesCreated) {
    Write-Host 'Terraform state storage created.' -ForegroundColor Green
    Write-Host "Resource group:  $ResourceGroupName"
    Write-Host "Storage account: $storageAccountName"
    Write-Host "Container:       $ContainerName"
    Write-Host ''
    Write-Host 'Copy these names into terraform/environments/dev/backend.hcl.' -ForegroundColor Yellow
}
else {
    Write-Host 'Preview completed. No Azure resources were created.' -ForegroundColor Yellow
    Write-Host 'Run the command again without -WhatIf only after reviewing the proposed action.'
}
