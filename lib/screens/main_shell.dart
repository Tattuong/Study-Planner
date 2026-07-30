import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../widgets/home_style.dart';
import '../../widgets/shop_decorations.dart';
import 'home/home_screen.dart';
import 'schedule/schedule_screen.dart';
import 'settings/settings_screen.dart';
import 'shop/shop_screen.dart';
import 'tasks/tasks_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  static final GlobalKey<MainShellState> shellKey = GlobalKey<MainShellState>();

  static MainShellState? get instance => shellKey.currentState;

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _index = 0;

  void openShop({ShopRewardsTab tab = ShopRewardsTab.all}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ShopScreen(initialTab: tab)),
    );
  }

  void _onTabChanged(int i) => setState(() => _index = i);

  Widget _buildTab(int i) {
    return switch (i) {
      0 => const RepaintBoundary(child: HomeScreen()),
      1 => const RepaintBoundary(child: ScheduleScreen()),
      2 => const RepaintBoundary(child: TasksScreen()),
      3 => const RepaintBoundary(child: SettingsScreen(embedded: true)),
      _ => const SizedBox.shrink(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ShopBackground(
        child: SafeArea(
          bottom: false,
          child: _buildTab(_index),
        ),
      ),
      bottomNavigationBar: _BottomNav(index: _index, onChanged: _onTabChanged),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _BottomNav({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom > 0 ? bottom : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.home_rounded, active: index == 0, onTap: () => onChanged(0)),
          _NavItem(icon: Icons.calendar_month_outlined, active: index == 1, onTap: () => onChanged(1)),
          _NavItem(icon: Icons.checklist_rounded, active: index == 2, onTap: () => onChanged(2)),
          _NavItem(icon: Icons.settings_outlined, active: index == 3, onTap: () => onChanged(3)),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: active ? AppColors.accent : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 24,
          color: active ? AppColors.textPrimary : AppColors.textMuted,
        ),
      ),
    );
  }
}
