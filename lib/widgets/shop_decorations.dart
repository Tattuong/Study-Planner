import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shop_item.dart';
import '../providers/shop_provider.dart';
import 'app_ui.dart';

/// Applies purchased shop background behind page content.
class ShopBackground extends StatelessWidget {
  final Widget child;

  const ShopBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = shop.activeBackground.id == ShopCatalog.defaultBackgroundId
        ? null
        : shop.activeBackground.gradient;

    return AppDecorations.meshBackground(
      isDark: isDark,
      accentGradient: gradient,
      child: child,
    );
  }
}

/// Card decoration that respects purchased card skin.
BoxDecoration shopCardDecoration(
  BuildContext context, {
  required Color fillColor,
  double? radius,
}) {
  final skin = context.read<ShopProvider>().activeCardStyle;
  final r = radius ?? skin.borderRadius;

  if (skin.glassEffect) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppDecorations.glassCard(isDark: isDark, radius: r).copyWith(color: fillColor.withValues(alpha: 0.92));
  }

  return BoxDecoration(
    color: fillColor,
    borderRadius: BorderRadius.circular(r),
    border: skin.borderWidth > 0
        ? Border.all(color: skin.borderColor, width: skin.borderWidth)
        : null,
    boxShadow: [
      BoxShadow(
        color: skin.accentColor.withValues(alpha: 0.1),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

BoxDecoration shopWhiteCardDecoration(BuildContext context, {double? radius}) =>
    shopCardDecoration(context, fillColor: Colors.white, radius: radius);
