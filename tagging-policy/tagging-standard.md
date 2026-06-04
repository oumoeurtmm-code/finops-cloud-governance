# Enterprise AWS Tagging Standard

This document defines the mandatory tagging schema applied to all AWS resources in this governance framework. Consistent tagging is the foundation of FinOps — without it, cost allocation, chargeback, and anomaly detection are unreliable.

---

## Mandatory Tags

All resources **must** have these tags at creation:

| Tag Key | Description | Example Values |
|---|---|---|
| `Project` | Project or workload name | `finops-governance`, `aws-cert-study` |
| `Environment` | Lifecycle stage | `prod`, `staging`, `dev`, `learning` |
| `Owner` | IAM username or team alias | `oumoeurtmm`, `platform-team` |
| `CostCenter` | Billing/chargeback code | `cloud-ops`, `personal-dev`, `security` |
| `ManagedBy` | Provisioning method | `terraform`, `cloudformation`, `manual`, `script` |

## Recommended Tags

| Tag Key | Description | Example Values |
|---|---|---|
| `Team` | Owning team | `platform-engineering`, `security-ops` |
| `Application` | App or service name | `cost-dashboard`, `identity-service` |
| `DataClassification` | Sensitivity level | `public`, `internal`, `confidential` |
| `AutoShutdown` | Scheduled shutdown eligibility | `true`, `false` |
| `CostOptimization` | Right-sizing or savings plan candidate | `rightsizing-candidate`, `reserved-eligible` |

---

## Enforcement Policy

### AWS Config Rule (Recommended)
Use `required-tags` managed rule in AWS Config to detect non-compliant resources.

### Tag Policy via AWS Organizations
For multi-account environments, enforce tag keys at the organization level:

```json
{
  "tags": {
    "Project": {
      "tag_key": { "@@assign": "Project" },
      "tag_value": { "@@assign": ["*"] },
      "enforced_for": {
        "@@assign": ["ec2:instance", "rds:db", "s3:bucket"]
      }
    }
  }
}
```

### Audit Untagged Resources

```bash
# Find all resources missing the Project tag
aws resourcegroupstaggingapi get-resources \
  --tag-filters Key=Project \
  --query 'ResourceTagMappingList[].ResourceARN' \
  --output text

# Inverse: resources WITHOUT the tag
aws resourcegroupstaggingapi get-resources \
  --query 'ResourceTagMappingList[?!Tags[?Key==`Project`]].ResourceARN'
```

---

## Cost Allocation with Cost Explorer

Once tagging is consistent:

1. Enable **Cost Allocation Tags** in AWS Billing Console
2. Select your mandatory tag keys
3. Allow 24 hours for tags to appear in Cost Explorer
4. Create **Cost Explorer reports grouped by tag** for chargeback/showback

---

## FinOps Principle

> "If it's not tagged, it's not governed."

Tagging must be enforced at provisioning time — not retrofitted after the fact. Use IaC (Terraform, CloudFormation) with required tag variables to ensure compliance by default.
