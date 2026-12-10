import 'package:flutter/material.dart';

@immutable
class EquinomixColors {
  // Cosmic dark canvas
  static const bgVoid = Color(0xFF080C14);
  static const bgDark = Color(0xFF0D131F);
  static const bgSurfaceGlass = Color(0xB80E1726); // rgba(14, 23, 38, 0.72)
  static const bgSurfaceElevated = Color(0xD9162238); // rgba(22, 34, 56, 0.85)
  static const bgCard = Color(0xFF111927);

  // Frosted borders
  static const borderGlass = Color(0x1AFFFFFF); // rgba(255, 255, 255, 0.10)
  static const borderGlassHover = Color(0x33FFFFFF);
  static const borderNeonCyan = Color(0x6600E5FF);
  static const borderNeonEmerald = Color(0x6600F59B);

  // UNESCO Brand and UN SDG Accents
  static const cyan = Color(0xFF00E5FF); // UNESCO Cyber-Cyan
  static const emerald = Color(0xFF00F59B); // SDG 8 & Yield (Quantum Emerald)
  static const gold = Color(0xFFFFD043); // Solar Gold (Surplus & Liquidity)
  static const coral = Color(0xFFFF4B72); // Plasma Coral (Debt, Risk, Expense)
  static const violet = Color(0xFF8C52FF); // Deep Violet (SDG 4 Education & Tech R&D)
  static const blue = Color(0xFF38BDF8); // Electric Sky

  // High-Contrast Typography
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF94A3B8);
  static const textMuted = Color(0xFF64748B);
}

@immutable
class TextStyles {
  // Common text colors
  static const Color defaultColor = EquinomixColors.textPrimary;

  static const medium10 = TextStyle(fontWeight: FontWeight.w500, fontSize: 10.0, color: defaultColor);
  static const medium11 = TextStyle(fontWeight: FontWeight.w500, fontSize: 11.0, color: defaultColor);
  static const medium12 = TextStyle(fontWeight: FontWeight.w500, fontSize: 12.0, color: defaultColor);
  static const medium13 = TextStyle(fontWeight: FontWeight.w500, fontSize: 13.0, color: defaultColor);
  static const medium14 = TextStyle(fontWeight: FontWeight.w500, fontSize: 14.0, color: defaultColor);
  static const medium15 = TextStyle(fontWeight: FontWeight.w500, fontSize: 15.0, color: defaultColor);
  static const medium16 = TextStyle(fontWeight: FontWeight.w500, fontSize: 16.0, color: defaultColor);
  static const medium17 = TextStyle(fontWeight: FontWeight.w500, fontSize: 17.0, color: defaultColor);
  static const medium18 = TextStyle(fontWeight: FontWeight.w500, fontSize: 18.0, color: defaultColor);
  static const medium19 = TextStyle(fontWeight: FontWeight.w500, fontSize: 19.0, color: defaultColor);
  static const medium20 = TextStyle(fontWeight: FontWeight.w500, fontSize: 20.0, color: defaultColor);
  static const medium21 = TextStyle(fontWeight: FontWeight.w500, fontSize: 21.0, color: defaultColor);
  static const medium22 = TextStyle(fontWeight: FontWeight.w500, fontSize: 22.0, color: defaultColor);
  static const medium23 = TextStyle(fontWeight: FontWeight.w500, fontSize: 23.0, color: defaultColor);
  static const medium24 = TextStyle(fontWeight: FontWeight.w500, fontSize: 24.0, color: defaultColor);
  static const medium25 = TextStyle(fontWeight: FontWeight.w500, fontSize: 25.0, color: defaultColor);
  static const medium26 = TextStyle(fontWeight: FontWeight.w500, fontSize: 26.0, color: defaultColor);
  static const medium27 = TextStyle(fontWeight: FontWeight.w500, fontSize: 27.0, color: defaultColor);
  static const medium28 = TextStyle(fontWeight: FontWeight.w500, fontSize: 28.0, color: defaultColor);
  static const medium29 = TextStyle(fontWeight: FontWeight.w500, fontSize: 29.0, color: defaultColor);
  static const medium30 = TextStyle(fontWeight: FontWeight.w500, fontSize: 30.0, color: defaultColor);
  static const medium31 = TextStyle(fontWeight: FontWeight.w500, fontSize: 31.0, color: defaultColor);
  static const medium32 = TextStyle(fontWeight: FontWeight.w500, fontSize: 32.0, color: defaultColor);
  static const medium33 = TextStyle(fontWeight: FontWeight.w500, fontSize: 33.0, color: defaultColor);
  static const medium34 = TextStyle(fontWeight: FontWeight.w500, fontSize: 34.0, color: defaultColor);
  static const medium35 = TextStyle(fontWeight: FontWeight.w500, fontSize: 35.0, color: defaultColor);
  static const medium36 = TextStyle(fontWeight: FontWeight.w500, fontSize: 36.0, color: defaultColor);
  static const medium37 = TextStyle(fontWeight: FontWeight.w500, fontSize: 37.0, color: defaultColor);
  static const medium38 = TextStyle(fontWeight: FontWeight.w500, fontSize: 38.0, color: defaultColor);
  static const medium39 = TextStyle(fontWeight: FontWeight.w500, fontSize: 39.0, color: defaultColor);
  static const medium40 = TextStyle(fontWeight: FontWeight.w500, fontSize: 40.0, color: defaultColor);

