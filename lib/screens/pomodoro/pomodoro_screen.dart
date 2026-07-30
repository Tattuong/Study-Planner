import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/pomodoro_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/home_style.dart';

class PomodoroScreen extends StatelessWidget {
  const PomodoroScreen({super.key});

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final pomodoro = context.watch<PomodoroProvider>();
    final shop = context.watch<ShopProvider>();

    return Scaffold(
      backgroundColor: HomeStyle.pageBg,
      appBar: AppBar(title: Text(AppStrings.t(context, 'pomodoroTitle'))),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              pomodoro.phaseLabel,
              style: HomeStyle.sectionTitle.copyWith(color: AppColors.iconTint),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 220,
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: pomodoro.progress,
                    strokeWidth: 10,
                    backgroundColor: AppColors.cardBlue,
                    color: AppColors.primaryDark,
                  ),
                  Text(
                    _formatTime(pomodoro.remainingSeconds),
                    style: HomeStyle.sectionTitle.copyWith(fontSize: 36),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ActionButton(
                  icon: pomodoro.isRunning ? Icons.pause : Icons.play_arrow,
                  label: pomodoro.isRunning ? AppStrings.t(context, 'pause') : AppStrings.t(context, 'start'),
                  onTap: pomodoro.isRunning ? pomodoro.pause : pomodoro.start,
                ),
                const SizedBox(width: 12),
                _ActionButton(
                  icon: Icons.refresh,
                  label: AppStrings.t(context, 'reset'),
                  onTap: pomodoro.reset,
                ),
                const SizedBox(width: 12),
                _ActionButton(
                  icon: Icons.skip_next,
                  label: AppStrings.t(context, 'skip'),
                  onTap: () async {
                    pomodoro.skip();
                    await shop.rewardForPomodoro();
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (!shop.hasPomodoroPro)
              Text(
                AppStrings.t(context, 'pomodoroProLocked'),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            if (shop.hasPomodoroPro) ...[
              const SizedBox(height: 16),
              _DurationSlider(
                label: AppStrings.t(context, 'focus'),
                value: pomodoro.focusMinutes,
                onChanged: (v) => pomodoro.setDurations(focus: v),
              ),
              _DurationSlider(
                label: AppStrings.t(context, 'longBreak'),
                value: pomodoro.longBreakMinutes,
                onChanged: (v) => pomodoro.setDurations(longBreak: v),
              ),
            ],
            const Spacer(),
            Text(
              AppStrings.t(context, 'sessionsCompleted', {'count': pomodoro.completedSessions.toString()}),
              style: HomeStyle.cardTitle,
            ),
            Text(
              AppStrings.t(context, 'totalFocusTime', {'mins': pomodoro.totalFocusMinutes.toString()}),
              style: TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FloatingActionButton(onPressed: onTap, child: Icon(icon)),
        const SizedBox(height: 4),
        Text(label, style: HomeStyle.chipLabel),
      ],
    );
  }
}

class _DurationSlider extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  const _DurationSlider({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 80, child: Text(label)),
        Expanded(
          child: Slider(
            min: 5,
            max: 60,
            divisions: 11,
            value: value.toDouble(),
            label: '$value min',
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        Text('$value'),
      ],
    );
  }
}
