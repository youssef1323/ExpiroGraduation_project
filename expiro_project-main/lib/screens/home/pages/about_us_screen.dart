import 'package:flutter/material.dart';
import 'package:expiro_project/theme/app_colors.dart';
import 'package:expiro_project/theme/app_strings.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c      = AppColors.of(context);
    final s      = AppStrings.of(context);
    final isDark = c.isDark;

    return Scaffold(
      backgroundColor: c.scaffold,
      body: Container(
        decoration: !isDark ? const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFFD6CFCF), Color(0xFFD5CECE)],
          ),
        ) : null,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38, height: 38,
                        decoration: BoxDecoration(
                            color: c.card, shape: BoxShape.circle,
                            border: Border.all(color: AppColors.teal.withOpacity(0.7))),
                        child: Icon(Icons.arrow_back_ios_new, color: c.textPrimary, size: 16),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(s.aboutUs,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: c.textPrimary)),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        width: 100, height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                              colors: [Color(0xFF461888), AppColors.teal],
                              begin: Alignment.topLeft, end: Alignment.bottomRight),
                          boxShadow: [BoxShadow(
                              color: AppColors.purple.withOpacity(0.35), blurRadius: 24, spreadRadius: 4)],
                        ),
                        child: const Icon(Icons.hourglass_top_rounded, color: Colors.white, size: 46),
                      ),
                      const SizedBox(height: 16),
                      Text(s.appName,
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: c.textPrimary)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                            color: AppColors.teal.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.teal.withOpacity(0.4))),
                        child: const Text('Version 1.0.0',
                            style: TextStyle(color: AppColors.teal, fontSize: 13, fontWeight: FontWeight.w500)),
                      ),
                      const SizedBox(height: 24),
                      _AboutCard(c: c, isDark: isDark,
                          icon: Icons.rocket_launch_outlined, color: AppColors.purple,
                          title: s.ourMission,   body: s.ourMissionBody),
                      const SizedBox(height: 12),
                      _AboutCard(c: c, isDark: isDark,
                          icon: Icons.shield_outlined, color: AppColors.teal,
                          title: s.privacyFirst, body: s.privacyBody),
                      const SizedBox(height: 12),
                      _AboutCard(c: c, isDark: isDark,
                          icon: Icons.favorite_outline_rounded, color: AppColors.orange,
                          title: s.madeWithLove, body: s.madeBody),
                      const SizedBox(height: 24),
                      Text(s.copyright,
                          style: TextStyle(fontSize: 12, color: c.textHint)),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  final AppColors c;
  final bool isDark;
  final IconData icon;
  final Color color;
  final String title, body;
  const _AboutCard({required this.c, required this.isDark, required this.icon,
    required this.color, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A1848) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.teal.withOpacity(isDark ? 0.7 : 0.5)),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary)),
                const SizedBox(height: 5),
                Text(body,  style: TextStyle(fontSize: 13, color: c.textSecondary, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
