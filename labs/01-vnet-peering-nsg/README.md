# Lab 01: VNet Peering + Network Security Groups

![Bicep](https://img.shields.io/badge/IaC-Bicep-0078D4?style=flat-square&logo=microsoftazure&logoColor=white)
![AZ-104](https://img.shields.io/badge/AZ--104-Virtual%20Networking-0078D4?style=flat-square)
![Cost](https://img.shields.io/badge/Cost-Free%20(network%20only)-2ea44f?style=flat-square)

## Objective

Connect two isolated virtual networks with **VNet peering**, then use a **Network Security Group** to control exactly which traffic is allowed across that peering, so the spoke only accepts what the hub actually needs.

## Architecture

```mermaid
flowchart LR
    subgraph HUB["lab01-vnet-hub · 10.10.0.0/16"]
        direction TB
        HS["snet-workload<br/>10.10.1.0/24"]
        HVM["lab01-vm-hub<br/>(optional)"]
        HS --- HVM
    end

    subgraph SPOKE["lab01-vnet-spoke · 10.20.0.0/16"]
        direction TB
        SS["snet-workload<br/>10.20.1.0/24"]
        SVM["lab01-vm-spoke<br/>(optional)"]
        SS --- SVM
    end

    NSG["🛡️ lab01-nsg-spoke<br/>100 Allow ICMP from hub<br/>110 Allow SSH 22 from hub<br/>4000 Deny all VNet inbound"]

    HUB <== "VNet peering<br/>(both directions)" ==> SPOKE
    NSG -. "attached to subnet" .-> SS
```

## What gets deployed

| Resource | Name | Purpose |
|---|---|---|
| Virtual network | `lab01-vnet-hub` | 10.10.0.0/16 with subnet 10.10.1.0/24 |
| Virtual network | `lab01-vnet-spoke` | 10.20.0.0/16 with subnet 10.20.1.0/24 |
| VNet peering | `peer-hub-to-spoke` / `peer-spoke-to-hub` | Two one-way links; both are required |
| NSG | `lab01-nsg-hub` | Azure default rules only |
| NSG | `lab01-nsg-spoke` | Allows ICMP + SSH from hub, denies all other VNet traffic |
| *(optional)* 2× VM | `lab01-vm-hub`, `lab01-vm-spoke` | Ubuntu 24.04, Standard_B1s, **no public IPs** |

## Deploy

**Prerequisites:** an Azure subscription, the [Az PowerShell module](https://learn.microsoft.com/powershell/azure/install-azure-powershell), and the [Bicep CLI](https://learn.microsoft.com/azure/azure-resource-manager/bicep/install) (`winget install Microsoft.Bicep`).

```powershell
cd labs\01-vnet-peering-nsg

# Network only: VNets, peering, NSGs (no compute cost)
.\deploy.ps1

# Full lab: adds two small test VMs so you can prove the rules work
.\deploy.ps1 -DeployTestVms
```

## Verify

```powershell
.\verify.ps1
```

The script checks peering state and effective NSG rules, then uses **Azure Run Command** to test traffic from the hub VM to the spoke VM. No public IPs or SSH keys are needed.

**Expected results**

| Test (hub → spoke) | Result | Why |
|---|---|---|
| Peering state | `Connected` on both sides | Peering links exist in both directions |
| `ping` | ✅ Replies | `Allow-ICMP-From-Hub` (priority 100) |
| TCP 22 | ✅ OPEN | `Allow-SSH-From-Hub` (priority 110) |
| TCP 80 | ❌ TIMED OUT | `Deny-All-VNet-Inbound` (priority 4000) |
| TCP 3389 | ❌ TIMED OUT | `Deny-All-VNet-Inbound` (priority 4000) |

> **TIMED OUT vs REFUSED:** a timeout means the NSG silently dropped the packet. "Refused" would mean the packet reached the VM but nothing was listening. That difference is how you tell a firewall problem from an application problem.

## Results

> 📸 Deployment screenshots coming soon. See **Expected results** above for what `verify.ps1` reports.

<!-- When screenshots are added to ./screenshots, replace the note above with:
| Peering connected | Connectivity test |
|---|---|
| ![Peering](screenshots/peering-connected.png) | ![Verify](screenshots/verify-output.png) |
-->

## Key concepts (AZ-104 notes)

- **Peering is not transitive.** If A↔B and B↔C are peered, A still can't reach C. You need a direct peering, or a hub with an NVA/Azure Firewall and user-defined routes.
- **Peering needs a link on both sides.** One link alone shows `Initiated`. It only becomes `Connected` when the reverse link exists.
- **Address spaces can't overlap.** Plan your IP ranges before you build. You can't peer 10.0.0.0/16 with 10.0.0.0/16.
- **NSGs are stateful.** Return traffic for an allowed connection is allowed automatically, so you don't write rules for replies.
- **Rules are processed by priority, lowest number first** (100–4096), and the first match wins. That's why the deny at 4000 overrides the built-in `AllowVnetInBound` at 65000.
- **The `VirtualNetwork` service tag covers peered VNets too,** not just the local one. That's why the default rules allow peered traffic until you deny it.
- **NSGs can attach to a subnet, a NIC, or both.** Inbound traffic is checked against the subnet NSG first, then the NIC NSG. Outbound goes the other way.
- **Troubleshooting tools:** *Effective security rules* on a NIC, and Network Watcher's *IP flow verify* and *Connection troubleshoot*.

## Clean up

```powershell
.\cleanup.ps1
```

Deletes the whole resource group. Always run this when you're done, especially if you deployed the test VMs.

## Skills demonstrated

`Azure Virtual Network` · `VNet Peering` · `Network Security Groups` · `Service Tags` · `Bicep (IaC)` · `Az PowerShell` · `Azure Run Command` · `Network troubleshooting`
