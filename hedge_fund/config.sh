#!/usr/bin/env bash
# Shared configuration for all hedge fund runner scripts.
# Source this file at the top of each script: source "$(dirname "$0")/config.sh"

# ── Path to the cloned ai-hedge-fund repo ─────────────────────────────────────
HEDGE_FUND_DIR="${HEDGE_FUND_DIR:-/home/user/ai-hedge-fund}"

# ── LLM backend ───────────────────────────────────────────────────────────────
# claude-opus-4-7      → most capable, highest cost
# claude-sonnet-4-6    → best cost/performance balance
# claude-haiku-4-5-20251001 → fastest and cheapest
DEFAULT_MODEL="${DEFAULT_MODEL:-claude-sonnet-4-6}"

# ── Default tickers ───────────────────────────────────────────────────────────
# NVDA – NVIDIA Corporation (semiconductor/AI GPU leader)
# VOO  – Vanguard S&P 500 ETF (NOTE: ETF financials differ from stocks;
#         some fundamental analysts may produce less meaningful signals)
# Add or remove tickers here; comma-separated, no spaces
DEFAULT_TICKERS="${DEFAULT_TICKERS:-NVDA}"

# ── Backtest window ───────────────────────────────────────────────────────────
DEFAULT_START_DATE="${DEFAULT_START_DATE:-2024-01-01}"
DEFAULT_END_DATE="${DEFAULT_END_DATE:-2024-12-31}"

# ── Portfolio defaults ─────────────────────────────────────────────────────────
DEFAULT_INITIAL_CASH="${DEFAULT_INITIAL_CASH:-100000}"
DEFAULT_MARGIN_REQUIREMENT="${DEFAULT_MARGIN_REQUIREMENT:-0.0}"

# ── Helpers ───────────────────────────────────────────────────────────────────
check_env() {
    if [[ ! -f "$HEDGE_FUND_DIR/.env" ]]; then
        echo "ERROR: $HEDGE_FUND_DIR/.env not found."
        echo "Run: bash hedge_fund/setup.sh"
        exit 1
    fi
    if [[ ! -d "$HEDGE_FUND_DIR" ]]; then
        echo "ERROR: ai-hedge-fund directory not found at $HEDGE_FUND_DIR"
        echo "Run: git clone https://github.com/virattt/ai-hedge-fund $HEDGE_FUND_DIR"
        exit 1
    fi
}
