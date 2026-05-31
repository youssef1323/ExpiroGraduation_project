import 'package:flutter/material.dart';
import 'package:expiro_project/theme/app_colors.dart';
import 'package:expiro_project/theme/app_strings.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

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
                    Text(s.contactUs,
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
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                              colors: [AppColors.purple, AppColors.teal],
                              begin: Alignment.topLeft, end: Alignment.bottomRight),
                          boxShadow: [BoxShadow(
                              color: AppColors.teal.withOpacity(0.3), blurRadius: 20, spreadRadius: 4)],
                        ),
                        child: const Icon(Icons.support_agent_rounded, color: Colors.white, size: 42),
                      ),
                      const SizedBox(height: 16),
                      Text(s.hereToHelp,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
                      const SizedBox(height: 6),
                      Text(s.reachOut, textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: c.textSecondary)),
                      const SizedBox(height: 28),
                      _ContactTile(c: c, isDark: isDark,
                          faIcon: FontAwesomeIcons.facebookF, color: const Color(0xFF1877F2),
                          title: 'Facebook', subtitle: 'expiroservice',
                          url: 'https://www.facebook.com/expiroservice'),
                      const SizedBox(height: 12),
                      _ContactTile(c: c, isDark: isDark,
                          faIcon: FontAwesomeIcons.instagram, color: const Color(0xFFE1306C),
                          title: 'Instagram', subtitle: '@expiro_service',
                          url: 'https://www.instagram.com/expiro_service?igsh=bmI5dWJ3eG1qN3hh'),
                      const SizedBox(height: 12),
                      _ContactTile(c: c, isDark: isDark,
                          faIcon: FontAwesomeIcons.whatsapp, color: const Color(0xFF25D366),
                          title: 'WhatsApp', subtitle: s.hereToHelp,
                          url: 'https://api.whatsapp.com/send/?phone=201032976548&text&type=phone_number&app_absent=0&wame_ctl=1'),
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

class _ContactTile extends StatelessWidget {
  final AppColors c;
  final bool isDark;
  final IconData faIcon;
  final Color color;
  final String title, subtitle, url;
  const _ContactTile({required this.c, required this.isDark, required this.faIcon,
    required this.color, required this.title, required this.subtitle, required this.url});

  Future<void> _launch() async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _launch,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A1848) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(isDark ? 0.6 : 0.45)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.05), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
              child: Center(child: FaIcon(faIcon, color: color, size: 22)),
            ),
            const SizedBox(width: 14),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary)),
              Text(subtitle, style: TextStyle(fontSize: 13, color: c.textSecondary)),
            ]),
            const Spacer(),
            Icon(Icons.chevron_right, color: color.withOpacity(0.7), size: 20),
          ],
        ),
      ),
    );
  }
}