  static const bold10 = TextStyle(fontWeight: FontWeight.w700, fontSize: 10.0, color: defaultColor);
  static const bold11 = TextStyle(fontWeight: FontWeight.w700, fontSize: 11.0, color: defaultColor);
  static const bold12 = TextStyle(fontWeight: FontWeight.w700, fontSize: 12.0, color: defaultColor);
  static const bold13 = TextStyle(fontWeight: FontWeight.w700, fontSize: 13.0, color: defaultColor);
  static const bold14 = TextStyle(fontWeight: FontWeight.w700, fontSize: 14.0, color: defaultColor);
  static const bold15 = TextStyle(fontWeight: FontWeight.w700, fontSize: 15.0, color: defaultColor);
  static const bold16 = TextStyle(fontWeight: FontWeight.w700, fontSize: 16.0, color: defaultColor);
  static const bold17 = TextStyle(fontWeight: FontWeight.w700, fontSize: 17.0, color: defaultColor);
  static const bold18 = TextStyle(fontWeight: FontWeight.w700, fontSize: 18.0, color: defaultColor);
  static const bold19 = TextStyle(fontWeight: FontWeight.w700, fontSize: 19.0, color: defaultColor);
  static const bold20 = TextStyle(fontWeight: FontWeight.w700, fontSize: 20.0, color: defaultColor);
  static const bold21 = TextStyle(fontWeight: FontWeight.w700, fontSize: 21.0, color: defaultColor);
  static const bold22 = TextStyle(fontWeight: FontWeight.w700, fontSize: 22.0, color: defaultColor);
  static const bold23 = TextStyle(fontWeight: FontWeight.w700, fontSize: 23.0, color: defaultColor);
  static const bold24 = TextStyle(fontWeight: FontWeight.w700, fontSize: 24.0, color: defaultColor);
  static const bold25 = TextStyle(fontWeight: FontWeight.w700, fontSize: 25.0, color: defaultColor);
  static const bold26 = TextStyle(fontWeight: FontWeight.w700, fontSize: 26.0, color: defaultColor);
  static const bold27 = TextStyle(fontWeight: FontWeight.w700, fontSize: 27.0, color: defaultColor);
  static const bold28 = TextStyle(fontWeight: FontWeight.w700, fontSize: 28.0, color: defaultColor);
  static const bold29 = TextStyle(fontWeight: FontWeight.w700, fontSize: 29.0, color: defaultColor);
  static const bold30 = TextStyle(fontWeight: FontWeight.w700, fontSize: 30.0, color: defaultColor);
  static const bold31 = TextStyle(fontWeight: FontWeight.w700, fontSize: 31.0, color: defaultColor);
  static const bold32 = TextStyle(fontWeight: FontWeight.w700, fontSize: 32.0, color: defaultColor);
  static const bold33 = TextStyle(fontWeight: FontWeight.w700, fontSize: 33.0, color: defaultColor);
  static const bold34 = TextStyle(fontWeight: FontWeight.w700, fontSize: 34.0, color: defaultColor);
  static const bold35 = TextStyle(fontWeight: FontWeight.w700, fontSize: 35.0, color: defaultColor);
  static const bold36 = TextStyle(fontWeight: FontWeight.w700, fontSize: 36.0, color: defaultColor);
  static const bold37 = TextStyle(fontWeight: FontWeight.w700, fontSize: 37.0, color: defaultColor);
  static const bold38 = TextStyle(fontWeight: FontWeight.w700, fontSize: 38.0, color: defaultColor);
  static const bold39 = TextStyle(fontWeight: FontWeight.w700, fontSize: 39.0, color: defaultColor);
  static const bold40 = TextStyle(fontWeight: FontWeight.w700, fontSize: 40.0, color: defaultColor);
  static const bold45 = TextStyle(fontWeight: FontWeight.w700, fontSize: 45.0, color: defaultColor);

