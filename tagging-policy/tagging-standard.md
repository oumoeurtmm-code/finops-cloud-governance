# AWS Cost Allocation Tagging Standard (Lab)

A practical tagging standard for answering two questions: **Which project incurred the cost, and who can explain it?** This is a portfolio lab, not evidence of production deployment or organization-wide enforcement.

## Tagging standard

These keys are required by the **example policy** for supported resources in scope. They are not automatically enforced by this page. Use exact key spelling and nonblank values.

| Tag Key | Description | Example Values |
|---|---|---|
| `Project` | Project or workload name | `finops-governance`, `aws-cert-study` |
| `Environment` | Lifecycle stage | `prod`, `staging`, `dev`, `learning` |
| `Owner` | Accountable team alias | `platform-team`, `data-team` |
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

## Run the lab offline

From the repository root, run:

```bash
python3 tagging-policy/check-project-tags.py
python3 tagging-policy/check-project-tags.py --test
```

Windows: replace `python3` with `py -3`. The built-in inventory is fictional. No credentials, network, or third-party packages are needed.

| Example instance | Tags | Expected result |
|---|---|---|
| A | `Project=alpha` | Valid |
| B | `Owner=platform-team` | Missing Project |
| C | No tags | Missing Project |
| D | `Project` with whitespace only | Blank value |
| E | `project=alpha` | Wrong key case |

The local check validates the exact `Project` key and value for this fixture. It does not query AWS, check every tag in the standard, or calculate spend.

## Optional: discover candidates in an approved AWS sandbox

In AWS Resource Explorer, select a view that indexes EC2 instances in the intended Region and includes tag data. Paste this query into the search box:

```text
region:us-east-1 resourcetype:ec2:instance -tag.key:Project
```

Change the Region and resource type to match your scope. The negative search finds indexed candidates without that key. Resource Explorer is case-insensitive: review exact key spelling and blank values in raw tags separately. Check view scope, indexing, supported resource types, and result limits before interpreting a zero or claiming coverage.

The Resource Groups Tagging API filter `Key=Project` does the opposite: it finds returned resources **with** the key. Inverting a filter over its returned inventory can still omit resources that have never been tagged.

## Separate detection, enforcement, and billing

- **Detection:** AWS Config’s `required-tags` rule can flag missing or invalid tags on supported recorded resources. It does not block creation.
- **Enforcement:** Basic AWS Organizations tag policies can validate supplied tags on supported operations. They do not require a missing key at creation. If presence is mandatory, separately test the required-key or provisioning control for the resource types and creation paths you actually use.
- **Cost allocation:** Activate the user-defined `Project` key in AWS Billing. AWS says the key can take up to 24 hours to appear for activation and up to another 24 hours to activate. On a closed billing period, group the chosen Cost Explorer metric by the active `Project` key. Keep unallocated cost visible and record an owner or next step. A missing inventory tag does not prove a billed gap, and unallocated spend is not savings.

### AWS references

- [Resource Explorer search examples](https://docs.aws.amazon.com/resource-explorer/latest/userguide/using-search-query-examples.html) and [search limits](https://docs.aws.amazon.com/resource-explorer/latest/apireference/API_Search.html)
- [Resource Groups Tagging API inventory limits](https://docs.aws.amazon.com/resourcegroupstagging/latest/APIReference/API_GetResources.html)
- [AWS Config required-tags](https://docs.aws.amazon.com/config/latest/developerguide/required-tags.html)
- [AWS Organizations tag-policy enforcement](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_tag-policies-enforcement.html)
- [Activating AWS cost allocation tags](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/activating-tags.html)
