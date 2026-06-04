# FinOps Cloud Governance Framework

![AWS](https://img.shields.io/badge/AWS-FinOps-FF9900?style=flat&logo=amazon-aws&logoColor=white)
![FinOps](https://img.shields.io/badge/FinOps_Foundation-Certified_Practitioner-F5A623?style=flat&logoColor=white)
![Python](https://img.shields.io/badge/Python-boto3-3776AB?style=flat&logo=python&logoColor=white)
![Status](https://img.shields.io/badge/status-active-brightgreen?style=flat)

Production-grade AWS FinOps and cloud cost governance framework built by a **FinOps Certified Practitioner** and AWS Solutions Architect. Covers the full FinOps lifecycle: cost visibility, allocation, optimization, and governance — with real automation scripts and Python dashboards.

> Built by an IT professional with 13+ years of enterprise infrastructure experience, US Navy Veteran, transitioning into cloud cost engineering and governance roles.

---

## Framework Components

| Module | Description | Status |
|---|---|---|
| [Tagging Policy](./tagging-policy/) | Enterprise tagging standard, enforcement scripts, compliance audit | ✅ Complete |
| [Budget Alerts & Anomaly Detection](./budget-alerts/) | AWS Budgets + Cost Anomaly Detection + SNS alerting + Slack webhook | ✅ Complete |
| [Cost Explorer Dashboard](./cost-explorer-dashboard/) | Python terminal dashboard — cost by service, by tag, 7-day trend, right-sizing recs | ✅ Complete |
| [Cost Optimization Playbook](./cost-optimization/) | Savings Plans, Reserved Instances, right-sizing, idle resource cleanup | 🔵 In Progress |
| [Chargeback & Showback Model](./chargeback-model/) | Team-level cost allocation, reporting templates, stakeholder dashboards | 🔵 In Progress |
| [FinOps Maturity Assessment](./maturity-assessment/) | Crawl/Walk/Run scoring model mapped to FinOps Foundation framework | 📝 Planned |

---

## FinOps Principles Applied

- **Shift-Left Costing** — cost impact evaluated before any infrastructure change
- **Tagging First** — every resource tagged at creation for allocation and chargeback
- **Anomaly Detection** — automated alerting on unexpected spend spikes ($2 threshold minimum)
- **Resource Lifecycle** — every provisioned resource has an explicit cleanup strategy
- **Governance Over Restriction** — policy-driven guardrails, not hard blocks

---

## Repository Structure

```
finops-cloud-governance/
├── tagging-policy/
│   ├── tagging-standard.md          # Enterprise tagging schema
│   ├── scripts/
│   │   ├── audit-tags.sh            # Find untagged resources
│   │   └── enforce-tags.py          # Auto-tag resources by policy
├── budget-alerts/
│   ├── scripts/
│   │   ├── create-budgets.sh        # 3-tier AWS Budgets + SNS
│   │   ├── setup-anomaly.sh         # Cost Anomaly Monitor setup
│   │   ├── check-anomalies.sh       # CLI anomaly status checker
│   │   └── cleanup.sh              # Full teardown
│   ├── monitor.py                   # Python financial health dashboard
├── cost-explorer-dashboard/
│   ├── dashboard.py                 # ASCII terminal dashboard
│   ├── scripts/
│   │   ├── setup.sh                # Read-only IAM policy for CE API
│   │   ├── query-costs.sh          # CLI cost queries with --days flag
│   │   └── cleanup.sh
├── cost-optimization/
│   ├── savings-plans-strategy.md
│   ├── right-sizing-guide.md
│   └── scripts/
│       └── find-idle-resources.sh
└── chargeback-model/
    ├── chargeback-template.md
    └── allocation-strategy.md
```

---

## Tagging Standard (Summary)

All resources in this framework use a consistent tagging schema for cost allocation:

| Tag Key | Example Value | Purpose |
|---|---|---|
| `Project` | `finops-governance` | Cost allocation by project |
| `Environment` | `prod` / `staging` / `dev` | Lifecycle tracking |
| `Owner` | `oumoeurtmm` | Accountability |
| `CostCenter` | `cloud-ops` | Chargeback routing |
| `ManagedBy` | `terraform` / `manual` / `script` | Operational tracking |
| `Team` | `platform-engineering` | Showback reporting |

---

## Prerequisites

```bash
# AWS CLI v2
aws --version

# Python 3.8+ with boto3
pip install boto3

# Verify authentication
aws sts get-caller-identity
```

---

## Quick Start — Budget Alerts

```bash
git clone https://github.com/oumoeurtmm-code/finops-cloud-governance.git
cd finops-cloud-governance/budget-alerts

# Set your notification email
export ALERT_EMAIL="your@email.com"

# Deploy 3-tier budgets + anomaly detection
bash scripts/create-budgets.sh
bash scripts/setup-anomaly.sh

# Check status
bash scripts/check-anomalies.sh

# Clean up when done
bash scripts/cleanup.sh
```

---

## Quick Start — Cost Explorer Dashboard

```bash
cd cost-explorer-dashboard

# Set up read-only IAM access for Cost Explorer API
bash scripts/setup.sh

# Run the dashboard
python3 dashboard.py

# Query specific time windows
bash scripts/query-costs.sh --days 30
```

---

## Related Projects

- [aws-cloud-labs](https://github.com/oumoeurtmm-code/aws-cloud-labs) — AWS infrastructure lab series with FinOps controls embedded
- [cloud-security-baseline](https://github.com/oumoeurtmm-code/cloud-security-baseline) — IAM design, CIS benchmarks, and security controls

---

<div align="center">
  <sub>Built with discipline · Powered by cloud · Secured by default</sub>
</div>
