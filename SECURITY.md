# Security Policy

## Reporting a vulnerability

**Please don't open a public issue for security problems.**

Report it privately through GitHub instead: go to the **Security** tab of this repository and click **Report a vulnerability**. Only the maintainer can see the report.

Please include:
- what you found and where (file and line if you can)
- steps to reproduce
- what impact you think it has

I'll acknowledge the report as soon as I can and keep you updated while it's fixed. Please give me a reasonable amount of time to release a fix before you disclose it publicly.

## What counts as a security issue here

- Bicep templates that deploy insecure configurations by mistake (for example an NSG rule that is wider than documented, or a public IP where none is intended)
- Scripts that could expose credentials, delete resources outside the lab's resource group, or act on the wrong subscription

## Safe use

- These labs are for **learning and demonstration**. Deploy them to a personal or sandbox subscription, never to production or a customer environment.
- Every lab deploys into its own resource group, and `cleanup.ps1` deletes only that group.
- Never commit subscription IDs, tenant IDs, passwords or keys. The deploy scripts prompt for secrets at runtime.

## Supported versions

Only the latest version on the `main` branch gets security fixes.
