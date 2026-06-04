#!/usr/bin/env bash
# setup-anomaly.sh — Configure AWS Cost Anomaly Detection
# Monitors for unexpected spend spikes above threshold
# Usage: ALERT_EMAIL=your@email.com THRESHOLD=10 bash setup-anomaly.sh

set -euo pipefail

ALERT_EMAIL="${ALERT_EMAIL:-}"
THRESHOLD="${THRESHOLD:-10}"

if [[ -z "$ALERT_EMAIL" ]]; then
  echo "ERROR: Set ALERT_EMAIL environment variable."
  exit 1
fi

echo "==> Creating Cost Anomaly Monitor (AWS services scope)..."
MONITOR_ARN=$(aws ce create-anomaly-monitor \
  --anomaly-monitor '{
    "MonitorName": "finops-service-monitor",
    "MonitorType": "DIMENSIONAL",
    "MonitorDimension": "SERVICE"
  }' \
  --query AnomalyMonitorArn --output text)
echo "    Monitor ARN: $MONITOR_ARN"

echo "==> Creating anomaly alert subscription (threshold: \$$THRESHOLD)..."
SUBSCRIPTION_ARN=$(aws ce create-anomaly-subscription \
  --anomaly-subscription "{
    \"SubscriptionName\": \"finops-anomaly-alert\",
    \"MonitorArnList\": [\"$MONITOR_ARN\"],
    \"Subscribers\": [{
      \"Address\": \"$ALERT_EMAIL\",
      \"Type\": \"EMAIL\"
    }],
    \"Threshold\": $THRESHOLD,
    \"Frequency\": \"DAILY\"
  }" \
  --query SubscriptionArn --output text)
echo "    Subscription ARN: $SUBSCRIPTION_ARN"

echo ""
echo "✅ Anomaly detection active."
echo "   Any daily spend anomaly exceeding \$$THRESHOLD will trigger an email alert."
