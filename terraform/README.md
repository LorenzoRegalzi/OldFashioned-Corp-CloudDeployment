# OldFashioned Corp. – Azure Cloud Landing Zone

## Overview

This project deploys a foundational Azure Landing Zone for OldFashioned Corp. using **Terraform** as the Infrastructure as Code (IaC) tool. The goal is to replace the company's fragile on-premises infrastructure — characterized by manual USB-based deployments, zero observability, and frequent outages — with a secure, scalable, and self-healing cloud environment.

---

## What Was Deployed

The Terraform configuration provisions **7 interconnected Azure resources** that form a production-ready foundation:

| # | Resource | Purpose |
|---|----------|---------|
| 1 | **Resource Group** | Logical container for all resources; enables RBAC scoping and lifecycle management |
| 2 | **Virtual Network (VNet)** | Network isolation layer (`10.10.0.0/16`); replaces the flat, unprotected on-premises LAN |
| 3 | **Subnet** | Dedicated application tier (`10.10.1.0/24`) with delegation for App Service VNet Integration |
| 4 | **Network Security Group (NSG)** | Subnet-level firewall: allows only HTTPS inbound, denies everything else by default |
| 5 | **App Service Plan** | PaaS compute (Windows, S1 SKU) with auto-scaling capability |
| 6 | **App Service (Web App)** | Hosts the legacy .NET application with HTTPS enforcement, TLS 1.2 minimum, and FTPS disabled |
| 7 | **Log Analytics Workspace** | Centralized observability hub for logs, metrics, and alerting (90-day retention) |

---

## Why These Resources

Each resource was chosen to directly address a specific pain point from the OldFashioned Corp. scenario:

- **Resource Group + Tags**: Enables cost tracking and governance — solving the "no budgeting or inventory" problem. Every resource is tagged with `Project`, `Environment`, `Owner`, and `ManagedBy`.

- **VNet + Subnet + NSG**: Provides defense-in-depth networking. The NSG acts as a firewall (only HTTPS allowed), a massive improvement over the current server room with "no locks, no fire protection, nothing."

- **App Service Plan + Web App (PaaS over IaaS)**: This was a deliberate architectural decision. Instead of a "lift-and-shift" to Virtual Machines (which would still require OS patching and manual maintenance), a Platform as a Service approach eliminates the operational overhead that causes burnout. App Service provides self-healing, built-in TLS, deployment slots, and CI/CD integration — directly replacing the USB-stick deployment process.

- **Log Analytics Workspace**: Addresses the "no observability or alerting" pain point. This workspace serves as the foundation for Azure Monitor, Application Insights, and automated alerting. It enables the IT team to diagnose issues proactively rather than discovering outages when customers complain.

---

## Project Structure

```
terraform/
├── providers.tf     # Terraform and Azure provider configuration
├── variables.tf     # Input variables with sensible defaults
├── main.tf          # Core infrastructure resources (7 resources)
├── outputs.tf       # Useful outputs (URLs, IDs for downstream use)
└── README.md        # This file
```

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) >= 2.50
- An active Azure subscription

---

## How to Initialize and Deploy

### 1. Authenticate to Azure

```bash
az login
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
```

### 2. Initialize Terraform

```bash
cd terraform/
terraform init
```

This downloads the Azure provider plugin and initializes the working directory.

### 3. Review the Execution Plan

```bash
terraform plan
```

This generates a dry-run preview of all resources that will be created, allowing review before any changes are applied.

### 4. Deploy the Infrastructure

```bash
terraform apply
```

Type `yes` when prompted. Deployment typically completes in 2–4 minutes.

### 5. Verify the Deployment

After deployment, Terraform outputs the Web App URL:

```bash
terraform output web_app_url
```

You can also verify resources in the [Azure Portal](https://portal.azure.com) by navigating to the `OldFashioned-RG` Resource Group.

### 6. Tear Down (if needed)

```bash
terraform destroy
```

---

## How to Test

1. **Web App reachability**: Visit the URL from `terraform output web_app_url` — you should see the default Azure App Service page, confirming the app is running and TLS is active.
2. **NSG rules**: Verify in the Azure Portal that the NSG only allows HTTPS (port 443) inbound.
3. **Log Analytics**: Navigate to the Log Analytics Workspace in the portal and confirm it is in a `Succeeded` provisioning state.
4. **Terraform state**: Run `terraform show` to inspect the full state of all deployed resources.

---

## Design Decisions and Reflections

### Initial Design vs. Final Design

My initial approach considered a classic **lift-and-shift** using Azure Virtual Machines, which would have closely mirrored the existing on-premises server. However, I pivoted to **App Service (PaaS)** for the following reasons:

1. **Reduced operational burden**: VMs require OS patching, security updates, and manual scaling. App Service handles all of this automatically, directly addressing the team's burnout from "unnecessary emergencies."

2. **Self-healing**: If the application process crashes, App Service automatically restarts it. This moves toward the goal of maximum 1 hour of downtime per month.

3. **Built-in CI/CD support**: App Service integrates natively with Azure DevOps and GitHub Actions, enabling the Git-based workflow with pull requests that Jeremy envisions.

### Addition of NSG

The original plan did not include a Network Security Group. I added it after reviewing the scenario's emphasis on security ("no locks, no fire protection, nothing"). The NSG provides an essential layer of defense by restricting inbound traffic to HTTPS only.

### Addition of Log Analytics

Similarly, Log Analytics was added to provide a foundation for the observability strategy. Without it, alerts and diagnostics would have to be configured ad-hoc. Having a centralized workspace from day one enables a consistent monitoring approach across all future resources.

---

## Next Steps

This Landing Zone is the **Phase 1 foundation**. Planned future enhancements include:

- **Azure DevOps pipelines** for automated CI/CD (replacing USB deployments)
- **Azure AD (Entra ID)** with MFA and RBAC for identity management
- **Azure Monitor alerts** connected to the Log Analytics Workspace
- **Dual-region deployment** for disaster recovery and high availability
- **Azure Policy** for automated compliance guardrails (ISO 27001, PCI-DSS)
- **Azure Cost Management** with budgets and tagging policies

These are detailed in the accompanying **Governance, Monitoring, and Next Steps** document.
