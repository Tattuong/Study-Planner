import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';

class HomeStyle {
  HomeStyle._();

  static const Color pageBg = AppColors.background;
  static const double cardRadius = 24.0;

  static final TextStyle sectionTitle = GoogleFonts.nunito(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
  );

  static final TextStyle cardTitle = GoogleFonts.nunito(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static final TextStyle chipLabel = GoogleFonts.nunito(
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle badgeText = GoogleFonts.nunito(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  static BoxDecoration pastelCard(Color color, {double? radius}) => BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius ?? cardRadius),
        boxShadow: softShadow,
      );

  static BoxDecoration whiteCard({double? radius}) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius ?? cardRadius),
        boxShadow: softShadow,
      );

  static BoxDecoration yellowButton() => BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(20),
      );

  static BoxDecoration filterPill({required bool selected}) => BoxDecoration(
        color: selected ? AppColors.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      );

  static BoxDecoration settingsMenuCard() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(cardRadius),
        border: Border.all(color: AppColors.divider),
        boxShadow: softShadow,
      );
}

/// Filter pill matching mockup: yellow bg when selected, plain text otherwise.
class FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: HomeStyle.filterPill(selected: selected),
        child: Text(
          label,
          style: HomeStyle.chipLabel.copyWith(
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
