"""
Ticker presets and metadata for the hedge fund runs.

Reference this when deciding which tickers to pass to the runner scripts,
or import PRESETS into other Python tooling.

NOTE on ETFs (VOO, QQQ, SPY, etc.):
  Fundamental analysts (Buffett, Graham, valuation) will produce weaker signals
  because ETFs have no EPS, free cash flow, or competitive moat in the stock sense.
  Technical, sentiment, and macro analysts (Druckenmiller) work well on ETFs.
  If you want to benchmark *performance* against VOO during a backtest, pass it as
  a separate ticker alongside stocks rather than as the primary target.
"""

PRESETS: dict[str, dict] = {
    # ── AI / Semiconductors ───────────────────────────────────────────────────
    "nvda": {
        "ticker": "NVDA",
        "name": "NVIDIA Corporation",
        "sector": "Semiconductors / AI Infrastructure",
        "notes": "High growth, high valuation; Cathie Wood loves it, Buffett typically avoids.",
        "best_analysts": ["cathie_wood", "growth_analyst", "technical_analyst",
                          "stanley_druckenmiller", "warren_buffett"],
    },
    # ── ETF Benchmarks ────────────────────────────────────────────────────────
    "voo": {
        "ticker": "VOO",
        "name": "Vanguard S&P 500 ETF",
        "sector": "ETF",
        "notes": "Use as benchmark, not primary stock pick. Fundamental analysts "
                 "will have limited signals. Macro/technical/sentiment work well.",
        "best_analysts": ["technical_analyst", "sentiment_analyst",
                          "stanley_druckenmiller", "nassim_taleb"],
    },
    "qqq": {
        "ticker": "QQQ",
        "name": "Invesco QQQ (Nasdaq-100 ETF)",
        "sector": "ETF",
        "notes": "Heavy tech weighting; acts as a Cathie Wood-style growth proxy.",
        "best_analysts": ["cathie_wood", "technical_analyst", "growth_analyst",
                          "sentiment_analyst", "stanley_druckenmiller"],
    },
    # ── Value / Quality stocks ────────────────────────────────────────────────
    "brk_b": {
        "ticker": "BRK-B",
        "name": "Berkshire Hathaway B",
        "sector": "Diversified Financials",
        "notes": "Buffett's own company — great for illustrating value analyst signals.",
        "best_analysts": ["warren_buffett", "charlie_munger", "ben_graham",
                          "mohnish_pabrai", "aswath_damodaran"],
    },
    "msft": {
        "ticker": "MSFT",
        "name": "Microsoft Corporation",
        "sector": "Software / Cloud",
        "notes": "Wide moat, steady cash flow; both value and growth camps find it attractive.",
        "best_analysts": ["warren_buffett", "cathie_wood", "phil_fisher",
                          "charlie_munger", "peter_lynch"],
    },
    "aapl": {
        "ticker": "AAPL",
        "name": "Apple Inc.",
        "sector": "Consumer Electronics / Services",
        "notes": "Buffett's largest holding; heavy buybacks, ecosystem moat.",
        "best_analysts": ["warren_buffett", "charlie_munger", "peter_lynch",
                          "ben_graham", "fundamentals_analyst"],
    },
    # ── High-conviction head-to-heads ─────────────────────────────────────────
    "tsla": {
        "ticker": "TSLA",
        "name": "Tesla Inc.",
        "sector": "EV / Energy",
        "notes": "Cathie Wood's poster child; Buffett/Graham would likely rate sell.",
        "best_analysts": ["cathie_wood", "warren_buffett", "nassim_taleb",
                          "michael_burry", "technical_analyst"],
    },
    "amzn": {
        "ticker": "AMZN",
        "name": "Amazon.com Inc.",
        "sector": "E-commerce / Cloud",
        "notes": "Deep moat across logistics and cloud; interesting for both camps.",
        "best_analysts": ["cathie_wood", "warren_buffett", "peter_lynch",
                          "stanley_druckenmiller", "valuation_analyst"],
    },
}

# ── Curated run presets ───────────────────────────────────────────────────────
RUN_PRESETS: dict[str, dict] = {
    "nvda_debate": {
        "tickers": "NVDA",
        "analysts": "warren_buffett,cathie_wood",
        "description": "Classic value vs growth debate on NVIDIA",
    },
    "nvda_backtest_2024": {
        "tickers": "NVDA",
        "analysts": None,  # all analysts
        "start": "2024-01-01",
        "end": "2024-12-31",
        "description": "Full-year 2024 backtest on NVDA with all analysts",
    },
    "nvda_vs_voo": {
        "tickers": "NVDA,VOO",
        "analysts": "technical_analyst,sentiment_analyst,stanley_druckenmiller,"
                    "cathie_wood,nassim_taleb",
        "start": "2024-01-01",
        "end": "2024-12-31",
        "description": "NVDA vs VOO with ETF-compatible analysts",
    },
    "mag7_backtest": {
        "tickers": "NVDA,MSFT,AAPL,AMZN,TSLA",
        "analysts": None,
        "start": "2024-01-01",
        "end": "2024-06-30",
        "description": "Mag-7 subset, H1 2024 backtest",
    },
}


if __name__ == "__main__":
    print("── Ticker metadata ──────────────────────────────────────────")
    for key, info in PRESETS.items():
        print(f"\n{info['ticker']:6s}  {info['name']}")
        print(f"       {info['notes']}")
        print(f"       Best analysts: {', '.join(info['best_analysts'][:3])}...")

    print("\n── Run presets ──────────────────────────────────────────────")
    for key, info in RUN_PRESETS.items():
        print(f"\n{key}")
        print(f"  {info['description']}")
        print(f"  Tickers  : {info['tickers']}")
        if info.get("start"):
            print(f"  Window   : {info['start']} → {info['end']}")
