import 'package:alpha/assets.dart';
import 'package:alpha/styles.dart';
import 'package:flutter/material.dart';

class BudgetingTile extends StatelessWidget {
  final String title;
  final int proportion;
  final double amount;
  final void Function()? onIncrement;
  final void Function()? onDecrement;
  final void Function()? showInfo;

  const BudgetingTile({
    super.key,
    required this.title,
    required this.proportion,
    required this.amount,
    this.onIncrement,
    this.onDecrement,
    this.showInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        // Increment Button
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onIncrement,
            child: Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: EquinomixColors.bgSurfaceElevated,
                border: Border.all(
                  color: EquinomixColors.cyan.withOpacity(0.5),
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x3300E5FF), blurRadius: 8.0)
                ],
              ),
              child: const Icon(
                Icons.keyboard_arrow_up_rounded,
                size: 28.0,
                color: EquinomixColors.cyan,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8.0),

        // Main Glass Tile
        Container(
          width: 210.0,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: EquinomixColors.bgSurfaceGlass,
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(
              color: proportion > 0
                  ? EquinomixColors.cyan.withOpacity(0.4)
                  : EquinomixColors.borderGlassHover,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 16.0,
                offset: Offset(0, 4.0),
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: "Plus Jakarta Sans",
                      fontWeight: FontWeight.w700,
                      fontSize: 12.0,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  GestureDetector(
                    onTap: showInfo,
                    child: const Icon(
                      Icons.info_outline_rounded,
                      size: 18.0,
                      color: EquinomixColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              Text(
                "${proportion * 10}%",
                style: const TextStyle(
                  fontFamily: "LexendMega",
                  fontWeight: FontWeight.w900,
                  fontSize: 28.0,
                  color: EquinomixColors.cyan,
                ),
              ),
              const SizedBox(height: 2.0),
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0.0, end: amount),
                duration: Durations.medium3,
                builder: (BuildContext context, double value, Widget? child) =>
                    Text(
                  "\$${value.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontFamily: "JetBrains Mono",
                    fontWeight: FontWeight.w800,
                    fontSize: 20.0,
                    color: EquinomixColors.gold,
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              SizedBox(
                width: 90.0,
                height: 90.0,
                child: () {
                  double proportion = this.proportion * 10.0;
                  if (proportion >= 80) {
                    return Image.asset(AlphaAsset.budgetingJar100.path);
                  }
                  if (proportion >= 50) {
                    return Image.asset(AlphaAsset.budgetingJar75.path);
                  }
                  if (proportion >= 30) {
                    return Image.asset(AlphaAsset.budgetingJar50.path);
                  }
                  if (proportion >= 10) {
                    return Image.asset(AlphaAsset.budgetingJar25.path);
                  }
                  return Image.asset(AlphaAsset.budgetingJar0.path);
                }(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8.0),
        // Decrement Button
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onDecrement,
            child: Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: EquinomixColors.bgSurfaceElevated,
                border: Border.all(
                  color: EquinomixColors.coral.withOpacity(0.5),
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x33FF4B72), blurRadius: 8.0)
                ],
              ),
              child: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 28.0,
                color: EquinomixColors.coral,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
