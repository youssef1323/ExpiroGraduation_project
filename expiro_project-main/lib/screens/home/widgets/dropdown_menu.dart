import 'package:flutter/material.dart';
import 'package:expiro_project/theme/app_colors.dart';
import 'package:expiro_project/theme/app_strings.dart';
import 'package:expiro_project/screens/profileScreen.dart';
import '../pages/contact_us_screen.dart';
import '../pages/about_us_screen.dart';

class HomeDropdownMenu extends StatefulWidget {
  const HomeDropdownMenu({super.key});

  @override
  State<HomeDropdownMenu> createState() => _HomeDropdownMenuState();
}

class _HomeDropdownMenuState extends State<HomeDropdownMenu> {
  final GlobalKey _menuBtnKey = GlobalKey();

  void _showDropdownMenu(AppColors c) {
    final s      = AppStrings.of(context);
    final isDark = c.isDark;
    final RenderBox btn     = _menuBtnKey.currentContext!.findRenderObject() as RenderBox;
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final Offset btnOffset  = btn.localToGlobal(Offset.zero, ancestor: overlay);

    showMenu<String>(
      context: context,
      color: Colors.transparent,
      elevation: 0,
      position: RelativeRect.fromLTRB(
        btnOffset.dx - 150,
        btnOffset.dy + btn.size.height + 6,
        overlay.size.width - btnOffset.dx - btn.size.width,
        0,
      ),
      items: [
        PopupMenuItem<String>(
          value: '__custom__',
          enabled: false,
          padding: EdgeInsets.zero,
          child: _DropdownCard(
            c: c, isDark: isDark,
            items: [
              _DropdownItem(
                icon: Icons.person_outline_rounded,
                label: s.profile,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
                },
              ),
              _DropdownItem(
                icon: Icons.email_outlined,
                label: s.contactUs,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactUsScreen()));
                },
              ),
              _DropdownItem(
                icon: Icons.info_outline_rounded,
                label: s.aboutUs,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutUsScreen()));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    return GestureDetector(
      key: _menuBtnKey,
      onTap: () => _showDropdownMenu(c),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF3D1F60) : const Color(0xFFEAE7F5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.teal.withOpacity(isDark ? 0.8 : 0.6), width: 1.4),
          boxShadow: [BoxShadow(color: AppColors.teal.withOpacity(0.12), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Icon(Icons.menu_outlined, color: isDark ? Colors.white : c.textPrimary, size: 22),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Dropdown helpers
// ─────────────────────────────────────────────────────────────────────────────
class _DropdownItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _DropdownItem({required this.icon, required this.label, required this.onTap});
}

class _DropdownCard extends StatelessWidget {
  final AppColors c;
  final bool isDark;
  final List<_DropdownItem> items;
  const _DropdownCard({required this.c, required this.isDark, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A1848) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.teal.withOpacity(isDark ? 0.8 : 0.5), width: 1.4),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.5 : 0.12), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: items.asMap().entries.map((e) {
            final isLast = e.key == items.length - 1;
            return Column(
              children: [
                _DropdownTile(c: c, isDark: isDark, item: e.value),
                if (!isLast)
                  Divider(height: 1, indent: 16, endIndent: 16,
                      color: AppColors.teal.withOpacity(isDark ? 0.25 : 0.2)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _DropdownTile extends StatefulWidget {
  final AppColors c;
  final bool isDark;
  final _DropdownItem item;
  const _DropdownTile({required this.c, required this.isDark, required this.item});
  @override
  State<_DropdownTile> createState() => _DropdownTileState();
}

class _DropdownTileState extends State<_DropdownTile> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) => setState(() => _pressed = true),
      onTapUp:     (_) { setState(() => _pressed = false); widget.item.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        color: _pressed ? AppColors.teal.withOpacity(0.1) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                  color: AppColors.teal.withOpacity(widget.isDark ? 0.15 : 0.10),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(widget.item.icon, size: 17, color: AppColors.teal),
            ),
            const SizedBox(width: 12),
            Text(widget.item.label,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: widget.c.textPrimary)),
          ],
        ),
      ),
    );
  }
}
