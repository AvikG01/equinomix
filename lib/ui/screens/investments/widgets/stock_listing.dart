import 'package:alpha/extensions.dart';
import 'package:alpha/logic/financial_market_logic.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/screens/investments/widgets/stock_graph.dart';
import 'package:alpha/ui/screens/investments/widgets/stock_risk_label.dart';
import 'package:alpha/ui/screens/investments/widgets/stock_sector_card.dart';
import 'package:flutter/material.dart';

class StockListing extends StatelessWidget {
  final Stock stock;
  final bool selected;

  const StockListing({super.key, required this.stock, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final double percentPriceChange =
        stock.percentPriceChange(lastNth: StockGraph.kPriceHistoryDuration);

    final Color deltaColor = percentPriceChange == 0
        ? EquinomixColors.textSecondary
        : (percentPriceChange < 0
            ? EquinomixColors.coral
            : EquinomixColors.emerald);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: 350.0,
      height: 155.0,
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: selected
            ? EquinomixColors.bgSurfaceElevated
            : EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: selected
              ? EquinomixColors.cyan
              : EquinomixColors.borderGlassHover,
          width: selected ? 2.0 : 1.0,
        ),
        boxShadow: [
          const BoxShadow(
            color: Color(0x66000000),
            blurRadius: 12.0,
            offset: Offset(0, 4.0),
          ),
          if (selected)
            BoxShadow(
              color: EquinomixColors.cyan.withOpacity(0.3),
              blurRadius: 14.0,
            ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text(
                stock.code,
                style: const TextStyle(
                  fontFamily: "LexendMega",
                  fontWeight: FontWeight.w800,
                  fontSize: 18.0,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10.0),
              Text(
                "${percentPriceChange > 0 ? "+" : ""}$percentPriceChange%",
                style: TextStyle(
                  fontFamily: "JetBrains Mono",
                  fontWeight: FontWeight.w800,
                  fontSize: 16.0,
                  color: deltaColor,
                ),
              ),
              const SizedBox(width: 4.0),
              if (percentPriceChange != 0)
                Icon(
                  percentPriceChange < 0
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  color: deltaColor,
                  size: 16.0,
                ),
              const Spacer(),
              StockGraph(width: 90.0, height: 26.0, stock: stock),
            ],
          ),
          const SizedBox(height: 6.0),
          StockSectorCard(stock.item.sector),
          const SizedBox(height: 10.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _GenericTitleValue(
                title: "Risk Level",
                child: StockRiskLabel(risk: stock.risk),
              ),
              _GenericTitleValue(
                title: "ESG Rating",
                child: Text(
                  stock.esgRating == 0 ? "N/A" : "${stock.esgRating} ♻️",
                  style: TextStyle(
                    fontFamily: "JetBrains Mono",
                    fontSize: 15.0,
                    fontWeight: FontWeight.w800,
                    color: stock.esgRating > 0
                        ? EquinomixColors.emerald
                        : EquinomixColors.textMuted,
                  ),
                ),
              ),
              _GenericTitleValue(
                title: "Share Price",
                child: Text(
                  stock.price.prettyCurrency,
                  style: const TextStyle(
                    fontFamily: "JetBrains Mono",
                    fontWeight: FontWeight.w800,
                    fontSize: 18.0,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GenericTitleValue extends StatelessWidget {
  final String title;
  final Widget child;

  const _GenericTitleValue({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontWeight: FontWeight.w700,
            fontSize: 10.0,
            color: EquinomixColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 3.0),
        child,
      ],
    );
  }
}
