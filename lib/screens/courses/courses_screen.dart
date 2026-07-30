import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/course_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/shop_provider.dart';
import '../../models/course.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/home_style.dart';
import '../shop/shop_screen.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  static const _colors = ['#C2E7EB', '#D4EDDA', '#FFF2AF', '#E8DFF5', '#FCE4EC', '#FFCCBC'];

  @override
  Widget build(BuildContext context) {
    final courses = context.watch<CourseProvider>();
    final shop = context.watch<ShopProvider>();

    return Scaffold(
      backgroundColor: HomeStyle.pageBg,
      appBar: AppBar(
        title: Text(AppStrings.t(context, 'coursesTitle')),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _addCourse(context),
          ),
        ],
      ),
      body: courses.courses.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.school_outlined, size: 64, color: AppColors.primary.withValues(alpha: 0.5)),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => _addCourse(context),
                    child: Text(AppStrings.t(context, 'addCourse')),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: courses.courses.length,
              itemBuilder: (_, i) {
                final c = courses.courses[i];
                final color = Color(int.parse(c.colorHex.replaceFirst('#', '0xFF')));
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: color,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: c.instructor != null ? Text(c.instructor!) : null,
                    onTap: () => _editCourse(context, c),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmDeleteCourse(context, c),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (!shop.canAddMoreCourses(courses.courses.length)) {
            AppToast.show(context, title: AppStrings.t(context, 'courseLimitReached'));
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen(initialTab: ShopRewardsTab.features)));
            return;
          }
          _addCourse(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _addCourse(BuildContext context) async {
    final shop = context.read<ShopProvider>();
    final courses = context.read<CourseProvider>();
    if (!shop.canAddMoreCourses(courses.courses.length)) {
      AppToast.show(context, title: AppStrings.t(context, 'courseLimitReached'));
      return;
    }

    final nameCtrl = TextEditingController();
    final instructorCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.t(context, 'addCourse')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: AppStrings.t(context, 'courseName')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: instructorCtrl,
              decoration: InputDecoration(labelText: AppStrings.t(context, 'instructor')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t(context, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppStrings.t(context, 'save'))),
        ],
      ),
    );

    if (ok == true && nameCtrl.text.trim().isNotEmpty && context.mounted) {
      final color = _colors[courses.courses.length % _colors.length];
      await courses.addCourse(
        name: nameCtrl.text.trim(),
        instructor: instructorCtrl.text.trim().isEmpty ? null : instructorCtrl.text.trim(),
        colorHex: color,
      );
    }
    nameCtrl.dispose();
    instructorCtrl.dispose();
  }

  Future<void> _editCourse(BuildContext context, Course course) async {
    final courses = context.read<CourseProvider>();
    final schedule = context.read<ScheduleProvider>();
    final nameCtrl = TextEditingController(text: course.name);
    final instructorCtrl = TextEditingController(text: course.instructor ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.t(context, 'editCourse')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: AppStrings.t(context, 'courseName')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: instructorCtrl,
              decoration: InputDecoration(labelText: AppStrings.t(context, 'instructor')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t(context, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppStrings.t(context, 'save'))),
        ],
      ),
    );

    if (ok == true && nameCtrl.text.trim().isNotEmpty && context.mounted) {
      final updated = course.copyWith(
        name: nameCtrl.text.trim(),
        instructor: instructorCtrl.text.trim().isEmpty ? null : instructorCtrl.text.trim(),
      );
      await courses.updateCourse(updated);
      await schedule.syncCourseMetadata(
        courseId: updated.id,
        title: updated.name,
        colorHex: updated.colorHex,
      );
    }
    nameCtrl.dispose();
    instructorCtrl.dispose();
  }

  Future<void> _confirmDeleteCourse(BuildContext context, Course course) async {
    final courses = context.read<CourseProvider>();
    final schedule = context.read<ScheduleProvider>();
    final linked = schedule.countEntriesForCourse(course.id);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(
          linked > 0
              ? AppStrings.t(context, 'deleteCourseWithSchedule', {'count': linked.toString()})
              : AppStrings.t(context, 'deleteCourseConfirm'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t(context, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppStrings.t(context, 'delete'))),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      await schedule.deleteEntriesForCourse(course.id);
      await courses.deleteCourse(course.id);
    }
  }
}