  static const black10 = TextStyle(fontWeight: FontWeight.w900, fontSize: 10.0, color: defaultColor);
  static const black11 = TextStyle(fontWeight: FontWeight.w900, fontSize: 11.0, color: defaultColor);
  static const black12 = TextStyle(fontWeight: FontWeight.w900, fontSize: 12.0, color: defaultColor);
  static const black13 = TextStyle(fontWeight: FontWeight.w900, fontSize: 13.0, color: defaultColor);
  static const black14 = TextStyle(fontWeight: FontWeight.w900, fontSize: 14.0, color: defaultColor);
  static const black15 = TextStyle(fontWeight: FontWeight.w900, fontSize: 15.0, color: defaultColor);
  static const black16 = TextStyle(fontWeight: FontWeight.w900, fontSize: 16.0, color: defaultColor);
  static const black17 = TextStyle(fontWeight: FontWeight.w900, fontSize: 17.0, color: defaultColor);
  static const black18 = TextStyle(fontWeight: FontWeight.w900, fontSize: 18.0, color: defaultColor);
  static const black19 = TextStyle(fontWeight: FontWeight.w900, fontSize: 19.0, color: defaultColor);
  static const black20 = TextStyle(fontWeight: FontWeight.w900, fontSize: 20.0, color: defaultColor);
  static const black21 = TextStyle(fontWeight: FontWeight.w900, fontSize: 21.0, color: defaultColor);
  static const black22 = TextStyle(fontWeight: FontWeight.w900, fontSize: 22.0, color: defaultColor);
  static const black23 = TextStyle(fontWeight: FontWeight.w900, fontSize: 23.0, color: defaultColor);
  static const black24 = TextStyle(fontWeight: FontWeight.w900, fontSize: 24.0, color: defaultColor);
  static const black25 = TextStyle(fontWeight: FontWeight.w900, fontSize: 25.0, color: defaultColor);
  static const black26 = TextStyle(fontWeight: FontWeight.w900, fontSize: 26.0, color: defaultColor);
  static const black27 = TextStyle(fontWeight: FontWeight.w900, fontSize: 27.0, color: defaultColor);
  static const black28 = TextStyle(fontWeight: FontWeight.w900, fontSize: 28.0, color: defaultColor);
  static const black29 = TextStyle(fontWeight: FontWeight.w900, fontSize: 29.0, color: defaultColor);
  static const black30 = TextStyle(fontWeight: FontWeight.w900, fontSize: 30.0, color: defaultColor);
  static const black31 = TextStyle(fontWeight: FontWeight.w900, fontSize: 31.0, color: defaultColor);
  static const black32 = TextStyle(fontWeight: FontWeight.w900, fontSize: 32.0, color: defaultColor);
  static const black33 = TextStyle(fontWeight: FontWeight.w900, fontSize: 33.0, color: defaultColor);
  static const black34 = TextStyle(fontWeight: FontWeight.w900, fontSize: 34.0, color: defaultColor);
  static const black35 = TextStyle(fontWeight: FontWeight.w900, fontSize: 35.0, color: defaultColor);
  static const black36 = TextStyle(fontWeight: FontWeight.w900, fontSize: 36.0, color: defaultColor);
  static const black37 = TextStyle(fontWeight: FontWeight.w900, fontSize: 37.0, color: defaultColor);
  static const black38 = TextStyle(fontWeight: FontWeight.w900, fontSize: 38.0, color: defaultColor);
  static const black39 = TextStyle(fontWeight: FontWeight.w900, fontSize: 39.0, color: defaultColor);
  static const black40 = TextStyle(fontWeight: FontWeight.w900, fontSize: 40.0, color: defaultColor);
}

@immutable
class AlphaColors {
  static const red = EquinomixColors.coral;
  static const green = EquinomixColors.emerald;
  static const grey = EquinomixColors.textMuted;
  static const cyan = EquinomixColors.cyan;
  static const gold = EquinomixColors.gold;
  static const violet = EquinomixColors.violet;
}
