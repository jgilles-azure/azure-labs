<#
.SYNOPSIS
    Proves Lab 01 works: runs connectivity tests FROM the hub VM TO the spoke VM
    using Azure Run Command (no public IPs or SSH needed).

.DESCRIPTION
    Expected results:
      ping            -> replies        (Allow-ICMP-From-Hub, priority 100)
      TCP 22 (SSH)    -> OPEN           (Allow-SSH-From-Hub, priority 110)
      TCP 80 / 3389   -> TIMED OUT      (Deny-All-VNet-Inbound, priority 4000)

    "TIMED OUT" means the NSG dropped the packet.
    "REFUSED" would mean the packet reached the VM but nothing was listening.
#>

# Copyright (c) 2026 Jeff Jean Gilles. MIT License. https://github.com/jgilles-azure/azure-labs

[CmdletBinding()]
param(
    [string]$ResourceGroupName = 'rg-azlabs-01-vnet-peering',
    [string]$Prefix = 'lab01'
)

$ErrorActionPreference = 'Stop'

# --- Peering status ----------------------------------------------------------
Write-Host "`n=== VNet peering status ===" -ForegroundColor Cyan
foreach ($vnet in "$Prefix-vnet-hub", "$Prefix-vnet-spoke") {
    Get-AzVirtualNetworkPeering -ResourceGroupName $ResourceGroupName -VirtualNetworkName $vnet |
        Select-Object @{n = 'VNet'; e = { $vnet } }, Name, PeeringState, PeeringSyncLevel |
        Format-Table -AutoSize
}

# --- Effective NSG rules on the spoke NIC ------------------------------------
Write-Host "=== Effective security rules on spoke NIC (custom rules) ===" -ForegroundColor Cyan
Get-AzEffectiveNetworkSecurityGroup -ResourceGroupName $ResourceGroupName -NetworkInterfaceName "$Prefix-vm-spoke-nic" |
    Select-Object -ExpandProperty EffectiveSecurityRules |
    Where-Object { $_.Name -notlike 'defaultSecurityRules*' } |
    Select-Object Name, Priority, Access, Protocol, SourceAddressPrefix, DestinationPortRange |
    Format-Table -AutoSize

# --- Connectivity tests from hub VM ------------------------------------------
$spokeIp = (Get-AzNetworkInterface -ResourceGroupName $ResourceGroupName -Name "$Prefix-vm-spoke-nic").IpConfigurations[0].PrivateIpAddress
Write-Host "=== Connectivity: hub VM -> spoke VM ($spokeIp) ===" -ForegroundColor Cyan
Write-Host '(Run Command takes ~30-60 seconds)' -ForegroundColor DarkGray

$script = @'
IP=__SPOKE_IP__
echo "--- ping (ICMP) ---"
ping -c 3 -W 2 $IP | tail -2
for PORT in 22 80 3389; do
  timeout 5 bash -c "</dev/tcp/$IP/$PORT" 2>/dev/null
  RC=$?
  if   [ $RC -eq 0 ];   then RESULT="OPEN"
  elif [ $RC -eq 124 ]; then RESULT="TIMED OUT (dropped by NSG)"
  else                       RESULT="REFUSED (reached VM, nothing listening)"
  fi
  echo "TCP $PORT -> $RESULT"
done
'@ -replace '__SPOKE_IP__', $spokeIp

$run = Invoke-AzVMRunCommand -ResourceGroupName $ResourceGroupName -VMName "$Prefix-vm-hub" `
    -CommandId 'RunShellScript' -ScriptString $script

$run.Value[0].Message
