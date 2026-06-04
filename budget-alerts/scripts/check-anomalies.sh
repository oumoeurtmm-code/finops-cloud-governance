#!/usr/bin/env bash
# check-anomalies.sh — Check active cost anomalies and budget utilization
# Color-coded output: green = healthy, yellow = warning, red = critical

set -euo pipefail

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

echo "====================================================="
echo " FinOps Anomaly & Budget Status"
echo " Account: $ACCOUNT_ID"
echo " Time:    $(date -u '+%Y-%m-%d %H:%M UTC')"
echo "====================================================="
echo ""

echo "--- Active Cost Anomalies ---"
ANOMALIES=$(aws ce get-anomalies \
  --date-interval Start=$(date -d '-30 days' '+%Y-%m-%d' 2>/dev/null || date -v-30d '+%Y-%m-%d'),End=$(date '+%Y-%m-%d') \
  --query 'Anomalies[?AnomalyEndDate==`null`].[AnomalyId,RootCauses[0].Service,Impact.MaxImpact]' \
  --output text 2>/dev/null || echo "")

if [[ -z "$ANOMALIES" ]]; then
  echo -e "  ${GREEN}✅ No active anomalies detected${NC}"
else
  echo -e "  ${RED}⚠️  Active anomalies:${NC}"
  echo "$ANOMALIES" | while read -r id service impact; do
    echo -e "  ${RED}→ $service — Impact: \$$impact  (ID: $id)${NC}"
  done
fi

echo ""
echo "--- Budget Utilization ---"
aws budgets describe-budgets \
  --account-id "$ACCOUNT_ID" \
  --query 'Budgets[].[BudgetName,BudgetLimit.Amount,CalculatedSpend.ActualSpend.Amount]' \
  --output text 2>/dev/null | while read -r name limit actual; do
  if [[ -z "$actual" ]]; then actual="0"; fi
  PCT=$(echo "scale=0; ($actual / $limit) * 100" | bc 2>/dev/null || echo "0")
  if   [[ $PCT -ge 100 ]]; then COLOR=$RED ICON="🔴"
  elif [[ $PCT -ge 80  ]]; then COLOR=$YELLOW ICON="🟡"
  else                           COLOR=$GREEN  ICON="🟢"
  fi
  echo -e "  ${COLOR}${ICON} ${name}: \$${actual} / \$${limit} (${PCT}%)${NC}"
done

echo ""
