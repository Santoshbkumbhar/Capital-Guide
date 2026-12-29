class ChatbotAIService {
  final List<Map<String, String>> _conversationHistory = [];

  Future<String> sendMessage({
    required String userMessage,
    String? userId,
    String? userRiskProfile,
  }) async {
    if (userMessage.trim().isEmpty) {
      throw Exception("Message cannot be empty");
    }

    _conversationHistory.add({
      "role": "user",
      "content": userMessage,
    });

    final botReply = _buildLocalAdvice(
      query: userMessage,
      userRiskProfile: userRiskProfile,
    );

    _conversationHistory.add({
      "role": "assistant",
      "content": botReply,
    });

    _trimHistory();

    return botReply;
  }

  void clearConversation() => _conversationHistory.clear();

  void _trimHistory() {
    if (_conversationHistory.length > 20) {
      _conversationHistory.removeRange(1, 10);
    }
  }

  String? _findFaqAnswer(String query) {
    final q = query.toLowerCase();
    for (final item in _faqs) {
      final qq = item['q']!.toLowerCase();
      if (q.contains(qq) || qq.contains(q)) {
        return item['a'];
      }
      final qWords =
          q.split(RegExp(r"[^a-z0-9]+")).where((w) => w.isNotEmpty).toList();
      final qqWords =
          qq.split(RegExp(r"[^a-z0-9]+")).where((w) => w.isNotEmpty).toList();
      int common = 0;
      for (final w in qWords) {
        if (qqWords.contains(w)) common++;
      }
      if (common >= 3) {
        return item['a'];
      }
    }
    return null;
  }

  String _buildLocalAdvice({
    required String query,
    String? userRiskProfile,
  }) {
    final faqAns = _findFaqAnswer(query);
    if (faqAns != null) return faqAns;
    final q = query.toLowerCase();
    final risk = (userRiskProfile ?? 'moderate').toLowerCase();
    Map<String, int> alloc;
    if (risk.startsWith('agg')) {
      alloc = {"equity": 75, "debt": 15, "gold": 5, "liquid": 5};
    } else if (risk.startsWith('con')) {
      alloc = {"equity": 30, "debt": 50, "gold": 10, "liquid": 10};
    } else {
      alloc = {"equity": 55, "debt": 30, "gold": 10, "liquid": 5};
    }

    if (q.contains('sip')) {
      return 'Based on a ' +
          risk +
          ' profile, a SIP can follow an allocation of ' +
          alloc['equity'].toString() +
          '% equity, ' +
          alloc['debt'].toString() +
          '% debt, ' +
          alloc['gold'].toString() +
          '% gold, ' +
          alloc['liquid'].toString() +
          '% liquid. '
              'Consider low-cost index funds (NIFTY 50, NIFTY Next 50), short-duration debt funds, and gold ETFs. '
              'Choose a sustainable monthly amount and increase 10% yearly. Review quarterly and rebalance when drift >5%.';
    }
    if (q.contains('tax') ||
        q.contains('80c') ||
        q.contains('ppf') ||
        q.contains('nps')) {
      return 'For tax planning, use Section 80C (PPF, ELSS, life insurance) up to ₹1.5L and NPS under 80CCD(1B). '
          'ELSS suits growth with 3-year lock-in, PPF offers guaranteed returns, NPS builds retirement corpus with tax efficiency.';
    }
    if (q.contains('mutual') || q.contains('fund')) {
      return 'For ' +
          risk +
          ' investors, prefer diversified mutual funds: index funds for core, flexi-cap or large/mid-cap for satellite. '
              'Keep expenses low, avoid overlapping holdings, and use SIPs. Evaluate funds on consistency and process, not short-term returns.';
    }
    if (q.contains('stock')) {
      return 'For stock investing, focus on fundamentals: growth, margins, cash flows, manageable debt, and advantage. '
              'Diversify across sectors, cap positions, and align with your ' +
          risk +
          ' allocation. Use staggered entries and defined exits.';
    }
    if (q.contains('portfolio')) {
      return 'A portfolio review for ' +
          risk +
          ' profile suggests ' +
          alloc['equity'].toString() +
          '% equity, ' +
          alloc['debt'].toString() +
          '% debt, ' +
          alloc['gold'].toString() +
          '% gold, ' +
          alloc['liquid'].toString() +
          '% liquid. '
              'Rebalance annually or when drift exceeds 5%. Link allocations to goals and timelines.';
    }
    return 'I can help with SIPs, mutual funds, tax planning, stocks, and portfolio review. '
        'Share goal, timeline, monthly budget, and risk preference for tailored guidance.';
  }

  List<Map<String, String>> get _faqs => [
        {
          "q": "what is sip",
          "a":
              "A SIP is a fixed monthly investment into a mutual fund, helping build wealth through cost averaging and compounding."
        },
        {
          "q": "how to choose sip amount",
          "a":
              "Decide based on income, goals, and risk. Start with 10–20% of income and step-up yearly."
        },
        {
          "q": "best index fund india",
          "a":
              "NIFTY 50, NIFTY Next 50, and Sensex index funds are top low-cost options."
        },
        {
          "q": "large cap vs mid cap",
          "a":
              "Large caps are stable; mid caps offer higher growth with higher risk."
        },
        {
          "q": "ppf benefits",
          "a":
              "PPF offers tax-free returns, 80C benefits, and government-backed safety."
        },
        {
          "q": "nps tax benefits",
          "a":
              "NPS provides an extra ₹50,000 tax deduction under section 80CCD(1B)."
        },
        {
          "q": "elss vs ppf",
          "a":
              "ELSS has higher return potential with 3-year lock-in; PPF is safer with guaranteed returns."
        },
        {
          "q": "how to diversify investments",
          "a":
              "Use equity, debt, gold, and liquid funds to reduce risk and improve stability."
        },
        {
          "q": "what is emergency fund",
          "a":
              "A safety fund for 6–12 months of expenses kept in liquid or short-term debt funds."
        },
        {
          "q": "risk profile meaning",
          "a":
              "It measures your comfort with market risk: conservative, moderate, or aggressive."
        },
        {
          "q": "conservative allocation",
          "a": "Typical mix: 30% equity, 50% debt, 10% gold, 10% liquid."
        },
        {
          "q": "moderate allocation",
          "a": "Typical mix: 55% equity, 30% debt, 10% gold, 5% liquid."
        },
        {
          "q": "aggressive allocation",
          "a": "Typical mix: 75% equity, 15% debt, 5% gold, 5% liquid."
        },
        {
          "q": "sip vs lumpsum",
          "a":
              "SIPs average cost; lumpsum is good during market corrections for long-term goals."
        },
        {
          "q": "gold investment options",
          "a":
              "Gold ETFs, SGBs, and gold mutual funds are efficient; avoid physical gold for investing."
        },
        {
          "q": "debt fund types",
          "a":
              "Liquid, ultra-short, short duration, corporate bond, and gilt funds."
        },
        {
          "q": "what is rebalancing",
          "a":
              "Adjusting portfolio back to target allocation annually or at 5% drift."
        },
        {
          "q": "expense ratio importance",
          "a":
              "Lower expense ratios improve long-term returns, especially in index funds."
        },
        {
          "q": "mutual fund taxation",
          "a": "Equity LTCG taxed at 10% above ₹1 lakh; debt taxed as per slab."
        },
        {
          "q": "direct vs regular plan",
          "a":
              "Direct funds have lower fees and better returns than regular plans."
        },
        {
          "q": "how many mutual funds needed",
          "a": "Usually 3–5 funds are enough to avoid overlap."
        },
        {
          "q": "what is sip step up",
          "a": "Increase SIP amount by 10–15% yearly to beat inflation."
        },
        {
          "q": "goal planning meaning",
          "a":
              "Define target amount, timeline, and risk to choose ideal investments."
        },
        {
          "q": "child education investment",
          "a":
              "Use equity SIPs for 10+ year goals; shift to debt near maturity."
        },
        {
          "q": "buying a house investment",
          "a":
              "For 5–10 years horizon, use equity + debt mix; avoid risk near goal date."
        },
        {
          "q": "retirement planning basics",
          "a":
              "Use NPS, PPF, and equity index funds; reduce equity gradually as retirement nears."
        },
        {
          "q": "old vs new tax regime",
          "a":
              "Old regime suits those with deductions; new regime suits people with fewer deductions."
        },
        {
          "q": "section 80c options",
          "a":
              "PPF, ELSS, EPF, life insurance, home loan principal up to ₹1.5L."
        },
        {
          "q": "market risk disclaimer",
          "a":
              "Investments may rise or fall; choose based on risk and time horizon."
        },
        {
          "q": "what is nav",
          "a": "NAV is the per-unit price of a mutual fund's holdings."
        },
        {
          "q": "missed sip payment",
          "a": "One miss is fine; fund continues. Avoid repeated misses."
        },
        {
          "q": "index vs active funds",
          "a":
              "Index funds track markets cheaply; active funds aim to outperform at higher cost."
        },
        {
          "q": "small cap risk",
          "a":
              "High return potential but high volatility; suitable for aggressive investors."
        },
        {
          "q": "mid cap funds meaning",
          "a":
              "Funds investing in mid-sized companies with moderate risk and growth."
        },
        {
          "q": "liquid fund usage",
          "a": "Ideal for emergencies and short-term parking of money."
        },
        {
          "q": "ultra short fund meaning",
          "a": "Good for 3–6 months with limited volatility."
        },
        {"q": "short duration fund", "a": "Best for 1–3 year savings goals."},
        {
          "q": "corporate bond fund",
          "a": "Invests in high-rated corporate debt for stability."
        },
        {
          "q": "gilt fund meaning",
          "a":
              "Invests in government bonds; sensitive to interest rate changes."
        },
        {
          "q": "sovereign gold bond",
          "a":
              "Backed by government, pays 2.5% interest + gold price appreciation."
        },
        {
          "q": "what is drawdown",
          "a": "Fall from peak value; indicates downside risk."
        },
        {
          "q": "best sip date",
          "a": "Any date works; long-term performance unaffected."
        },
        {
          "q": "international diversification",
          "a": "Provides global exposure but check taxes and currency risk."
        },
        {
          "q": "investment overlap",
          "a":
              "Avoid multiple funds holding same stocks; keep portfolio simple."
        },
        {
          "q": "portfolio review frequency",
          "a": "Quarterly check, annual rebalance, avoid frequent changes."
        },
        {
          "q": "pms vs mutual fund difference",
          "a":
              "PMS is costly and for high-net individuals; mutual funds suit most investors."
        },
        {
          "q": "cancel sip",
          "a": "SIPs can be stopped anytime without penalty."
        },
        {
          "q": "expected sip returns",
          "a": "Long-term equity SIPs historically give 10–12% annually."
        },
        {
          "q": "fd vs debt fund",
          "a": "FDs guarantee returns; debt funds may be more tax-efficient."
        },
        {
          "q": "what is credit risk",
          "a": "Risk of bond issuer defaulting; choose high-rated funds."
        },
        {"q": "alpha meaning", "a": "Alpha is excess return over benchmark."},
        {
          "q": "beta meaning",
          "a": "Beta measures market sensitivity; >1 is more volatile."
        },
        {
          "q": "sectoral funds risk",
          "a": "High concentration risk; use only as satellite allocation."
        },
        {
          "q": "what are reits",
          "a": "REITs give real estate exposure with regular payouts."
        },
        {
          "q": "what are invits",
          "a": "INVITs offer infrastructure investment exposure with yields."
        },
        {
          "q": "sip for children",
          "a": "Start early in equity index funds for long compounding."
        },
        {
          "q": "tax on dividends",
          "a": "Dividends are taxed as per income tax slab."
        },
        {
          "q": "exit strategy investments",
          "a":
              "Sell when goal is achieved, fundamentals weaken, or allocation drifts."
        },

        // ---------- Advanced Finance (Added) ----------
        {
          "q": "what is pe ratio",
          "a":
              "PE ratio shows how expensive a stock is compared to its earnings."
        },
        {
          "q": "what is pb ratio",
          "a":
              "Price-to-book compares stock price to net asset value; useful for financials."
        },
        {
          "q": "what is roe",
          "a":
              "Return on equity shows profit generated per unit of shareholder capital."
        },
        {
          "q": "what is roe vs roa",
          "a": "ROE measures profitability vs equity; ROA vs total assets."
        },
        {
          "q": "what is cash flow",
          "a":
              "Cash flow shows real money movement; critical for company health."
        },
        {
          "q": "what is free cash flow",
          "a":
              "FCF = operating cash flow minus capital expenses; indicates true profitability."
        },
        {
          "q": "what is eps",
          "a": "Earnings per share = company profit divided by total shares."
        },
        {
          "q": "what is market cap",
          "a": "Total value of a company = share price × number of shares."
        },
        {
          "q": "what is volatility",
          "a": "Volatility indicates how much investment prices fluctuate."
        },
        {
          "q": "what is diversification",
          "a": "Spreading investments across assets reduces risk."
        },
        {
          "q": "what is inflation",
          "a": "Increase in prices over time, reducing money's buying power."
        },
        {
          "q": "what is bond yield",
          "a": "Bond yield is the return an investor earns from a bond."
        },
        {
          "q": "what is yield to maturity",
          "a": "YTM is total expected return if a bond is held till maturity."
        },
        {
          "q": "difference stock vs bond",
          "a": "Stocks give ownership; bonds provide fixed interest income."
        },
        {
          "q": "what is asset allocation",
          "a":
              "The mix of equity, debt, and other assets based on goals and risk."
        },
        {
          "q": "what is sip return calculator",
          "a":
              "A tool to estimate future value of SIP based on expected returns."
        },
        {
          "q": "what is hedging",
          "a":
              "Reducing risk using instruments like gold, derivatives, or asset mix."
        },
        {
          "q": "what is arbitrage fund",
          "a":
              "Uses price differences in markets; low risk similar to liquid funds."
        },
        {
          "q": "what is vix",
          "a": "India VIX measures market fear and volatility expectations."
        },
        {
          "q": "what is demat account",
          "a": "Electronic account to store shares and securities."
        },
        {
          "q": "what is trading account",
          "a": "Used to buy and sell stocks in the market."
        },
        {
          "q": "difference intraday vs delivery",
          "a": "Intraday buys/sells same day; delivery means long-term holding."
        },
        {
          "q": "what is ipo",
          "a":
              "Initial Public Offering where a company sells shares to public first time."
        },
        {
          "q": "what is listing gain",
          "a": "Profit made if IPO lists at price higher than issue price."
        },
        {
          "q": "what is etf",
          "a":
              "Exchange-traded fund that trades like a stock and tracks an index."
        },
        {
          "q": "what is rebalancing trigger",
          "a": "Rebalance when allocation drifts 5% from target."
        },
        {
          "q": "what is momentum investing",
          "a": "Strategy of buying stocks showing strong upward price trends."
        },
        {
          "q": "what is value investing",
          "a": "Buying undervalued companies with strong fundamentals."
        },
        {
          "q": "what is growth investing",
          "a": "Investing in fast-growing companies even at higher valuations."
        },
        {
          "q": "what is sebi",
          "a":
              "SEBI regulates India's securities markets and protects investors."
        },
        {
          "q": "what is inflation hedge",
          "a": "Investments like gold or equity that protect from inflation."
        },
        {
          "q": "what is compounding",
          "a":
              "Earnings generating more earnings over time—wealth snowball effect."
        },
        {
          "q": "what is brokerage charge",
          "a": "Fee charged by brokers for executing trades."
        },
        {
          "q": "what is stt",
          "a":
              "Securities Transaction Tax levied on stock and equity MF transactions."
        },
        {
          "q": "what is insider trading",
          "a": "Illegal trading based on unpublished sensitive information."
        },
        {
          "q": "what is risk adjusted return",
          "a": "Return generated per unit of risk taken."
        },
        {
          "q": "what is sharpe ratio",
          "a":
              "Measures excess return over risk-free rate per unit of volatility."
        },
        {
          "q": "what is standard deviation",
          "a": "Shows how much fund returns vary—higher means riskier."
        },
        {
          "q": "what is market correction",
          "a": "A fall of 10–20% in markets; normal healthy cycle."
        },
        {
          "q": "bear market meaning",
          "a": "Long market decline of 20% or more."
        },
        {
          "q": "bull market meaning",
          "a": "A strong rising market with investor optimism."
        },
        {
          "q": "what is dollar cost averaging",
          "a": "Investing fixed amounts periodically to reduce timing risk."
        }
      ];
}
