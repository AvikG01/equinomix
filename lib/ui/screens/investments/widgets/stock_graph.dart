import 'dart:math';

import 'package:alpha/logic/financial_market_logic.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/screens/investments/widgets/line_graph_painter.dart';
import 'package:flutter/material.dart';

class StockGraph extends StatelessWidget {
  final double width;
  final double height;
  final Stock stock;

  late final double yMax;
  late final double yMin;

  static const kPriceHistoryDuration = 10;

  final List<Point<double>> points =
      List.filled(StockGraph.kPriceHistoryDuration, const Point(0.0, 0.0));

  StockGraph({
    super.key,
    required this.width,
    required this.height,
    required this.stock,
  }) {
    final List<double> prices = stock.market.historicPrices.sublist(
        stock.market.historicPrices.length - StockGraph.kPriceHistoryDuration);

    final double dx = width / StockGraph.kPriceHistoryDuration;
    yMax = prices.reduce(max);
    yMin = prices.reduce(min);
    final double dy = height / max(0.001, (yMax - yMin));

    for (int i = 0; i < prices.length; i++) {
      final Point<double> point =
          Point(i * dx, height - (prices[i] - yMin) * dy - height * 0.1);
      points[i] = point;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double percent =
        stock.percentPriceChange(lastNth: kPriceHistoryDuration);

    final Color lineColor = percent == 0
        ? EquinomixColors.cyan
        : (percent < 0 ? EquinomixColors.coral : EquinomixColors.emerald);

    return CustomPaint(
      size: Size(width, height),
      painter: LineGraphPainter(points, color: lineColor),
    );
  }
}

class LargeStockGraph extends StockGraph {
  late final List<int> xLabel;
  late final List<int> yLabel;

  LargeStockGraph({
    super.key,
    required super.width,
    required super.height,
    required super.stock,
  });

  @override
  Widget build(BuildContext context) {
    final double percent = stock.percentPriceChange();
    final Color lineColor = percent == 0
        ? EquinomixColors.cyan
        : (percent < 0 ? EquinomixColors.coral : EquinomixColors.emerald);

    return CustomPaint(
      size: Size(width, height),
      painter: LineGraphPainter(
        points,
        hasGrid: true,
        yMax: yMax,
        yMin: yMin,
        xLabel: List.generate(20, (index) => index + 1),
        yLabel: List.generate(
          5,
          (index) => (yMin + index * (yMax - yMin) / 4),
        ),
        strokeWidth: 4.0,
        color: lineColor,
      ),
    );
  }
}
