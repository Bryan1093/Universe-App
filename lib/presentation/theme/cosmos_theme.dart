import 'package:flutter/material.dart';

import 'cosmos_colors.dart';

class CosmosTheme {
  CosmosTheme._();

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: CosmosColors.deepVoid,
      colorScheme: const ColorScheme.dark(
        primary: CosmosColors.jwstGold,
        secondary: CosmosColors.pulsarCyan,
        surface: CosmosColors.observatorySurface,
        error: CosmosColors.redGiantRose,
        onPrimary: CosmosColors.deepVoid,
        onSecondary: CosmosColors.deepVoid,
        onSurface: CosmosColors.textPrimary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: CosmosColors.observatorySurface.withValues(alpha: 0.94),
        indicatorColor: CosmosColors.jwstGold.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected
                ? CosmosColors.jwstGold
                : CosmosColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected
                ? CosmosColors.jwstGold
                : CosmosColors.textSecondary,
          );
        }),
      ),
      dividerColor: CosmosColors.border,
      textTheme: base.textTheme.apply(
        bodyColor: CosmosColors.textPrimary,
        displayColor: CosmosColors.textPrimary,
      ),
    );
  }
}
