import 'package:flutter/material.dart';
import 'package:expiro_project/theme/app_colors.dart';

class StatCard extends StatelessWidget {
  final int value;
  final String label;
  final Animation<double> fadeAnimation;
  final Animation<Offset> slideAnimation;
  final Animation<double> scaleAnimation;
  final Listenable cardControllerAnimation;

  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.fadeAnimation,
    required this.slideAnimation,
    required this.scaleAnimation,
    required this.cardControllerAnimation,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    return Expanded(
      child: FadeTransition(
        opacity: fadeAnimation,
        child: SlideTransition(
          position: slideAnimation,
          child: ScaleTransition(
            scale: scaleAnimation,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              decoration: BoxDecoration(
                gradient: isDark
                    ? const LinearGradient(
                    colors: [Color(0xFF431D60), Color(0xFF441D63)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight)
                    : null,
                color: isDark ? null : const Color(0xFFEBEBF4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.teal.withOpacity(isDark ? 1.0 : 1.0), width: isDark ? 1.8 : 2.0),
                boxShadow: isDark
                    ? [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))]
                    : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: cardControllerAnimation,
                    builder: (_, __) => Text(
                      '${(fadeAnimation.value * value).round()}',
                      style: TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF43185A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(label, textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 10,
                          color: isDark ? Colors.white : c.textSecondary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
