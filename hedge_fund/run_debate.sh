#!/usr/bin/env bash
# Pit Warren Buffett against Cathie Wood (and optionally more analysts)
# on a single ticker, with full reasoning shown.
#
# Usage:
#   bash hedge_fund/run_debate.sh NVDA                    # Buffett vs Cathie Wood
#   bash hedge_fund/run_debate.sh NVDA value              # value camp: Buffett, Graham, Munger
#   bash hedge_fund/run_debate.sh NVDA growth             # growth camp: Cathie, Lynch, Druckenmiller
#   bash hedge_fund/run_debate.sh NVDA all                # all 19 analysts
#   bash hedge_fund/run_debate.sh VOO buffett             # any single analyst
#
# The script always passes --show-reasoning so you see each analyst's logic.
set -euo pipefail

source "$(dirname "$0")/config.sh"
check_env

TICKER="${1:-NVDA}"
CAMP="${2:-head-to-head}"

case "$CAMP" in
    head-to-head|"")
        ANALYSTS="warren_buffett,cathie_wood"
        LABEL="Buffett vs Cathie Wood"
        ;;
    value)
        ANALYSTS="warren_buffett,ben_graham,charlie_munger,mohnish_pabrai,aswath_damodaran"
        LABEL="Value Camp"
        ;;
    growth)
        ANALYSTS="cathie_wood,peter_lynch,stanley_druckenmiller,phil_fisher,growth_analyst"
        LABEL="Growth Camp"
        ;;
    risk)
        ANALYSTS="nassim_taleb,michael_burry,sentiment_analyst,technical_analyst"
        LABEL="Risk/Contrarian Camp"
        ;;
    all)
        ANALYSTS=""  # empty → all analysts
        LABEL="All Analysts"
        ;;
    *)
        # Treat as a literal comma-separated analyst list or single analyst key
        ANALYSTS="$CAMP"
        LABEL="Custom: $CAMP"
        ;;
esac

echo "════════════════════════════════════════════════════════════"
echo " Debate / Analysis"
echo "  Ticker  : $TICKER"
echo "  Camp    : $LABEL"
echo "  Model   : $DEFAULT_MODEL"
echo "════════════════════════════════════════════════════════════"
echo ""

cd "$HEDGE_FUND_DIR"

ANALYST_FLAGS=""
if [[ -n "$ANALYSTS" ]]; then
    ANALYST_FLAGS="--analysts $ANALYSTS"
else
    ANALYST_FLAGS="--analysts-all"
fi

poetry run python src/main.py \
    --tickers "$TICKER" \
    --model   "$DEFAULT_MODEL" \
    $ANALYST_FLAGS \
    --start-date "$DEFAULT_START_DATE" \
    --end-date   "$DEFAULT_END_DATE" \
    --show-reasoning
