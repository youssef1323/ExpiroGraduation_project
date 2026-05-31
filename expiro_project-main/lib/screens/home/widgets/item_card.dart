import 'package:flutter/material.dart';
import 'package:expiro_project/theme/app_colors.dart';
import 'package:expiro_project/theme/app_strings.dart';
import 'package:expiro_project/state/items_store.dart';
import 'package:expiro_project/models/items.dart';

class ItemCard extends StatelessWidget {
  final Item item;
  final int index;
  final String searchQuery;
  final void Function(Item) onEdit;
  final void Function(Item) onDelete;

  const ItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.searchQuery,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c        = AppColors.of(context);
    final s        = AppStrings.of(context);
    final isDark   = c.isDark;
    final daysText = item.daysLeft < 0
        ? s.daysAgo(-item.daysLeft)
        : item.daysLeft == 0
        ? s.expiresToday
        : s.expiresIn(item.daysLeft);

    return TweenAnimationBuilder<double>(
      key: ValueKey(item.id),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + (index * 50).clamp(0, 350)),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) =>
          Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 28 * (1 - v)), child: child)),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Dismissible(
          key: ValueKey('dismiss_${item.id}'),
          direction: DismissDirection.horizontal,
          // ── Swipe RIGHT → Favorite ─────────────────────────────────────
          background: Container(
            decoration: BoxDecoration(
              color: item.isFavorite ? const Color(0xFF5C8A3C) : const Color(0xFFFFB300),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 26),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: Colors.white, size: 30),
                const SizedBox(height: 4),
                Text(item.isFavorite ? s.removeFav : s.favorite,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          // ── Swipe LEFT → Delete ────────────────────────────────────────
          secondaryBackground: Container(
            decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 26),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.delete_rounded, color: Colors.white, size: 30),
                const SizedBox(height: 4),
                Text(s.delete,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.startToEnd) {
              ItemsScope.read(context).toggleFavorite(item.id);
              final isNowFav = !item.isFavorite;
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(SnackBar(
                  content: Row(children: [
                    Icon(
                      isNowFav ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isNowFav ? const Color(0xFFFFB300) : Colors.white54,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(isNowFav ? s.addedFav(item.name) : s.removedFav(item.name),
                        style: const TextStyle(fontSize: 13)),
                  ]),
                  backgroundColor: const Color(0xFF0A0A14),
                  behavior: SnackBarBehavior.floating,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: AppColors.teal.withOpacity(0.4)),
                  ),
                  duration: const Duration(seconds: 2),
                ));
              return false;
            } else {
              onDelete(item);
              return false;
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF281C30) : const Color(0xFFEAEAF2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: AppColors.teal.withOpacity(isDark ? 1.0 : 1.0),
                  width: isDark ? 1.8 : 2.0),
              boxShadow: [BoxShadow(
                  color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.05),
                  blurRadius: 6, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                // ── Main row ──────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: item.statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.type.icon, color: item.statusColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHighlightedName(c, item.name),
                            const SizedBox(height: 2),
                            Text(s.typeLabelFromType(item.type),
                                style: TextStyle(color: c.textSecondary, fontSize: 12)),
                            const SizedBox(height: 2),
                            Text(daysText,
                                style: TextStyle(
                                    color: item.statusColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                      if (item.isFavorite) ...[
                        const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 18),
                        const SizedBox(width: 6),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: item.statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(s.statusLabelStr(item.status),
                            style: TextStyle(
                                color: item.statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),

                // ── Bottom row ────────────────────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black.withOpacity(0.15) : const Color(0xFFE8E5F5),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(13)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  child: Row(
                    children: [
                      Icon(Icons.layers_outlined, size: 14, color: c.textSecondary),
                      const SizedBox(width: 5),
                      Text(s.qty, style: TextStyle(color: c.textSecondary, fontSize: 13)),
                      const SizedBox(width: 8),
                      _QtyBtn(
                        icon: Icons.remove,
                        onTap: () => ItemsScope.read(context).updateQuantity(item.id, -1),
                        isDark: isDark,
                        color: c.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: Text(
                          '${item.quantity}',
                          key: ValueKey(item.quantity),
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _QtyBtn(
                        icon: Icons.add,
                        onTap: () => ItemsScope.read(context).updateQuantity(item.id, 1),
                        isDark: isDark,
                        color: const Color(0xFF332A3A),
                        filled: true,
                      ),
                      const Spacer(),
                      _FavBtn(
                        isFavorite: item.isFavorite,
                        onTap: () => ItemsScope.read(context).toggleFavorite(item.id),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => onEdit(item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.purple.withOpacity(isDark ? 0.15 : 0.10),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.purple.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.edit_outlined, size: 15, color: Color(0xFF2E9B9B)),
                              const SizedBox(width: 5),
                              Text(s.edit,
                                  style: const TextStyle(
                                      color: Color(0xFF2E9A9A),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedName(AppColors c, String name) {
    if (searchQuery.isEmpty) {
      return Text(name,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: c.textPrimary));
    }
    final lowerName  = name.toLowerCase();
    final lowerQuery = searchQuery.toLowerCase();
    final matchIdx   = lowerName.indexOf(lowerQuery);
    if (matchIdx == -1) {
      return Text(name,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: c.textPrimary));
    }
    return RichText(
      text: TextSpan(
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: c.textPrimary),
        children: [
          if (matchIdx > 0) TextSpan(text: name.substring(0, matchIdx)),
          TextSpan(
            text: name.substring(matchIdx, matchIdx + searchQuery.length),
            style: const TextStyle(
                backgroundColor: Color(0x306C63FF),
                color: AppColors.purple,
                fontWeight: FontWeight.bold),
          ),
          if (matchIdx + searchQuery.length < name.length)
            TextSpan(text: name.substring(matchIdx + searchQuery.length)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  QtyBtn + FavBtn
// ─────────────────────────────────────────────────────────────────────────────
class _QtyBtn extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;
  final Color color;
  final bool filled;
  const _QtyBtn({required this.icon, required this.onTap, required this.isDark, required this.color, this.filled = false});
  @override
  State<_QtyBtn> createState() => _QtyBtnState();
}

class _QtyBtnState extends State<_QtyBtn> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 80));
    _scale = Tween<double>(begin: 1.0, end: 0.85).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) => _ctrl.forward(),
      onTapUp:     (_) { _ctrl.reverse(); widget.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: 29, height: 29,
          decoration: BoxDecoration(
            color: widget.filled
                ? widget.color
                : (widget.isDark ? Colors.white.withOpacity(0.08) : widget.color.withOpacity(0.10)),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: widget.color.withOpacity(widget.filled ? 0 : 0.4), width: 1),
          ),
          child: Icon(widget.icon, size: 16, color: widget.filled ? Colors.white : widget.color),
        ),
      ),
    );
  }
}

class _FavBtn extends StatefulWidget {
  final bool isFavorite;
  final VoidCallback onTap;
  const _FavBtn({required this.isFavorite, required this.onTap});
  @override
  State<_FavBtn> createState() => _FavBtnState();
}

class _FavBtnState extends State<_FavBtn> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0),  weight: 50),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  void _handleTap() { _ctrl.forward(from: 0); widget.onTap(); }
  @override
  Widget build(BuildContext context) {
    final isFav = widget.isFavorite;
    return GestureDetector(
      onTap: _handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 34, height: 34,
          decoration: BoxDecoration(
            color: isFav ? const Color(0xFFFFB300).withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: isFav ? const Color(0xFFFFB300).withOpacity(0.6) : Colors.grey.withOpacity(0.3),
              width: 1.2,
            ),
          ),
          child: Icon(
            isFav ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 18,
            color: isFav ? const Color(0xFFFFB300) : Colors.grey,
          ),
        ),
      ),
    );
  }
}
