import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/backup_service.dart';
import '../../core/services/notification_service.dart';
import '../../providers/locale_provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/pomodoro_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/coin_balance_chip.dart';
import '../../widgets/coin_purchase_sheet.dart';
import '../../widgets/home_style.dart';
import '../../widgets/shop_decorations.dart';
import '../privacy_policy_screen.dart';
import '../shop/shop_screen.dart';

class SettingsScreen extends StatelessWidget {
  final bool embedded;

  const SettingsScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final theme = context.watch<ThemeProvider>();
    final locale = context.watch<LocaleProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final menuDecoration = isDark
        ? BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(HomeStyle.cardRadius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          )
        : HomeStyle.settingsMenuCard();

    final content = CustomScrollView(
      slivers: [
        if (!embedded)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(AppStrings.t(context, 'settingsTitle'), style: HomeStyle.sectionTitle),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: shopCardDecoration(context, fillColor: AppColors.cardBlue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.palette_outlined, color: AppColors.iconOnPastel),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Study Planner', style: HomeStyle.cardTitle),
                            Text(
                              '${AppStrings.t(context, 'version')} 1.0.0',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.help_outline, color: AppColors.iconOnPastel),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ShopScreen(initialTab: ShopRewardsTab.premium)),
                      ),
                      child: Text(AppStrings.t(context, 'goToPremium')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Container(
              decoration: menuDecoration,
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.palette_outlined,
                    title: AppStrings.t(context, 'themeColor'),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen(initialTab: ShopRewardsTab.themes))),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _SettingTile(
                    icon: Icons.language_outlined,
                    title: AppStrings.t(context, 'changeLanguage'),
                    subtitle: locale.isVietnamese ? 'Tiếng Việt' : 'English',
                    onTap: () => _pickLanguage(context, locale),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _SettingTile(
                    icon: Icons.cloud_upload_outlined,
                    title: AppStrings.t(context, 'createBackup'),
                    locked: !shop.hasBackup,
                    lockedHint: AppStrings.t(context, 'backupLocked'),
                    onTap: shop.hasBackup ? () => _createBackup(context) : () => _openShop(context, ShopRewardsTab.features),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _SettingTile(
                    icon: Icons.restore_outlined,
                    title: AppStrings.t(context, 'restoreData'),
                    locked: !shop.hasBackup,
                    lockedHint: AppStrings.t(context, 'restoreLocked'),
                    onTap: shop.hasBackup ? () => _restoreData(context) : () => _openShop(context, ShopRewardsTab.features),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _SettingTile(
                    icon: Icons.notifications_off_outlined,
                    title: AppStrings.t(context, 'cancelNotifications'),
                    onTap: () async {
                      await NotificationService.instance.cancelAll();
                      if (context.mounted) AppToast.show(context, title: AppStrings.t(context, 'notificationsCancelled'));
                    },
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _SettingTile(
                    icon: Icons.dark_mode_outlined,
                    title: AppStrings.t(context, 'darkMode'),
                    trailing: Switch(
                      value: theme.isDarkMode,
                      onChanged: (_) => theme.toggleTheme(),
                      activeTrackColor: AppColors.accent,
                      activeThumbColor: AppColors.textPrimary,
                    ),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _SettingTile(
                    icon: Icons.storefront_outlined,
                    title: AppStrings.t(context, 'navShop'),
                    subtitle: '${shop.coins} ${AppStrings.t(context, 'coinsLabel')}',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen())),
                  ),
                  if (!shop.isBillingDisabled) ...[
                    const Divider(height: 1, indent: 56, color: AppColors.divider),
                    _SettingTile(
                      icon: Icons.restore_page_outlined,
                      title: 'Restore purchases',
                      onTap: () async {
                        await shop.billing.restorePurchases();
                        if (context.mounted) AppToast.show(context, title: 'Restored');
                      },
                    ),
                  ],
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _SettingTile(
                    icon: Icons.file_download_outlined,
                    title: AppStrings.t(context, 'exportData'),
                    locked: !shop.hasExportData,
                    lockedHint: AppStrings.t(context, 'exportLocked'),
                    onTap: shop.hasExportData ? () => _exportData(context) : () => _openShop(context, ShopRewardsTab.features),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _SettingTile(
                    icon: Icons.privacy_tip_outlined,
                    title: AppStrings.t(context, 'privacyPolicy'),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );

    if (embedded) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.t(context, 'settingsTitle'),
                    style: HomeStyle.sectionTitle.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                CoinBalanceChip(onTap: shop.isBillingDisabled ? null : () => CoinPurchaseSheet.show(context)),
              ],
            ),
          ),
          Expanded(child: content),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(AppStrings.t(context, 'settingsTitle')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CoinBalanceChip(onTap: shop.isBillingDisabled ? null : () => CoinPurchaseSheet.show(context)),
          ),
        ],
      ),
      body: content,
    );
  }

  void _openShop(BuildContext context, ShopRewardsTab tab) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ShopScreen(initialTab: tab)));
  }

  void _pickLanguage(BuildContext context, LocaleProvider locale) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: const Text('English'), onTap: () { locale.setEnglish(); Navigator.pop(ctx); }),
            ListTile(title: const Text('Tiếng Việt'), onTap: () { locale.setVietnamese(); Navigator.pop(ctx); }),
          ],
        ),
      ),
    );
  }

  Future<void> _exportData(BuildContext context) async {
    final data = await BackupService.instance.exportAll();
    await Share.share(jsonEncode(data), subject: 'Study Planner Export');
  }

  Future<void> _createBackup(BuildContext context) async {
    final data = await BackupService.instance.exportAll();
    await Share.share(jsonEncode(data), subject: 'Study Planner Backup');
    if (context.mounted) AppToast.show(context, title: 'Backup created');
  }

  Future<void> _restoreData(BuildContext context) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.t(context, 'restoreData')),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Paste backup JSON here',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t(context, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppStrings.t(context, 'save'))),
        ],
      ),
    );
    if (ok != true || controller.text.trim().isEmpty || !context.mounted) {
      controller.dispose();
      return;
    }
    try {
      await BackupService.instance.restoreFromJson(controller.text.trim());
      await context.read<ShopProvider>().reload();
      await context.read<CourseProvider>().reload();
      await context.read<TaskProvider>().reload();
      await context.read<ScheduleProvider>().reload();
      await context.read<PomodoroProvider>().reload();
      if (context.mounted) {
        AppToast.show(context, title: AppStrings.t(context, 'restoreSuccess'));
      }
    } catch (_) {
      if (context.mounted) {
        AppToast.show(context, title: AppStrings.t(context, 'restoreFailed'));
      }
    }
    controller.dispose();
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool locked;
  final String? lockedHint;

  const _SettingTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.locked = false,
    this.lockedHint,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? const Color(0xFFF1F5F9) : AppColors.textPrimary;
    final subtitleColor = isDark ? const Color(0xFFB0BEC5) : AppColors.textSecondary;
    final iconBg = isDark ? AppColors.darkCard : AppColors.cardBlue;
    final iconColor = isDark ? AppColors.primaryLight : AppColors.iconOnPastel;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconBg.withValues(alpha: isDark ? 1 : 0.85),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: titleColor),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!, style: TextStyle(color: subtitleColor, fontSize: 12))
          : (locked && lockedHint != null
              ? Text(lockedHint!, style: TextStyle(color: subtitleColor, fontSize: 12))
              : null),
      trailing: trailing ??
          (locked
              ? Icon(Icons.lock_outline, size: 18, color: subtitleColor)
              : Icon(Icons.chevron_right, color: subtitleColor, size: 20)),
      onTap: onTap,
    );
  }
}
