# OldFashioned Corp. — Cloud Governance, Monitoring & Next Steps

**Deliverable 2 – Assessment: The Engineer**
**Cloud Adoption Framework (CAF) Recommendations**

---

## 1. Executive Summary

OldFashioned Corp. faces critical operational risks: frequent server outages, zero observability, shared credentials, manual USB-based deployments, and no auditing capability. This document presents a comprehensive governance, monitoring, and operational strategy aligned with the Cloud Adoption Framework (CAF) to transform the company into a secure, resilient, and scalable cloud-native operation.

The recommendations are organized around four pillars: Security and Access Management, Monitoring and Observability, Governance at Scale, and Incident Response. Each section maps directly to the business goals defined by the new CTO, Jeremy.

---

## 2. Security and Access Management

The current security posture at OldFashioned Corp. is critically vulnerable. Passwords are stored in plaintext, credentials are shared across teams, and there is no structured access control. This section defines the identity and access management strategy required to achieve ISO 27001 and PCI-DSS compliance.

### 2.1 Identity with Azure AD (Entra ID)

All 120 employees must be onboarded into Microsoft Entra ID (formerly Azure AD) as the single source of identity. This eliminates shared accounts and provides a centralized, auditable authentication system.

- **Multi-Factor Authentication (MFA):** Enforced for all users via Conditional Access policies. MFA alone blocks over 99.9% of account compromise attacks according to Microsoft security research.
- **Conditional Access:** Policies will enforce MFA from untrusted networks, block legacy authentication protocols, and require compliant devices for access to sensitive resources.
- **Single Sign-On (SSO):** Reduces password fatigue and eliminates the incentive to share credentials, directly addressing the shared accounts problem.

### 2.2 Role-Based Access Control (RBAC)

RBAC ensures that every employee has only the permissions required by their job function, enforcing the principle of least privilege. The following table outlines the proposed role mapping:

| Role | Azure RBAC Role | Scope & Justification |
|------|-----------------|----------------------|
| CTO (Jeremy) | Owner | Management Group level – full control for strategic decisions |
| IT Administrators | Contributor | Resource Group level – can deploy and manage resources but cannot modify access policies |
| Developers | Website Contributor | App Service only – can deploy code but not modify infrastructure |
| Finance / Auditors | Reader + Cost Mgmt Reader | Subscription level – read-only access for compliance auditing and cost review |

### 2.3 Secrets Management

All secrets, connection strings, API keys, and certificates must be stored in Azure Key Vault. This immediately solves the plaintext password problem. Access to Key Vault is governed by RBAC policies, ensuring only authorized services and personnel can retrieve sensitive data. Key Vault also provides automatic key rotation and full auditing of every access event.

---

## 3. Monitoring and Observability

The current state of operations at OldFashioned Corp. is entirely reactive: the IT team discovers outages only when customers complain, or worse, when the cleaning staff accidentally unplugs the server. This section defines a proactive observability strategy built on three pillars: logs, metrics, and alerts.

### 3.1 Azure Monitor and Log Analytics

The Log Analytics Workspace deployed in Phase 1 serves as the centralized data store. All Azure resources will send diagnostic logs and metrics to this workspace, enabling unified querying with Kusto Query Language (KQL).

- **Diagnostic Settings:** Enabled on every resource (App Service, NSG, VNet) to capture operational logs, request traces, and security events.
- **Application Insights:** Integrated into the .NET application for end-to-end request tracing, dependency mapping, and performance monitoring. This provides deep visibility into the monolithic application's behavior.
- **Retention:** 90-day retention configured by default, meeting most compliance requirements. Archival to Azure Storage can extend this to years if needed for PCI-DSS.

### 3.2 Alerting Strategy

Alerts will be configured to proactively notify the IT team before issues escalate. The alerting strategy follows a severity-based model:

| Severity | Condition | Action | Target |
|----------|-----------|--------|--------|
| Critical (Sev 0) | App Service down or HTTP 5xx > 10% for 5 min | SMS + Email + Teams | On-call engineer |
| Warning (Sev 1) | CPU > 80% for 15 min or response time > 3s | Email + Teams | IT team channel |
| Info (Sev 2) | NSG denied connection spike or unusual login location | Log + Dashboard | Security review |

### 3.3 Dashboards

Azure Workbooks will be configured to provide real-time dashboards visible to both technical and non-technical stakeholders. Key dashboards include: an Infrastructure Health overview showing uptime SLA compliance, an Application Performance dashboard displaying response times, throughput, and error rates, and a Security Events view tracking failed logins, NSG denials, and Key Vault access anomalies. These dashboards directly support the goal of increasing investor confidence through transparency.

---

## 4. Governance at Scale

### 4.1 Management Groups and Azure Policy

As the cloud environment grows, governance must scale with it. Azure Management Groups provide a hierarchical structure above subscriptions, allowing policies to be applied consistently across the entire organization.

- **Azure Policy:** Automated guardrails that enforce compliance in real time. Policies will audit or deny non-compliant configurations, such as storage accounts without encryption, resources deployed outside approved regions, or resources missing mandatory tags.
- **Policy Initiatives:** Pre-built policy sets for ISO 27001 and PCI-DSS will be assigned at the Management Group level. This provides automated compliance scanning and addresses the goal of covering at least 50% of these controls.

