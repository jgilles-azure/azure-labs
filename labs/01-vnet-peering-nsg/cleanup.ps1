<#
.SYNOPSIS
    Deletes everything Lab 01 created by removing its resource group.
#>

# Copyright (c) 2026 Jeff Jean Gilles. MIT License. https://github.com/jgilles-azure/azure-labs

[CmdletBinding()]
param(
    [string]$ResourceGroupName = 'rg-azlabs-01-vnet-peering'
)

$rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
if (-not $rg) { Write-Host "Resource group '$ResourceGroupName' not found. Nothing to delete."; return }

Write-Host "Resources in $ResourceGroupName :" -ForegroundColor Yellow
Get-AzResource -ResourceGroupName $ResourceGroupName | Select-Object Name, ResourceType | Format-Table -AutoSize

$confirm = Read-Host "Type the resource group name to permanently delete it"
if ($confirm -ne $ResourceGroupName) { Write-Host 'Name did not match. Cancelled.'; return }

Remove-AzResourceGroup -Name $ResourceGroupName -Force -AsJob | Out-Null
Write-Host "Deletion started in the background (takes a few minutes). Check with: Get-AzResourceGroup -Name $ResourceGroupName" -ForegroundColor Green
