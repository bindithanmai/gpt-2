#!/usr/bin/env bash
# One-time setup: create .env in the ai-hedge-fund directory.
# Run this before any other hedge_fund/ script.
set -euo pipefail

source "$(dirname "$0")/config.sh"

REPO_URL="https://github.com/virattt/ai-hedge-fund"

# ── 1. Clone if missing ───────────────────────────────────────────────────────
if [[ ! -d "$HEDGE_FUND_DIR" ]]; then
    echo "Cloning ai-hedge-fund..."
    git clone "$REPO_URL" "$HEDGE_FUND_DIR"
fi

# ── 2. Install Python deps ────────────────────────────────────────────────────
cd "$HEDGE_FUND_DIR"
if ! command -v poetry &>/dev/null; then
    pip install poetry --quiet
fi
poetry install --no-root --quiet

# ── 3. Create .env ────────────────────────────────────────────────────────────
ENV_FILE="$HEDGE_FUND_DIR/.env"
if [[ -f "$ENV_FILE" ]]; then
    echo ".env already exists. Skipping creation."
    echo "To reset it, delete $ENV_FILE and re-run this script."
else
    echo "Creating $ENV_FILE ..."
    cat > "$ENV_FILE" <<'EOF'
# ── Required: financial data ──────────────────────────────────────────────────
# Get your key at https://financialdatasets.ai/
FINANCIAL_DATASETS_API_KEY=your-financialdatasets-key-here

# ── Required: at least one LLM provider ───────────────────────────────────────
# Anthropic (Claude) — recommended; get key at https://console.anthropic.com/
ANTHROPIC_API_KEY=your-anthropic-key-here

# Optional other providers:
# OPENAI_API_KEY=
# DEEPSEEK_API_KEY=
# GROQ_API_KEY=
# GOOGLE_API_KEY=
# XAI_API_KEY=
EOF
    echo ""
    echo ">>> Edit $ENV_FILE and fill in both API keys before running."
    echo "    FINANCIAL_DATASETS_API_KEY  https://financialdatasets.ai/"
    echo "    ANTHROPIC_API_KEY           https://console.anthropic.com/"
fi

echo ""
echo "Setup complete. Next steps:"
echo "  bash hedge_fund/run_backtest.sh         # NVDA backtest, 2024"
echo "  bash hedge_fund/run_debate.sh NVDA      # Buffett vs Cathie Wood on NVDA"
echo "  bash hedge_fund/run_analysis.sh NVDA    # all analysts, today's window"
