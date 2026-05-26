#!/usr/bin/env bash
# Run a backtesting simulation against the configured tickers.
#
# Usage:
#   bash hedge_fund/run_backtest.sh                        # defaults from config.sh
#   bash hedge_fund/run_backtest.sh NVDA,VOO               # override tickers
#   bash hedge_fund/run_backtest.sh NVDA 2023-01-01 2023-12-31
#
# Override any setting via env vars before calling:
#   DEFAULT_MODEL=claude-opus-4-7 bash hedge_fund/run_backtest.sh NVDA
#   DEFAULT_INITIAL_CASH=500000   bash hedge_fund/run_backtest.sh NVDA
set -euo pipefail

source "$(dirname "$0")/config.sh"
check_env

TICKERS="${1:-$DEFAULT_TICKERS}"
START_DATE="${2:-$DEFAULT_START_DATE}"
END_DATE="${3:-$DEFAULT_END_DATE}"

echo "════════════════════════════════════════════════════════════"
echo " Backtest"
echo "  Tickers : $TICKERS"
echo "  Window  : $START_DATE → $END_DATE"
echo "  Model   : $DEFAULT_MODEL"
echo "  Capital : \$$DEFAULT_INITIAL_CASH"
echo "════════════════════════════════════════════════════════════"
echo ""

cd "$HEDGE_FUND_DIR"
poetry run python src/backtester.py \
    --tickers "$TICKERS" \
    --model   "$DEFAULT_MODEL" \
    --analysts-all \
    --start-date "$START_DATE" \
    --end-date   "$END_DATE" \
    --initial-cash "$DEFAULT_INITIAL_CASH" \
    --margin-requirement "$DEFAULT_MARGIN_REQUIREMENT"
