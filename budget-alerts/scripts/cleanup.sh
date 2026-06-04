#!/usr/bin/env bash
# cleanup.sh — Remove all budget alerts and anomaly monitors
# Run this to tear down the full FinOps alerting stack

set -euo pipefail

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

echo "==> Removing anomaly subscriptions..."
aws ce list-anomaly-subscriptions \
  --query 'AnomalySubscriptions[].SubscriptionArn' \
  --output text | tr '\t' '\n' | while read -r arn; do
  [[ -z "$arn" ]] && continue
  aws ce delete-anomaly-subscription --subscription-arn "$arn"
  echo "    Deleted: $arn"
done

echo "==> Removing anomaly monitors..."
aws ce list-anomaly-monitors \
  --query 'AnomalyMonitors[].MonitorArn' \
  --output text | tr '\t' '\n' | while read -r arn; do
  [[ -z "$arn" ]] && continue
  aws ce delete-anomaly-monitor --monitor-arn "$arn"
  echo "    Deleted: $arn"
done

echo "==> Removing AWS Budgets..."
for NAME in monthly-total-80pct monthly-total-100pct monthly-forecast-90pct; do
  aws budgets delete-budget \
    --account-id "$ACCOUNT_ID" \
    --budget-name "$NAME" 2>/dev/null && echo "    Deleted budget: $NAME" || echo "    Not found: $NAME"
done

echo ""
echo "✅ Cleanup complete."
