import 'package:material_ui/material_ui.dart';

import 'brand_tokens.dart';

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: BrandTokens.accent,
    surface: BrandTokens.paper,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: BrandTokens.paper,
    textTheme: Typography.material2021().black.apply(
      bodyColor: BrandTokens.ink,
      displayColor: BrandTokens.ink,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: BrandTokens.ink,
    ),
  );
}
