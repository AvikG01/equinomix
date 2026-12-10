import 'package:alpha/logic/data/business.dart';
import 'package:alpha/logic/data/world_event.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_alert_dialog.dart';
import 'package:alpha/ui/common/alpha_scaffold.dart';
import 'package:flutter/material.dart';

AlphaDialogBuilder buildWorldEventDialog(
    BuildContext context, WorldEvent worldEvent, void Function() onTapConfirm) {
  return AlphaDialogBuilder(
    title: "Global Macro Briefing",
    child: WorldEventDialog(worldEvent),
    next: DialogButtonData(
      title: "Acknowledge Event",
      width: 320.0,
      onTap: onTapConfirm,
    ),
  );
}

class WorldEventDialog extends StatelessWidget {
  final WorldEvent worldEvent;

  const WorldEventDialog(this.worldEvent, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // Holographic indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: EquinomixColors.coral.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(
                color: EquinomixColors.coral.withOpacity(0.5),
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8.0,
                  height: 8.0,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: EquinomixColors.coral,
                  ),
                ),
                const SizedBox(width: 8.0),
                const Text(
                  "MACROECONOMIC DISRUPTION SIGNAL",
                  style: TextStyle(
                    fontFamily: "Plus Jakarta Sans",
                    fontWeight: FontWeight.w800,
                    fontSize: 11.0,
                    color: EquinomixColors.coral,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14.0),

          Text(
            worldEvent.title.toUpperCase(),
            style: const TextStyle(
              fontFamily: "LexendMega",
              fontWeight: FontWeight.w900,
              fontSize: 20.0,
              color: Colors.white,
              letterSpacing: 1.0,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10.0),

          Text(
            worldEvent.description,
            style: const TextStyle(
              fontFamily: "Plus Jakarta Sans",
              fontWeight: FontWeight.w500,
              fontSize: 15.0,
              color: EquinomixColors.textSecondary,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18.0),

          // Sectors affected cyber chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            decoration: BoxDecoration(
              color: EquinomixColors.bgDark,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: EquinomixColors.borderGlass, width: 1.0),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.business_center_outlined,
                  size: 16.0,
                  color: EquinomixColors.cyan,
                ),
                const SizedBox(width: 8.0),
                const Text(
                  "Sectors Impacted: ",
                  style: TextStyle(
                    fontFamily: "Plus Jakarta Sans",
                    fontWeight: FontWeight.w700,
                    fontSize: 13.0,
                    color: EquinomixColors.textSecondary,
                  ),
                ),
                Flexible(
                  child: Text(
                    worldEvent.sectorsAffected.length == BusinessSector.values.length
                        ? "Macro Economy (All Sectors)"
                        : worldEvent.sectorsAffected.map((s) => s.name).join(", "),
                    style: const TextStyle(
                      fontFamily: "Plus Jakarta Sans",
                      fontWeight: FontWeight.w800,
                      fontSize: 13.0,
                      color: EquinomixColors.cyan,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
