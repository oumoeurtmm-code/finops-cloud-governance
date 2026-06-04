#!/usr/bin/env bash
# create-budgets.sh — Deploy 3-tier AWS Budgets with SNS alerting
# FinOps Cloud Governance Framework
# Usage: ALERT_EMAIL=your@email.com bash create-budgets.sh

set -euo pipefail

ALERT_EMAIL="${ALERT_EMAIL:-}"
if [[ -z "$ALERT_EMAIL" ]]; then
  echo "ERROR: Set ALERT_EMAIL environment variable before running."
  exit 1
fi

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGION=$(aws configure get region || echo "us-east-1")

echo "==> Creating SNS topic for budget alerts..."
SNS_ARN=$(aws sns create-topic --name finops-budget-alerts --query TopicArn --output text)
aws sns subscribe \
  --topic-arn "$SNS_ARN" \
  --protocol email \
  --notification-endpoint "$ALERT_EMAIL"
echo "    SNS topic: $SNS_ARN"
echo "    Confirm the subscription email before alerts will deliver."

echo "==> Creating monthly budget — WARNING at 80%..."
aws budgets create-budget \
  --account-id "$ACCOUNT_ID" \
  --budget '{
    "BudgetName": "monthly-total-80pct",
    "BudgetLimit": {"Amount": "50", "Unit": "USD"},
    "TimeUnit": "MONTHLY",
    "BudgetType": "COST"
  }' \
  --notifications-with-subscribers "[
    {
      \"Notification\": {
        \"NotificationType\": \"ACTUAL\",
        \"ComparisonOperator\": \"GREATER_THAN\",
        \"Threshold\": 80,
        \"ThresholdType\": \"PERCENTAGE\"
      },
      \"Subscribers\": [{\"SubscriptionType\": \"SNS\", \"Address\": \"$SNS_ARN\"}]
    }
  ]"

echo "==> Creating monthly budget — CRITICAL at 100%..."
aws budgets create-budget \
  --account-id "$ACCOUNT_ID" \
  --budget '{
    "BudgetName": "monthly-total-100pct",
    "BudgetLimit": {"Amount": "50", "Unit": "USD"},
    "TimeUnit": "MONTHLY",
    "BudgetType": "COST"
  }' \
  --notifications-with-subscribers "[
    {
      \"Notification\": {
        \"NotificationType\": \"ACTUAL\",
        \"ComparisonOperator\": \"GREATER_THAN\",
        \"Threshold\": 100,
        \"ThresholdType\": \"PERCENTAGE\"
      },
      \"Subscribers\": [{\"SubscriptionType\": \"SNS\", \"Address\": \"$SNS_ARN\"}]
    }
  ]"

echo "==> Creating forecasted spend budget — alert at 90% of forecast..."
aws budgets create-budget \
  --account-id "$ACCOUNT_ID" \
  --budget '{
    "BudgetName": "monthly-forecast-90pct",
    "BudgetLimit": {"Amount": "50", "Unit": "USD"},
    "TimeUnit": "MONTHLY",
    "BudgetType": "COST"
  }' \
  --notifications-with-subscribers "[
    {
      \"Notification\": {
        \"NotificationType\": \"FORECASTED\",
        \"ComparisonOperator\": \"GREATER_THAN\",
        \"Threshold\": 90,
        \"ThresholdType\": \"PERCENTAGE\"
      },
      \"Subscribers\": [{\"SubscriptionType\": \"SNS\", \"Address\": \"$SNS_ARN\"}]
    }
  ]"

echo ""
echo "✅ Budget alerts deployed successfully."
echo "   Account: $ACCOUNT_ID"
echo "   SNS ARN: $SNS_ARN"
echo "   Budgets: monthly-total-80pct, monthly-total-100pct, monthly-forecast-90pct"
echo ""
echo "Next step: bash scripts/setup-anomaly.sh"
