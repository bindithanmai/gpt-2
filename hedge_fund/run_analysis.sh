#!/usr/bin/env bash
# Run a full multi-analyst analysis on one or more tickers
# using the trailing 3-month window (not a backtest — one shot at today's date).
#
# Usage:
#   bash hedge_fund/run_analysis.sh                       # default tickers
#   bash hedge_fund/run_analysis.sh NVDA,AAPL,MSFT        # custom ticker list
#   bash hedge_fund/run_analysis.sh NVDA --show-reasoning  # with agent reasoning
set -euo pipefail

source "$(dirname "$0")/config.sh"
check_env

TICKERS="${1:-$DEFAULT_TICKERS}"
EXTRA_FLAGS="${@:2}"

TODAY=$(date +%Y-%m-%d)
THREE_MONTHS_AGO=$(date -d "3 months ago" +%Y-%m-%d 2>/dev/null || \
                   python3 -c "from datetime import date; from dateutil.relativedelta import relativedelta; print((date.today()-relativedelta(months=3)).isoformat())")

echo "════════════════════════════════════════════════════════════"
echo " Multi-analyst Analysis"
echo "  Tickers : $TICKERS"
echo "  Window  : $THREE_MONTHS_AGO → $TODAY"
echo "  Model   : $DEFAULT_MODEL"
echo "════════════════════════════════════════════════════════════"
echo ""

cd "$HEDGE_FUND_DIR"
poetry run python src/main.py \
    --tickers    "$TICKERS" \
    --model      "$DEFAULT_MODEL" \
    --analysts-all \
    --start-date "$THREE_MONTHS_AGO" \
    --end-date   "$TODAY" \
    $EXTRA_FLAGS
