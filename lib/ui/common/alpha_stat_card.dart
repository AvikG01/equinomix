import 'package:alpha/logic/accounts_logic.dart';
import 'package:alpha/logic/data/careers.dart';
import 'package:alpha/logic/loan_logic.dart';
import 'package:alpha/logic/stats_logic.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_animations.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

class AlphaStatCard extends StatelessWidget {
  final String emoji;
  final String title;
  final num value;
  final Color? color;
  final double width;
  final bool isCurrency;

  const AlphaStatCard({
    super.key,
    required this.emoji,
    required this.title,
    this.color,
    required this.value,
    this.width = 145.0,
    this.isCurrency = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? EquinomixColors.emerald;

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: effectiveColor.withOpacity(0.35),
          width: 1.5,
        ),
        boxShadow: [
          const BoxShadow(
            color: Color(0x66000000),
            blurRadius: 12.0,
            offset: Offset(0, 4.0),
          ),
          BoxShadow(
            color: effectiveColor.withOpacity(0.12),
            blurRadius: 8.0,
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: effectiveColor.withOpacity(0.15),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 16.0)),
          ),
          const SizedBox(width: 8.0),
          Text(
            title,
            style: const TextStyle(
              fontFamily: "Plus Jakarta Sans",
              fontWeight: FontWeight.w700,
              fontSize: 14.0,
              color: EquinomixColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: value is double
                ? AnimatedNumber<double>(
                    value.toDouble(),
                    formatCurrency: isCurrency,
                    duration: Durations.long1,
                    delay: Durations.medium2,
                    style: TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontWeight: FontWeight.w800,
                      color: effectiveColor,
                      fontSize: 17.0,
                    ),
                    textAlign: TextAlign.right,
                  )
                : AnimatedNumber(
                    value.toInt(),
                    formatCurrency: isCurrency,
                    duration: Durations.long1,
                    delay: Durations.medium2,
                    style: TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontWeight: FontWeight.w800,
                      color: effectiveColor,
                      fontSize: 17.0,
                    ),
                    textAlign: TextAlign.right,
                  ),
          ),
          const SizedBox(width: 4.0),
        ],
      ),
    );
  }
}

class AlphaStatusCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String value;
  final Color? color;
  final double width;

  const AlphaStatusCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.value,
    this.color,
    this.width = 145.0,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? EquinomixColors.cyan;

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: effectiveColor.withOpacity(0.35),
          width: 1.5,
        ),
        boxShadow: [
          const BoxShadow(
            color: Color(0x66000000),
            blurRadius: 12.0,
            offset: Offset(0, 4.0),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Text(emoji, style: const TextStyle(fontSize: 16.0)),
          const SizedBox(width: 8.0),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14.0,
              color: EquinomixColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: AutoSizeText(
              value,
              maxLines: 1,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontFamily: "JetBrains Mono",
                fontWeight: FontWeight.w800,
                fontSize: 16.0,
                color: effectiveColor,
              ),
            ),
          ),
          const SizedBox(width: 4.0),
        ],
      ),
    );
  }
}

class PlayerAccountBalanceStatCard extends StatelessWidget {
  final PlayerAccount accounts;

  const PlayerAccountBalanceStatCard(this.accounts, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: accounts,
      builder: (context, _) => AlphaStatCard(
        width: 260.0,
        emoji: "⚡",
        title: "Liquid Balance",
        color: EquinomixColors.cyan,
        value: accounts.availableBalance,
        isCurrency: true,
      ),
    );
  }
}

class PlayerSavingsStatCard extends StatelessWidget {
  final PlayerAccount accounts;

  const PlayerSavingsStatCard(this.accounts, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: accounts,
      builder: (context, _) => AlphaStatCard(
        width: 260.0,
        emoji: "🏦",
        title: "Savings",
        color: EquinomixColors.emerald,
        value: accounts.savings.balance,
        isCurrency: true,
      ),
    );
  }
}

class PlayerInvestmentsStatCard extends StatelessWidget {
  final PlayerAccount accounts;

  const PlayerInvestmentsStatCard(this.accounts, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: accounts,
      builder: (context, _) => AlphaStatCard(
        width: 270.0,
        emoji: "📈",
        title: "Equities",
        color: EquinomixColors.gold,
        value: accounts.investments.balance,
        isCurrency: true,
      ),
    );
  }
}

class PlayerDebtStatCard extends StatelessWidget {
  final PlayerDebt debt;
  final bool businessDebtOnly;

  const PlayerDebtStatCard(
    this.debt, {
    super.key,
    this.businessDebtOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: debt,
      builder: (context, _) => AlphaStatCard(
        width: businessDebtOnly ? 290.0 : 250.0,
        emoji: "⚠️",
        title: businessDebtOnly ? "Venture Debt" : "Total Debt",
        color: EquinomixColors.coral,
        value: businessDebtOnly ? debt.businessDebt : debt.totalDebt,
        isCurrency: true,
      ),
    );
  }
}

class PlayerHappinessStatCard extends StatelessWidget {
  final PlayerStats stats;

  const PlayerHappinessStatCard(this.stats, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: stats,
      builder: (context, child) => AlphaStatCard(
        width: 195.0,
        emoji: "💖",
        title: "Happiness",
        color: const Color(0xFFFF6584),
        value: stats.happiness,
      ),
    );
  }
}

class PlayerESGStatCard extends StatelessWidget {
  final PlayerStats stats;

  const PlayerESGStatCard(this.stats, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: stats,
      builder: (context, child) => AlphaStatCard(
        width: 180.0,
        emoji: "🌱",
        title: "SDG 12 ESG",
        color: EquinomixColors.emerald,
        value: stats.esg,
      ),
    );
  }
}

class PlayerCareerStatCard extends StatelessWidget {
  final Job job;

  const PlayerCareerStatCard(this.job, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 440.0,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: EquinomixColors.violet.withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 12.0,
            offset: Offset(0, 4.0),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: EquinomixColors.violet.withOpacity(0.2),
            ),
            child: const Text("💼", style: TextStyle(fontSize: 16.0)),
          ),
          const SizedBox(width: 8.0),
          const Text(
            "Role",
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14.0,
              color: EquinomixColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: AutoSizeText.rich(
              textAlign: TextAlign.end,
              TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: job.title,
                    style: const TextStyle(
                      fontFamily: "LexendMega",
                      fontWeight: FontWeight.w700,
                      fontSize: 14.0,
                      color: Colors.white,
                    ),
                  ),
                  TextSpan(
                    text: " (\$${job.salary.toInt()}/rnd)",
                    style: const TextStyle(
                      fontFamily: "JetBrains Mono",
                      fontWeight: FontWeight.w700,
                      fontSize: 13.0,
                      color: EquinomixColors.emerald,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4.0),
        ],
      ),
    );
  }
}
