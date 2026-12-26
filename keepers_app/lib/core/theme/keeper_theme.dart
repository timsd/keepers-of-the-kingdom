import 'package:flutter/material.dart';
import 'keeper_colors.dart';

class KeeperFonts {
  const KeeperFonts._();

  static const String body = 'Nunito';
}

class KeeperTheme {
  const KeeperTheme._();

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: KeeperColors.lampGold,
      onPrimary: KeeperColors.ink,
      secondary: KeeperColors.ember,
      onSecondary: KeeperColors.ink,
      surface: KeeperColors.nightBlue,
      onSurface: KeeperColors.parchment,
      error: KeeperColors.thornRed,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: KeeperFonts.body,
      colorScheme: scheme,
      scaffoldBackgroundColor: KeeperColors.midnight,
      cardTheme: CardThemeData(
        color: KeeperColors.nightBlue,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: KeeperColors.lampGold.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: KeeperColors.midnight,
        foregroundColor: KeeperColors.parchment,
        elevation: 0,
        centerTitle: true,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: KeeperColors.outline,
        indicatorColor: KeeperColors.lampGold.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? KeeperColors.lampGold : KeeperColors.mist,
          );
        }),
      ),
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: Color(0xFFB7791F),
      onPrimary: Colors.white,
      secondary: KeeperColors.ember,
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: KeeperColors.ink,
      error: KeeperColors.thornRed,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: KeeperFonts.body,
      colorScheme: scheme,
      scaffoldBackgroundColor: KeeperColors.parchment,
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: const Color(0xFFB7791F).withValues(alpha: 0.22),
            width: 1,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: KeeperColors.parchment,
        foregroundColor: KeeperColors.ink,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
