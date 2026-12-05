# Contributing to Azure Labs

Thanks for your interest! This is a personal portfolio project, but issues and pull requests are welcome.

## Before you start

- For anything bigger than a small fix, **open an issue first** so we can agree on the approach.
- Found a security problem? Don't open an issue. See [SECURITY.md](SECURITY.md).
- **Never include real customer, employer or tenant data** (names, IPs, IDs, configs or screenshots) in issues, commits or pull requests. Use Microsoft's fictional names (Contoso, Fabrikam, Northwind) and documentation IP ranges (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`).

## Local setup

```powershell
# Prerequisites
winget install Microsoft.Bicep
Install-PSResource Az.Accounts, Az.Resources, Az.Network, Az.Compute -Scope CurrentUser

# Validate a template without deploying
bicep lint .\labs\01-vnet-peering-nsg\main.bicep
```

## Project rules

- One lab per folder under `labs/`, numbered (`02-...`), with `main.bicep`, `deploy.ps1`, `verify.ps1`, `cleanup.ps1` and a `README.md` (objective, diagram, expected results, key concepts).
- `bicep lint` must pass with no errors.
- Compute must be optional and use the smallest practical SKU.
- Don't commit build output (`main.json`). It's gitignored.

## Pull requests

1. Fork the repo and create a branch from `main`.
2. Make your change and keep it focused on one thing.
3. Make sure the checks above pass.
4. Use a clear commit message, for example `Add stale guest account check` or `Fix port range parsing for 80-443`.
5. Open the pull request and describe **what** changed and **why**.

## License

By contributing, you agree your contribution is licensed under this repository's [MIT License](LICENSE).
