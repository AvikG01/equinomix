import 'package:alpha/main.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_alert_dialog.dart';
import 'package:alpha/ui/common/alpha_scaffold.dart';
import 'package:flutter/material.dart';

AlphaDialogBuilder buildAboutGameDialog(
    BuildContext context, void Function() onTapConfirm) {
  return AlphaDialogBuilder(
    title: "About EQUINOMIX 2030",
    child: const AboutGameDialog(),
    next: DialogButtonData.confirm(onTap: onTapConfirm),
  );
}

class AboutGameDialog extends StatelessWidget {
  const AboutGameDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 72.0,
          height: 72.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [EquinomixColors.cyan, EquinomixColors.emerald],
            ),
            boxShadow: [
              BoxShadow(
                color: EquinomixColors.cyan.withValues(alpha: 0.4),
                blurRadius: 20.0,
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.public_rounded,
              size: 40.0,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 16.0),
        const Text(
          "EQUINOMIX 2030",
          style: TextStyle(
            fontFamily: "LexendMega",
            fontWeight: FontWeight.w900,
            fontSize: 22.0,
            letterSpacing: 2.0,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6.0),
        const Text(
          version,
          style: TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontWeight: FontWeight.w600,
            fontSize: 13.0,
            color: EquinomixColors.cyan,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16.0),
        Container(
          padding: const EdgeInsets.all(14.0),
          decoration: BoxDecoration(
            color: EquinomixColors.bgVoid,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: EquinomixColors.borderGlass),
          ),
          child: const Text(
            "UNESCO Global Digital Financial Literacy & Sustainable Economic Sandbox.\n"
            "Engineered to advance UN Sustainable Development Goals: SDG 4 (Quality Education), "
            "SDG 8 (Decent Work & Economic Growth), and SDG 12 (Responsible Consumption).",
            style: TextStyle(
              fontFamily: "Plus Jakarta Sans",
              fontWeight: FontWeight.w500,
              fontSize: 13.0,
              color: EquinomixColors.textSecondary,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16.0),
        const Text(
          "UNESCO Social Service Project Solution — Global Dev Team",
          style: TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontWeight: FontWeight.w600,
            fontSize: 12.0,
            color: EquinomixColors.textMuted,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
