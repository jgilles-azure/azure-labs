<#
.SYNOPSIS
    Deploys Lab 01 (VNet Peering + NSG) to a new resource group.

.EXAMPLE
    .\deploy.ps1                      # network only (VNets, peering, NSGs) - free
    .\deploy.ps1 -DeployTestVms       # adds two B1s Ubuntu VMs to test connectivity

.NOTES
    Requires: Az PowerShell module (Install-Module Az) and Bicep CLI (winget install Microsoft.Bicep)
#>

# Copyright (c) 2026 Jeff Jean Gilles. MIT License. https://github.com/jgilles-azure/azure-labs

[CmdletBinding()]
param(
    [string]$ResourceGroupName = 'rg-azlabs-01-vnet-peering',
    [string]$Location = 'eastus',
    [switch]$DeployTestVms
)

$ErrorActionPreference = 'Stop'

# --- Prerequisites -----------------------------------------------------------
if (-not (Get-Module -ListAvailable -Name Az.Resources)) {
    throw 'Az PowerShell module not found. Run: Install-Module Az -Scope CurrentUser'
}
if (-not (Get-Command bicep -ErrorAction SilentlyContinue)) {
    throw 'Bicep CLI not found. Run: winget install Microsoft.Bicep  (then reopen PowerShell)'
}

# --- Sign in and confirm subscription ----------------------------------------
if (-not (Get-AzContext)) { Connect-AzAccount | Out-Null }
$ctx = Get-AzContext
Write-Host "Subscription : $($ctx.Subscription.Name) ($($ctx.Subscription.Id))" -ForegroundColor Cyan
Write-Host "Resource grp : $ResourceGroupName  |  Region: $Location" -ForegroundColor Cyan
$confirm = Read-Host 'Deploy Lab 01 to this subscription? (y/n)'
if ($confirm -ne 'y') { Write-Host 'Cancelled.'; return }

# --- Resource group ----------------------------------------------------------
New-AzResourceGroup -Name $ResourceGroupName -Location $Location -Force `
    -Tag @{ project = 'azure-labs'; lab = '01-vnet-peering-nsg'; deleteAfterLab = 'true' } | Out-Null

# --- Deploy ------------------------------------------------------------------
$template   = Join-Path $PSScriptRoot 'main.bicep'
$deployName = "lab01-$(Get-Date -Format 'yyyyMMdd-HHmmss')"

if ($DeployTestVms) {
    $pw = Read-Host 'Admin password for test VMs (12+ chars, upper/lower/number/symbol)' -AsSecureString
    $result = New-AzResourceGroupDeployment -Name $deployName -ResourceGroupName $ResourceGroupName `
        -TemplateFile $template -deployTestVms $true -adminPassword $pw
}
else {
    $result = New-AzResourceGroupDeployment -Name $deployName -ResourceGroupName $ResourceGroupName `
        -TemplateFile $template
}

# --- Summary -----------------------------------------------------------------
Write-Host "`nDeployment: $($result.ProvisioningState)" -ForegroundColor Green
Write-Host "Peering state (hub -> spoke): $($result.Outputs.hubToSpokePeeringState.Value)"
if ($DeployTestVms) {
    Write-Host "Spoke VM private IP: $($result.Outputs.spokeVmPrivateIp.Value)"
    Write-Host "`nNext: .\verify.ps1 -ResourceGroupName $ResourceGroupName" -ForegroundColor Yellow
}
Write-Host "When finished: .\cleanup.ps1 -ResourceGroupName $ResourceGroupName" -ForegroundColor Yellow
