import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/task.dart';
import '../../providers/shop_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/home_style.dart';
import '../../widgets/shop_decorations.dart';
import 'task_form_sheet.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>();

    return Scaffold(
      backgroundColor: HomeStyle.pageBg,
      appBar: AppBar(
        title: Text(AppStrings.t(context, 'tasksTitle'), style: HomeStyle.sectionTitle.copyWith(fontSize: 20)),
        centerTitle: false,
        actions: [
          IconButton(icon: const Icon(Icons.add, color: AppColors.textPrimary), onPressed: () => TaskFormSheet.show(context)),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Row(
              children: [
                _FilterChip(filter: TaskFilter.yesterday, label: 'filterYesterday'),
                _FilterChip(filter: TaskFilter.today, label: 'filterToday'),
                _FilterChip(filter: TaskFilter.tomorrow, label: 'filterTomorrow'),
                _FilterChip(filter: TaskFilter.next7days, label: 'filterNext7'),
                _FilterChip(filter: TaskFilter.all, label: 'seeAll'),
              ],
            ),
          ),
          Expanded(
            child: tasks.filteredTasks.isEmpty
                ? Center(
                    child: Container(
                      margin: const EdgeInsets.all(20),
                      padding: const EdgeInsets.all(32),
                      decoration: shopCardDecoration(context, fillColor: AppColors.cardGreen),
                      child: Text(AppStrings.t(context, 'emptyTasks'), textAlign: TextAlign.center, style: HomeStyle.cardTitle),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: tasks.filteredTasks.length,
                    itemBuilder: (_, i) => _TaskCard(task: tasks.filteredTasks[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.fabBg,
        foregroundColor: Colors.white,
        onPressed: () => TaskFormSheet.show(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final TaskFilter filter;
  final String label;

  const _FilterChip({required this.filter, required this.label});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>();
    final selected = tasks.filter == filter;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: FilterPill(
        label: AppStrings.t(context, label),
        selected: selected,
        onTap: () => tasks.setFilter(filter),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final StudyTask task;

  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: shopWhiteCardDecoration(context, radius: 16),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) async {
            final wasDone = task.isCompleted;
            await context.read<TaskProvider>().toggleComplete(task.id);
            if (!wasDone) await context.read<ShopProvider>().rewardForTaskComplete();
          },
          activeColor: AppColors.success,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: task.description != null ? Text(task.description!, style: TextStyle(color: AppColors.textSecondary)) : null,
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.iconTint),
          onPressed: () => TaskFormSheet.show(context, existing: task),
        ),
        onTap: () => TaskFormSheet.show(context, existing: task),
      ),
    );
  }
}