### 4.2 Multi-Region and High Availability

To meet the SLA target of maximum 1 hour of downtime per month, the architecture must extend across multiple Azure regions. The proposed strategy deploys the primary workload in West Europe and a secondary (disaster recovery) instance in North Europe.

- **Active-Passive Configuration:** The primary region handles all production traffic. The secondary region maintains a warm standby of the App Service and a read replica of any databases. Azure Front Door provides global load balancing and automatic failover.
- **Recovery Objectives:** Recovery Time Objective (RTO) of 15 minutes and Recovery Point Objective (RPO) of 5 minutes, achieved through continuous data replication and automated failover routing.
- **Data Residency:** Both regions are within the EU, ensuring GDPR compliance for a European manufacturer.

### 4.3 Cost Control (FinOps)

Without cost governance, cloud adoption often leads to uncontrolled spending. The following FinOps practices will be implemented from day one:

- **Azure Cost Management:** Provides cost analysis dashboards segmented by resource group, tag, and service. Monthly budget alerts will notify stakeholders when spending approaches defined thresholds (e.g., 80% and 100% of budget).
- **Mandatory Tagging Policy:** An Azure Policy will deny the creation of any resource missing the required tags: Project, Environment, Owner, and CostCenter. This ensures every Azure asset has a clear owner and purpose, solving the lack of inventory management.
- **Reserved Instances:** For predictable workloads like the App Service Plan, 1-year reserved capacity pricing can reduce costs by up to 40% compared to pay-as-you-go rates.

---

## 5. Incident Response and Operational Readiness

### 5.1 CI/CD with Azure DevOps

The single most impactful operational change is replacing USB-stick deployments with a Git-based CI/CD pipeline. Azure DevOps will serve as the central platform for source control, build automation, and release management.

- **Git Repository:** All infrastructure code (Terraform) and application code (.NET) will be version-controlled in Azure Repos, eliminating the _v1/_v2 spreadsheet versioning problem.
- **Pull Request Workflow:** Every change requires a Pull Request with at least one reviewer. This creates an auditable trail of who changed what, when, and why – solving the traceability and blame-shifting problems.
- **Automated Deployment to Test:** When a PR is merged to the main branch, an Azure Pipeline automatically builds, tests, and deploys to a staging App Service slot. This catches issues before they reach production.
- **Manual Approval for Production:** The production deployment stage requires an explicit approval from a designated gatekeeper (e.g., a senior engineer or Jeremy). This provides the traceability and control required by the business goals.

### 5.2 Incident Response Plan

A structured incident response process will replace the current chaos of blame-shifting and reactive firefighting:

| Phase | Action | Tool | Owner |
|-------|--------|------|-------|
| Detect | Automated alert fires | Azure Monitor + Action Groups | Monitoring system |
| Triage | On-call engineer assesses severity | Log Analytics + App Insights | On-call rotation (PagerDuty) |
| Respond | Apply fix or failover to DR region | Azure DevOps pipeline or Front Door | IT team lead |
| Recover | Validate service health, close alert | Azure Monitor dashboards | Incident commander |
| Review | Blameless post-mortem | Documented in Azure DevOps Wiki | Full team + CTO |

### 5.3 Runbooks and Automation

Common incident responses will be codified as Azure Automation Runbooks. For example, if the App Service becomes unhealthy, a runbook can automatically restart the app, scale up the plan, or trigger a failover to the DR region. This reduces mean time to recovery (MTTR) and ensures consistent responses regardless of which engineer is on call.

---

## 6. Alignment with Business Goals

The following table maps each recommendation to the specific business goals established in the assessment scenario:

| Business Goal | How This Plan Addresses It |
|---------------|---------------------------|
| Secure, scalable, self-healing environment | App Service PaaS + Entra ID + RBAC + NSG + Key Vault |
| Max 1 hour downtime/month | Dual-region with Azure Front Door failover (RTO: 15 min) |
| 50% ISO 27001 / PCI-DSS controls | Azure Policy initiatives + Key Vault + MFA + RBAC + audit logging |
| Git-based workflow with PRs | Azure DevOps Repos with branch policies and required reviewers |
| Auto deploy to test after PR merge | Azure Pipelines CI/CD with staging slot deployment |
| Manual approval for production | Pipeline approval gates with designated gatekeeper |
| Investor confidence | Compliance dashboards, cost transparency, audit trails |
| DR region for high availability | West Europe (primary) + North Europe (secondary) with Front Door |
| Reduce burnout | PaaS (no OS patching), automation runbooks, proactive alerting |

---

## 7. Conclusion

This governance plan provides OldFashioned Corp. with a clear, actionable roadmap from their current fragile state to a modern, cloud-native operation. By implementing Entra ID with MFA and RBAC, the company eliminates its most critical security vulnerabilities. Azure Monitor and Log Analytics transform the IT team from reactive firefighters into proactive operators. Azure Policy and Management Groups ensure that compliance scales automatically. Finally, Azure DevOps replaces the manual, unauditable deployment process with a traceable, automated pipeline.

Combined with the foundational Landing Zone deployed in Deliverable 1, these recommendations provide the technical and organizational framework Jeremy needs to drive OldFashioned Corp.'s cloud transformation with confidence.