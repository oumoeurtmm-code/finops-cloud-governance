# Savings Plans Strategy

Savings Plans are the most flexible AWS commitment discount mechanism. This guide covers selection strategy, coverage analysis, and decision framework.

---

## Savings Plans Types

| Type | Flexibility | Discount | Best For |
|---|---|---|---|
| **Compute Savings Plans** | Any EC2, Lambda, Fargate — any region, OS, instance family | Up to 66% | Most workloads — highest flexibility |
| **EC2 Instance Savings Plans** | Specific instance family + region | Up to 72% | Stable, predictable EC2 workloads |
| **SageMaker Savings Plans** | SageMaker only | Up to 64% | ML-heavy environments |

**Recommendation for most accounts:** Start with **Compute Savings Plans** — maximum flexibility, applies automatically across services.

---

## Coverage Analysis Workflow

```bash
# Check current On-Demand spend (what you could be saving)
aws ce get-savings-plans-coverage \
  --time-period Start=$(date -d '-30 days' '+%Y-%m-%d'),End=$(date '+%Y-%m-%d') \
  --granularity MONTHLY \
  --query 'SavingsPlansCoverages[].Coverage.{CoveredHours:CoveredHours,TotalRunningHours:TotalRunningHours,CoveragePercentage:CoveragePercentage}'

# Check current utilization of existing commitments
aws ce get-savings-plans-utilization \
  --time-period Start=$(date -d '-30 days' '+%Y-%m-%d'),End=$(date '+%Y-%m-%d') \
  --granularity MONTHLY
```

---

## Purchase Decision Framework

1. **Analyze baseline spend** — Look at the lowest On-Demand spend over the past 3 months. That's your safe commitment floor.
2. **Start at 70-80% of baseline** — Never commit 100% of baseline on first purchase. Leave room for workload changes.
3. **Choose 1-year over 3-year initially** — Flexibility outweighs the additional ~5% savings at this stage.
4. **Choose No Upfront or Partial Upfront** — Preserve cash flow unless the discount math clearly favors full upfront.
5. **Re-evaluate quarterly** — Savings Plans are not set-and-forget. Adjust as workloads evolve.

---

## FinOps Principle

> "Buy what you'll definitely use. Optimize the rest with Spot or rightsizing."

Over-committing to Savings Plans locks budget and reduces flexibility. Under-committing leaves money on the table. The goal is a **coverage rate of 70-80%** with commitments, and the remainder handled by rightsizing and Spot.
