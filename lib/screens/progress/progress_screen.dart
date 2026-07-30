import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/pomodoro_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/home_style.dart';
import '../../widgets/shop_decorations.dart';
import '../shop/shop_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>();
    final pomodoro = context.watch<PomodoroProvider>();
    final shop = context.watch<ShopProvider>();
    final percent = (tasks.progressPercent * 100).round();

    return Scaffold(
      backgroundColor: HomeStyle.pageBg,
      appBar: AppBar(title: Text(AppStrings.t(context, 'progressTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: shopCardDecoration(context, fillColor: AppColors.cardBlue),
            child: Column(
              children: [
                Text(AppStrings.t(context, 'overallProgress'), style: HomeStyle.sectionTitle.copyWith(fontSize: 16)),
                const SizedBox(height: 16),
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: tasks.progressPercent,
                        strokeWidth: 10,
                        backgroundColor: Colors.white,
                        color: AppColors.primaryDark,
                      ),
                      Text('$percent%', style: HomeStyle.sectionTitle.copyWith(fontSize: 24)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.t(context, 'tasksCompleted', {
                    'done': tasks.completedCount.toString(),
                    'total': tasks.totalCount.toString(),
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: shopCardDecoration(context, fillColor: AppColors.cardGreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.t(context, 'todayProgress'), style: HomeStyle.cardTitle),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: tasks.totalCount == 0 ? 0 : tasks.todayCompletedCount / tasks.totalCount.clamp(1, 999),
                  backgroundColor: Colors.white,
                  color: AppColors.success,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 8),
                Text('${tasks.todayCompletedCount} ${AppStrings.t(context, 'completed').toLowerCase()}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (shop.hasProgressPro)
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: shopCardDecoration(context, fillColor: AppColors.cardYellow),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.t(context, 'weeklyChart'), style: HomeStyle.cardTitle),
                  const SizedBox(height: 12),
                  Expanded(
                    child: BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: List.generate(7, (i) {
                          return BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: (i + 1) * 1.5,
                                color: AppColors.primaryDark,
                                width: 16,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShopScreen(initialTab: ShopRewardsTab.features)),
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: shopCardDecoration(context, fillColor: AppColors.cardPink),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline),
                    const SizedBox(width: 12),
                    Expanded(child: Text(AppStrings.t(context, 'progressProLocked'))),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: shopCardDecoration(context, fillColor: AppColors.cardPink),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department, color: Colors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.t(context, 'studyStreak'), style: HomeStyle.cardTitle),
                      Text('${pomodoro.completedSessions} Pomodoro sessions'),
                    ],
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
