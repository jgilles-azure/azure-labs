# ☁️ Azure Labs

![Azure](https://img.shields.io/badge/Microsoft%20Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)
![Bicep](https://img.shields.io/badge/IaC-Bicep-0078D4?style=for-the-badge)
![PowerShell](https://img.shields.io/badge/PowerShell%207-5391FE?style=for-the-badge&logo=powershell&logoColor=white)

Hands-on Azure infrastructure labs built while preparing for **Microsoft Certified: Azure Administrator Associate (AZ-104)**.

Every lab is **deployed as code with Bicep**, can be **verified with a script**, and is **torn down with one command**. Each one includes an architecture diagram, expected results, and the key concepts behind it.

## Labs

| # | Lab | Topics | AZ-104 domain | Status |
|---|---|---|---|---|
| 01 | [VNet Peering + NSG](labs/01-vnet-peering-nsg/) | VNets, peering, NSG rules, service tags | Virtual networking | ✅ Complete |
| 02 | Private Endpoint + Storage | Private endpoints, private DNS zones, storage firewall | Storage / networking | 🔜 Planned |
| 03 | RBAC + Custom Role | Role assignments, scopes, custom role definitions | Identities & governance | 🔜 Planned |
| 04 | VM Backup + Recovery | Recovery Services vault, backup policy, restore | Monitor & maintain | 🔜 Planned |
| 05 | Standard Load Balancer | Backend pools, health probes, LB rules | Compute / networking | 🔜 Planned |

## Repository layout

```
azure-labs/
└── labs/
    └── 01-vnet-peering-nsg/
        ├── README.md        # objective, diagram, steps, expected results, notes
        ├── main.bicep       # infrastructure as code
        ├── deploy.ps1       # deploy to a new resource group
        ├── verify.ps1       # prove it works
        ├── cleanup.ps1      # delete everything
        └── screenshots/     # evidence from real deployments
```

## Getting started

```powershell
# Prerequisites
Install-Module Az -Scope CurrentUser
winget install Microsoft.Bicep

# Run a lab
git clone https://github.com/jgilles-azure/azure-labs.git
cd azure-labs\labs\01-vnet-peering-nsg
Connect-AzAccount
.\deploy.ps1
```

## 💲 Cost safety

- Each lab deploys into its **own resource group**, tagged `deleteAfterLab=true`.
- Compute is **optional** and uses the smallest practical SKUs.
- Every lab ships with a `cleanup.ps1`. **Run it when you're done.**
- Recommended: set a [budget alert](https://learn.microsoft.com/azure/cost-management-billing/costs/tutorial-acm-create-budgets) on your subscription.

---

© 2026 [Jeff Jean Gilles](https://github.com/jgilles-azure) · [LinkedIn](https://www.linkedin.com/in/jeff-jean-gilles-965297183) · [MIT License](LICENSE): you may reuse this, but keep my copyright notice.

Independent project, not affiliated with or endorsed by Microsoft or any other company named here. Product names belong to their owners.
