# AI Hedge Fund — Ticker Adaptation

Wrapper scripts and config for running [virattt/ai-hedge-fund](https://github.com/virattt/ai-hedge-fund) with Claude as the LLM backend, pre-configured for NVDA / VOO and common run patterns.

## One-time setup

```bash
bash hedge_fund/setup.sh
```

This clones ai-hedge-fund (if needed), installs dependencies via Poetry, and creates `.env`.
**Fill in two keys before running anything:**

| Key | Where to get it |
|-----|----------------|
| `FINANCIAL_DATASETS_API_KEY` | https://financialdatasets.ai/ |
| `ANTHROPIC_API_KEY` | https://console.anthropic.com/ |

---

## Backtest

Runs every analyst against the ticker across a date window, tracking a virtual $100k portfolio.

```bash
# NVDA, all of 2024 (default)
bash hedge_fund/run_backtest.sh

# VOO, custom window
bash hedge_fund/run_backtest.sh VOO 2023-07-01 2024-06-30

# Multiple tickers, custom capital
DEFAULT_INITIAL_CASH=500000 bash hedge_fund/run_backtest.sh NVDA,MSFT 2024-01-01 2024-12-31
```

**Output:** Sharpe ratio, Sortino ratio, max drawdown, long/short ratio, vs S&P 500 benchmark.

---

## Buffett vs Cathie Wood debate

Runs analysts with full reasoning visible, so you see *why* each one gives its signal.

```bash
# Classic head-to-head on NVDA
bash hedge_fund/run_debate.sh NVDA

# Value camp (Buffett, Graham, Munger, Pabrai, Damodaran)
bash hedge_fund/run_debate.sh NVDA value

# Growth camp (Cathie, Lynch, Druckenmiller, Fisher, Growth analyst)
bash hedge_fund/run_debate.sh NVDA growth

# Risk/contrarian camp (Taleb, Burry, Sentiment, Technical)
bash hedge_fund/run_debate.sh NVDA risk

# All 19 analysts
bash hedge_fund/run_debate.sh NVDA all

# Any single analyst key
bash hedge_fund/run_debate.sh NVDA warren_buffett

# VOO — use ETF-compatible analysts
bash hedge_fund/run_debate.sh VOO "technical_analyst,sentiment_analyst,stanley_druckenmiller,nassim_taleb"
```

---

## Full multi-analyst analysis (no backtest, 3-month trailing window)

```bash
bash hedge_fund/run_analysis.sh NVDA
bash hedge_fund/run_analysis.sh NVDA,VOO --show-reasoning
```

---

## Switching models

Override `DEFAULT_MODEL` before any script call:

```bash
# Fastest / cheapest
DEFAULT_MODEL=claude-haiku-4-5-20251001 bash hedge_fund/run_debate.sh NVDA

# Most capable
DEFAULT_MODEL=claude-opus-4-7 bash hedge_fund/run_backtest.sh NVDA
```

Available Claude models (defined in `ai-hedge-fund/src/llm/api_models.json`):

| Model ID | Speed | Cost | Best for |
|----------|-------|------|----------|
| `claude-sonnet-4-6` | Fast | Mid | Default — good balance |
| `claude-opus-4-7` | Slower | High | Highest quality reasoning |
| `claude-haiku-4-5-20251001` | Fastest | Low | Quick iterations / testing |

---

## Ticker guide

See [`tickers.py`](tickers.py) for metadata and analyst recommendations per ticker.

```bash
python3 hedge_fund/tickers.py
```

### ETF note (VOO, QQQ, SPY)

ETFs have no earnings, no free cash flow, no competitive moat — so fundamental analysts
(Buffett, Graham, Munger, valuation) will produce weak/meaningless signals on them.
**For ETF backtests, use:**
```
technical_analyst, sentiment_analyst, stanley_druckenmiller, nassim_taleb, news_sentiment_analyst
```

---

## Config reference

All defaults live in [`config.sh`](config.sh) and can be overridden via env vars:

```bash
DEFAULT_MODEL          # claude-sonnet-4-6
DEFAULT_TICKERS        # NVDA
DEFAULT_START_DATE     # 2024-01-01
DEFAULT_END_DATE       # 2024-12-31
DEFAULT_INITIAL_CASH   # 100000
HEDGE_FUND_DIR         # /home/user/ai-hedge-fund
```

---

## Analyst roster

| Key | Persona | Style |
|-----|---------|-------|
| `warren_buffett` | Oracle of Omaha | Value, moat, intrinsic DCF |
| `cathie_wood` | Queen of Growth | Disruptive innovation, large TAM |
| `ben_graham` | Father of Value | Deep value, margin of safety |
| `charlie_munger` | Rational Thinker | Quality at fair price |
| `michael_burry` | Big Short | Contrarian, deep fundamental shorts |
| `peter_lynch` | 10-Bagger | PEG ratio, buy-what-you-know |
| `phil_fisher` | Scuttlebutt | Management quality, long-term growth |
| `stanley_druckenmiller` | Macro Investor | Macro trends, top-down |
| `nassim_taleb` | Black Swan | Tail risk, barbell, antifragility |
| `mohnish_pabrai` | Dhandho Investor | Clone of Buffett + margin of safety |
| `aswath_damodaran` | Dean of Valuation | Rigorous DCF, data-driven |
| `rakesh_jhunjhunwala` | Big Bull of India | Emerging market macro |
| `bill_ackman` | Activist | Strategic positions, concentration |
| `technical_analyst` | Chart Pattern | Price action, indicators |
| `fundamentals_analyst` | Financial Statements | Balance sheet, ratios |
| `valuation_analyst` | Valuation | Fair value models |
| `sentiment_analyst` | Market Sentiment | Behavioral, crowd |
| `news_sentiment_analyst` | News | News flow analysis |
| `growth_analyst` | Growth | Revenue growth, TAM expansion |
