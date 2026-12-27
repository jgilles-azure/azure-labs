// Copyright (c) 2026 Jeff Jean Gilles. MIT License. https://github.com/jgilles-azure/azure-labs
// =============================================================================
// Lab 01 - VNet Peering + Network Security Groups
// Hub and spoke VNets, peered both ways, with an NSG on the spoke subnet that
// only lets ICMP and SSH in from the hub and blocks all other VNet traffic.
// Optional: two small Ubuntu VMs (no public IPs) to test connectivity.
// =============================================================================

targetScope = 'resourceGroup'

@description('Azure region for all resources.')
param location string = resourceGroup().location

@description('Prefix used in every resource name.')
@maxLength(10)
param prefix string = 'lab01'

@description('Deploy two small test VMs to prove the peering and NSG rules work. Adds a small hourly cost.')
param deployTestVms bool = false

@description('Admin username for the test VMs.')
param adminUsername string = 'labadmin'

@description('Admin password for the test VMs. Only used when deployTestVms = true.')
@secure()
param adminPassword string = ''

@description('VM size for the test VMs.')
param vmSize string = 'Standard_B1s'

// ----------------------------------------------------------------------------
// Address plan (must not overlap, or peering fails)
// ----------------------------------------------------------------------------
var hub = {
  vnetName: '${prefix}-vnet-hub'
  addressPrefix: '10.10.0.0/16'
  subnetName: 'snet-workload'
  subnetPrefix: '10.10.1.0/24'
}

var spoke = {
  vnetName: '${prefix}-vnet-spoke'
  addressPrefix: '10.20.0.0/16'
  subnetName: 'snet-workload'
  subnetPrefix: '10.20.1.0/24'
}

var tags = {
  project: 'azure-labs'
  lab: '01-vnet-peering-nsg'
}

// ----------------------------------------------------------------------------
// Network Security Groups
// ----------------------------------------------------------------------------

// Hub NSG: Azure default rules only (allows VNet traffic in, internet out).
resource nsgHub 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: '${prefix}-nsg-hub'
  location: location
  tags: tags
  properties: {
    securityRules: []
  }
}

// Spoke NSG: only ICMP + SSH from the hub. Everything else from any VNet is
// denied at priority 4000, which wins over the default AllowVnetInBound (65000).
resource nsgSpoke 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: '${prefix}-nsg-spoke'
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'Allow-ICMP-From-Hub'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Icmp'
          sourceAddressPrefix: hub.addressPrefix
          sourcePortRange: '*'
          destinationAddressPrefix: spoke.subnetPrefix
          destinationPortRange: '*'
        }
      }
      {
        name: 'Allow-SSH-From-Hub'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: hub.addressPrefix
          sourcePortRange: '*'
          destinationAddressPrefix: spoke.subnetPrefix
          destinationPortRange: '22'
        }
      }
      {
        name: 'Deny-All-VNet-Inbound'
        properties: {
          priority: 4000
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: 'VirtualNetwork'
          sourcePortRange: '*'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationPortRange: '*'
        }
      }
    ]
  }
}

// ----------------------------------------------------------------------------
// Virtual Networks
// ----------------------------------------------------------------------------
resource vnetHub 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: hub.vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        hub.addressPrefix
      ]
    }
    subnets: [
      {
        name: hub.subnetName
        properties: {
          addressPrefix: hub.subnetPrefix
          networkSecurityGroup: {
            id: nsgHub.id
          }
        }
      }
    ]
  }
}

resource vnetSpoke 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: spoke.vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        spoke.addressPrefix
      ]
    }
    subnets: [
      {
        name: spoke.subnetName
        properties: {
          addressPrefix: spoke.subnetPrefix
          networkSecurityGroup: {
            id: nsgSpoke.id
          }
        }
      }
    ]
  }
}

// ----------------------------------------------------------------------------
// Peering (needs a link in each direction to show "Connected")
// ----------------------------------------------------------------------------
resource peerHubToSpoke 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01' = {
  parent: vnetHub
  name: 'peer-hub-to-spoke'
  properties: {
    remoteVirtualNetwork: {
      id: vnetSpoke.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}

resource peerSpokeToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01' = {
  parent: vnetSpoke
  name: 'peer-spoke-to-hub'
  properties: {
    remoteVirtualNetwork: {
      id: vnetHub.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
    useRemoteGateways: false
  }
  dependsOn: [
    peerHubToSpoke
  ]
}

// ----------------------------------------------------------------------------
// Optional test VMs (no public IPs; tested with Run Command)
// ----------------------------------------------------------------------------
var vmNames = [
  '${prefix}-vm-hub'
  '${prefix}-vm-spoke'
]

resource nics 'Microsoft.Network/networkInterfaces@2024-05-01' = [for (vmName, i) in vmNames: if (deployTestVms) {
  name: '${vmName}-nic'
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: i == 0 ? vnetHub.properties.subnets[0].id : vnetSpoke.properties.subnets[0].id
          }
        }
      }
    ]
  }
}]

resource vms 'Microsoft.Compute/virtualMachines@2024-07-01' = [for (vmName, i) in vmNames: if (deployTestVms) {
  name: vmName
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: {
        disablePasswordAuthentication: false
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: 'ubuntu-24_04-lts'
        sku: 'server'
        version: 'latest'
      }
      osDisk: {
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nics[i].id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
  }
}]

// ----------------------------------------------------------------------------
// Outputs
// ----------------------------------------------------------------------------
output hubVnetId string = vnetHub.id
output spokeVnetId string = vnetSpoke.id
output hubToSpokePeeringState string = peerHubToSpoke.properties.peeringState
output spokeVmPrivateIp string = deployTestVms ? nics[1]!.properties.ipConfigurations[0].properties.privateIPAddress : 'n/a'
