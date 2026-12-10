import 'package:alpha/logic/data/business.dart';
import 'package:alpha/ui/screens/business/widgets/business_selection_card.dart';
import 'package:flutter/material.dart';

class StockSectorCard extends StatelessWidget {
  final BusinessSector sector;

  const StockSectorCard(this.sector, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28.0,
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      decoration: BoxDecoration(
        color: sector.sectorColor.withOpacity(0.2),
        borderRadius: const BorderRadius.all(Radius.circular(14.0)),
        border: Border.all(
          color: sector.sectorColor.withOpacity(0.6),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            getSectorEmoji(sector),
            style: const TextStyle(fontSize: 12.0),
          ),
          const SizedBox(width: 6.0),
          Text(
            sector.shortName.toUpperCase(),
            style: TextStyle(
              fontFamily: "Plus Jakarta Sans",
              fontWeight: FontWeight.w700,
              fontSize: 11.0,
              color: sector.sectorColor,
              letterSpacing: 0.5,
            ),
          )
        ],
      ),
    );
  }
}
