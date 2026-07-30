import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/schedule_weekday.dart';
import '../../models/course.dart';
import '../../models/schedule_entry.dart';
import '../../providers/course_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/home_style.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final schedule = context.watch<ScheduleProvider>();
    final entries = schedule.selectedDayEntries;
    final selected = schedule.selectedDate;
    final locale = Localizations.localeOf(context).toString();
    final dayTitle = DateFormat('EEEE, MMM d', locale).format(selected);

    return Scaffold(
      backgroundColor: HomeStyle.pageBg,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.fabBg,
        foregroundColor: Colors.white,
        onPressed: () => _showClassDialog(context),
        child: const Icon(Icons.add),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(AppStrings.t(context, 'scheduleTitle'), style: HomeStyle.sectionTitle),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Text(AppStrings.t(context, 'thisWeek'), style: HomeStyle.cardTitle),
                  const Spacer(),
                  TextButton(
                    onPressed: schedule.goToToday,
                    child: Text(
                      AppStrings.t(context, 'today'),
                      style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _WeekPicker(selected: selected, onSelect: schedule.selectDate),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(
                dayTitle,
                style: HomeStyle.cardTitle.copyWith(fontSize: 16),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: entries.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(32),
                      decoration: HomeStyle.pastelCard(AppColors.cardGreen),
                      child: Center(
                        child: Text(
                          AppStrings.t(context, 'noSchedule'),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : _TimelineView(
                      entries: entries,
                      onTap: (entry) => _showClassDialog(context, entry: entry),
                      onDelete: (entry) => _confirmDelete(context, entry),
                    ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  static Future<void> _showClassDialog(BuildContext context, {ScheduleEntry? entry}) async {
    final schedule = context.read<ScheduleProvider>();
    final courses = context.read<CourseProvider>().courses;
    if (courses.isEmpty) {
      AppToast.show(context, title: AppStrings.t(context, 'addClassNeedCourse'));
      return;
    }

    final isEdit = entry != null;
    Course selected = courses.firstWhere(
      (c) => c.id == entry?.courseId,
      orElse: () => courses.first,
    );
    var weekday = entry?.weekday ?? ScheduleWeekday.indexOf(schedule.selectedDate);
    var start = TimeOfDay(
      hour: entry?.startHour ?? 8,
      minute: entry?.startMinute ?? 0,
    );
    var end = TimeOfDay(
      hour: entry?.endHour ?? 9,
      minute: entry?.endMinute ?? 0,
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(AppStrings.t(context, isEdit ? 'editClass' : 'addClass')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<Course>(
                  value: selected,
                  decoration: InputDecoration(labelText: AppStrings.t(context, 'selectCourse')),
                  items: [
                    for (final c in courses)
                      DropdownMenuItem(value: c, child: Text(c.name)),
                  ],
                  onChanged: (c) {
                    if (c != null) setState(() => selected = c);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: weekday,
                  decoration: InputDecoration(labelText: AppStrings.t(context, 'dayOfWeek')),
                  items: [
                    for (var i = 0; i < ScheduleWeekday.labels.length; i++)
                      DropdownMenuItem(value: i, child: Text(ScheduleWeekday.labels[i])),
                  ],
                  onChanged: (d) {
                    if (d != null) setState(() => weekday = d);
                  },
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(AppStrings.t(context, 'startTime')),
                  trailing: Text(start.format(ctx)),
                  onTap: () async {
                    final picked = await showTimePicker(context: ctx, initialTime: start);
                    if (picked != null) setState(() => start = picked);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(AppStrings.t(context, 'endTime')),
                  trailing: Text(end.format(ctx)),
                  onTap: () async {
                    final picked = await showTimePicker(context: ctx, initialTime: end);
                    if (picked != null) setState(() => end = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t(context, 'cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppStrings.t(context, 'save'))),
          ],
        ),
      ),
    );

    if (ok != true || !context.mounted) return;

    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    if (endMinutes <= startMinutes) {
      AppToast.show(context, title: AppStrings.t(context, 'invalidTimeRange'), icon: Icons.warning_amber_rounded);
      return;
    }

    if (isEdit) {
      await schedule.updateEntry(
        entry!.copyWith(
          courseId: selected.id,
          title: selected.name,
          weekday: weekday,
          startHour: start.hour,
          startMinute: start.minute,
          endHour: end.hour,
          endMinute: end.minute,
          colorHex: selected.colorHex,
        ),
      );
    } else {
      await schedule.addEntry(
        courseId: selected.id,
        title: selected.name,
        weekday: weekday,
        startHour: start.hour,
        startMinute: start.minute,
        endHour: end.hour,
        endMinute: end.minute,
        colorHex: selected.colorHex,
      );
    }

    if (!context.mounted) return;
    final targetDay = ScheduleWeekday.daysInWeek(schedule.selectedDate)[weekday];
    schedule.selectDate(targetDay);
  }

  static Future<void> _confirmDelete(BuildContext context, ScheduleEntry entry) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(AppStrings.t(context, 'deleteClassConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t(context, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppStrings.t(context, 'delete'))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<ScheduleProvider>().deleteEntry(entry.id);
    }
  }
}

class _WeekPicker extends StatelessWidget {
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  const _WeekPicker({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final days = ScheduleWeekday.daysInWeek(selected);
    final today = ScheduleWeekday.dateOnly(DateTime.now());

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          for (final d in days)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(d),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                  child: Column(
                    children: [
                      Text(
                        ScheduleWeekday.labelOf(d),
                        style: HomeStyle.chipLabel.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _isSameDay(d, selected)
                              ? AppColors.cardBlue
                              : _isSameDay(d, today)
                                  ? AppColors.cardYellow.withValues(alpha: 0.45)
                                  : Colors.transparent,
                          shape: BoxShape.circle,
                          border: _isSameDay(d, today) && !_isSameDay(d, selected)
                              ? Border.all(color: AppColors.cardYellow, width: 1.5)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          DateFormat('dd').format(d),
                          style: HomeStyle.sectionTitle.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _TimelineView extends StatelessWidget {
  final List<ScheduleEntry> entries;
  final ValueChanged<ScheduleEntry> onTap;
  final ValueChanged<ScheduleEntry> onDelete;

  const _TimelineView({
    required this.entries,
    required this.onTap,
    required this.onDelete,
  });

  static const _hourHeight = 72.0;

  @override
  Widget build(BuildContext context) {
    final startHour = _resolveStartHour(entries);
    final endHour = _resolveEndHour(entries);
    final hours = List.generate(endHour - startHour + 1, (i) => startHour + i);
    final timelineHeight = hours.length * _hourHeight;

    return SingleChildScrollView(
      child: SizedBox(
        height: timelineHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 64,
              child: Column(
                children: hours.map((h) {
                  return SizedBox(
                    height: _hourHeight,
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8, top: 2),
                        child: Text(
                          _formatHourLabel(h),
                          style: HomeStyle.chipLabel.copyWith(color: AppColors.textMuted, fontSize: 11),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    children: hours.map((_) {
                      return SizedBox(
                        height: _hourHeight,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: LayoutBuilder(
                            builder: (_, c) => CustomPaint(
                              size: Size(c.maxWidth, 1),
                              painter: _DashedLinePainter(color: AppColors.textMuted.withValues(alpha: 0.25)),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  ...entries.map((e) => _buildBlock(context, e, startHour)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlock(BuildContext context, ScheduleEntry e, int startHour) {
    final top = ((e.startHour - startHour) + e.startMinute / 60.0) * _hourHeight;
    final height = ((e.endHour - e.startHour) + (e.endMinute - e.startMinute) / 60.0) * _hourHeight;
    final color = _parseColor(e.colorHex);
    final isWhite = e.colorHex.toUpperCase() == '#FFFFFF';
    final dayLabel = ScheduleWeekday.labels[e.weekday];

    return Positioned(
      top: top.clamp(0, double.infinity),
      left: 0,
      right: 8,
      height: height.clamp(48, 240),
      child: GestureDetector(
        onTap: () => onTap(e),
        onLongPress: () => onDelete(e),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isWhite ? Colors.white : color,
            borderRadius: BorderRadius.circular(14),
            border: isWhite ? Border.all(color: AppColors.cardBlue, width: 1.5) : null,
            boxShadow: HomeStyle.softShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                e.title,
                style: HomeStyle.cardTitle.copyWith(fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${_formatTime(e.startHour, e.startMinute)} – ${_formatTime(e.endHour, e.endMinute)}',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
              Text(
                AppStrings.t(context, 'scheduleRepeatsWeekly', {'day': dayLabel}),
                style: TextStyle(color: AppColors.textMuted, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _resolveStartHour(List<ScheduleEntry> entries) {
    if (entries.isEmpty) return 7;
    final minHour = entries.map((e) => e.startHour).reduce((a, b) => a < b ? a : b);
    return minHour < 7 ? minHour : 7;
  }

  int _resolveEndHour(List<ScheduleEntry> entries) {
    if (entries.isEmpty) return 20;
    final maxEnd = entries.map((e) {
      if (e.endMinute > 0) return e.endHour + 1;
      return e.endHour;
    }).reduce((a, b) => a > b ? a : b);
    return maxEnd > 20 ? maxEnd : 20;
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.cardBlue;
    }
  }

  String _formatHourLabel(int h) {
    if (h == 0) return '12:00am';
    if (h < 12) return '$h:00am';
    if (h == 12) return '12:00pm';
    return '${h - 12}:00pm';
  }

  String _formatTime(int h, int m) {
    final period = h >= 12 ? 'pm' : 'am';
    final hour = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    final min = m.toString().padLeft(2, '0');
    return '$hour:$min$period';
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;

  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
