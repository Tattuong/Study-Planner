import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/shop_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/coin_balance_chip.dart';
import '../../widgets/coin_purchase_sheet.dart';
import '../../widgets/home_style.dart';
import '../../widgets/shop_decorations.dart';
import '../courses/courses_screen.dart';
import '../pomodoro/pomodoro_screen.dart';
import '../progress/progress_screen.dart';
import '../settings/settings_screen.dart';
import '../shop/shop_screen.dart';
import '../tasks/task_form_sheet.dart';
import '../tasks/tasks_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>();
    final shop = context.watch<ShopProvider>();
    final previewTasks = tasks.filteredTasks.take(5).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.t(context, 'homeTitle'),
                    style: HomeStyle.sectionTitle,
                  ),
                ),
                CoinBalanceChip(
                  onTap: shop.isBillingDisabled ? null : () => CoinPurchaseSheet.show(context),
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: shopCardDecoration(context, fillColor: AppColors.cardBlue),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.t(context, 'progressCardTitle'),
                          style: HomeStyle.cardTitle,
                        ),
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CoursesScreen()),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            decoration: HomeStyle.yellowButton(),
                            child: Text(
                              AppStrings.t(context, 'goToCourses'),
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.menu_book_rounded, size: 64, color: AppColors.iconTint),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: shop.hasRemoveAds
                ? const SizedBox.shrink()
                : _PremiumBanner(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ShopScreen(initialTab: ShopRewardsTab.premium)),
                    ),
                  ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                Expanded(child: Text(AppStrings.t(context, 'tasksTitle'), style: HomeStyle.sectionTitle.copyWith(fontSize: 18))),
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TasksScreen())),
                  child: Text(AppStrings.t(context, 'seeAll')),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: _TaskFilterChips()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: shopCardDecoration(context, fillColor: AppColors.cardGreen),
                  child: previewTasks.isEmpty
                      ? Column(
                          children: [
                            Icon(Icons.school_outlined, size: 72, color: AppColors.iconTint.withValues(alpha: 0.6)),
                            const SizedBox(height: 12),
                            Text(
                              AppStrings.t(context, 'emptyTasks'),
                              textAlign: TextAlign.center,
                              style: HomeStyle.cardTitle.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                          ],
                        )
                      : Column(
                          children: previewTasks
                              .map((t) => _TaskTile(taskId: t.id, title: t.title, done: t.isCompleted))
                              .toList(),
                        ),
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton.small(
                    backgroundColor: AppColors.fabBg,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    onPressed: () => TaskFormSheet.show(context),
                    child: const Icon(Icons.add),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.timer_outlined,
                    label: AppStrings.t(context, 'navPomodoro'),
                    color: AppColors.cardYellow,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PomodoroScreen())),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.show_chart_outlined,
                    label: AppStrings.t(context, 'navProgress'),
                    color: AppColors.cardPink,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProgressScreen())),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}

class _PremiumBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _PremiumBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(HomeStyle.cardRadius),
      elevation: 0,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HomeStyle.cardRadius),
        child: Container(
          decoration: shopWhiteCardDecoration(context, radius: HomeStyle.cardRadius).copyWith(
            boxShadow: HomeStyle.softShadow,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.workspace_premium_outlined, color: AppColors.iconTint, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppStrings.t(context, 'premiumBanner'),
                  style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskFilterChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>();
    final filters = [
      (TaskFilter.yesterday, 'filterYesterday'),
      (TaskFilter.today, 'filterToday'),
      (TaskFilter.tomorrow, 'filterTomorrow'),
      (TaskFilter.next7days, 'filterNext7'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: filters.map((f) {
          final selected = tasks.filter == f.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 4),
            child: FilterPill(
              label: AppStrings.t(context, f.$2),
              selected: selected,
              onTap: () => tasks.setFilter(f.$1),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final String taskId;
  final String title;
  final bool done;

  const _TaskTile({required this.taskId, required this.title, required this.done});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(
        value: done,
        onChanged: (_) async {
          await context.read<TaskProvider>().toggleComplete(taskId);
          if (!done) await context.read<ShopProvider>().rewardForTaskComplete();
        },
        activeColor: AppColors.success,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      title: Text(
        title,
        style: TextStyle(
          decoration: done ? TextDecoration.lineThrough : null,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(label, style: HomeStyle.badgeText.copyWith(fontSize: 13)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
