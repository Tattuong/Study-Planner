import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../providers/course_provider.dart';
import 'main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameCtrl = TextEditingController();

  Future<void> _finish() async {
    if (_nameCtrl.text.trim().isNotEmpty) {
      await context.read<CourseProvider>().addCourse(name: _nameCtrl.text.trim());
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sp_onboarding_seen', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => MainShell(key: MainShell.shellKey)),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _finish,
                  child: Text(AppStrings.t(context, 'skipOnboarding')),
                ),
              ),
              const Spacer(),
              Icon(Icons.school_rounded, size: 80, color: AppColors.primary),
              const SizedBox(height: 24),
              Text(
                AppStrings.t(context, 'onboardingTitle'),
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Text(
                AppStrings.t(context, 'onboardingDesc'),
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: AppStrings.t(context, 'onboardingCourses'),
                  hintText: AppStrings.t(context, 'courseName'),
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _finish,
                child: Text(AppStrings.t(context, 'onboardingStart')),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
