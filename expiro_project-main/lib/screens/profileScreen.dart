import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/items.dart';
import '../service/prefs_keys.dart';
import '../state/items_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_strings.dart';
import '../widgets/social_auth_sheets.dart';
import '../service/local_auth_service.dart';
import 'login_screen.dart';
import 'settingScreen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with TickerProviderStateMixin {

  String  _userName       = '';
  String  _userEmail      = '';
  String? _avatarPath;
  bool    _loadingProfile = true;
  bool    _googleLinked   = false;
  bool    _facebookLinked = false;
  bool    _appleLinked    = false;

  final ImagePicker _picker = ImagePicker();

  late AnimationController _headerCtrl;
  late AnimationController _avatarCtrl;
  late AnimationController _statsCtrl;
  late AnimationController _listCtrl;
  late AnimationController _settingsCtrl;

  late Animation<double> _headerFade;
  late Animation<Offset>  _headerSlide;
  late Animation<double> _avatarScale;
  late Animation<double> _avatarFade;
  late List<Animation<double>> _statFades;
  late List<Animation<double>> _statScales;
  late List<Animation<Offset>>  _statSlides;
  late Animation<double> _listFade;
  late Animation<double> _settingsFade;
  late Animation<Offset>  _settingsSlide;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadProfile();
  }

  void _setupAnimations() {
    _headerCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _headerFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut));
    _headerSlide = Tween<Offset>(begin: const Offset(0, -0.4), end: Offset.zero)
        .animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOutCubic));

    _avatarCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _avatarScale = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _avatarCtrl, curve: Curves.elasticOut));
    _avatarFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _avatarCtrl, curve: const Interval(0.0, 0.4, curve: Curves.easeOut)));

    _statsCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _statFades  = [];
    _statScales = [];
    _statSlides = [];
    for (int i = 0; i < 2; i++) {
      final s = i * 0.3, e = (s + 0.6).clamp(0.0, 1.0);
      _statFades.add(Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _statsCtrl, curve: Interval(s, e, curve: Curves.easeOut))));
      _statScales.add(Tween<double>(begin: 0.82, end: 1.0).animate(CurvedAnimation(parent: _statsCtrl, curve: Interval(s, e, curve: Curves.easeOutBack))));
      _statSlides.add(Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(CurvedAnimation(parent: _statsCtrl, curve: Interval(s, e, curve: Curves.easeOutCubic))));
    }

    _listCtrl      = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _listFade      = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _listCtrl, curve: Curves.easeOut));
    _settingsCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _settingsFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _settingsCtrl, curve: Curves.easeOut));
    _settingsSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _settingsCtrl, curve: Curves.easeOutCubic));
  }

  Future<void> _loadProfile() async {
    final prefs  = await SharedPreferences.getInstance();
    final userId = prefs.getString(PrefsKeys.currentUserId) ?? '';
    final google = await LocalAuthService.instance.isProviderLinked(email: userId, provider: 'google');
    final facebook = await LocalAuthService.instance.isProviderLinked(email: userId, provider: 'facebook');
    final apple = await LocalAuthService.instance.isProviderLinked(email: userId, provider: 'apple');
    setState(() {
      _userName       = prefs.getString(PrefsKeys.profileName(userId))  ?? 'Your Name';
      _userEmail      = prefs.getString(PrefsKeys.profileEmail(userId)) ?? 'your@email.com';
      _avatarPath     = prefs.getString('u_${userId}_profile_avatar');
      _googleLinked   = google;
      _facebookLinked = facebook;
      _appleLinked    = apple;
      _loadingProfile = false;
    });
    _playSequence();
  }

  Future<void> _playSequence() async {
    await _headerCtrl.forward();
    _avatarCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _statsCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 250));
    _listCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 150));
    _settingsCtrl.forward();
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _avatarCtrl.dispose();
    _statsCtrl.dispose();
    _listCtrl.dispose();
    _settingsCtrl.dispose();
    super.dispose();
  }

  // ── Photo picker ──────────────────────────────────────────────────────────
  void _showImageSourceSheet() {
    final c      = AppColors.of(context);
    final s      = AppStrings.of(context);
    final isDark = c.isDark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1040) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: AppColors.teal.withOpacity(0.4)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: c.divider, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Text(s.profilePhoto,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
            const SizedBox(height: 6),
            Text(s.choosePhoto,
                style: TextStyle(fontSize: 13, color: c.textSecondary)),
            const SizedBox(height: 24),
            _SourceTile(
              c: c, isDark: isDark,
              icon: Icons.camera_alt_outlined, color: AppColors.teal,
              label: s.takePhoto, subtitle: s.useCamera,
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
            ),
            const SizedBox(height: 12),
            _SourceTile(
              c: c, isDark: isDark,
              icon: Icons.photo_library_outlined, color: AppColors.purple,
              label: s.chooseGallery, subtitle: s.browsePhotos,
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
            ),
            if (_avatarPath != null) ...[
              const SizedBox(height: 12),
              _SourceTile(
                c: c, isDark: isDark,
                icon: Icons.delete_outline_rounded, color: AppColors.red,
                label: s.removePhoto, subtitle: s.useDefault,
                onTap: () { Navigator.pop(context); _removeImage(); },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final s = AppStrings.of(context);
    try {
      final XFile? file = await _picker.pickImage(
        source: source, imageQuality: 80, maxWidth: 512, maxHeight: 512,
      );
      if (file == null) return;
      final prefs  = await SharedPreferences.getInstance();
      final userId = prefs.getString(PrefsKeys.currentUserId) ?? '';
      await prefs.setString('u_${userId}_profile_avatar', file.path);
      setState(() => _avatarPath = file.path);
      _avatarCtrl.reset();
      _avatarCtrl.forward();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${s.imgError}: $e'),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  Future<void> _removeImage() async {
    final prefs  = await SharedPreferences.getInstance();
    final userId = prefs.getString(PrefsKeys.currentUserId) ?? '';
    await prefs.remove('u_${userId}_profile_avatar');
    setState(() => _avatarPath = null);
    _avatarCtrl.reset();
    _avatarCtrl.forward();
  }

  void _openEditProfile() {
    final nameCtrl  = TextEditingController(text: _userName);
    final emailCtrl = TextEditingController(text: _userEmail);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditProfileSheet(
        nameController:  nameCtrl,
        emailController: emailCtrl,
        onSave: (name, email) async {
          final prefs  = await SharedPreferences.getInstance();
          final userId = prefs.getString(PrefsKeys.currentUserId) ?? '';
          await prefs.setString(PrefsKeys.profileName(userId),  name);
          await prefs.setString(PrefsKeys.profileEmail(userId), email);
          setState(() { _userName = name; _userEmail = email; });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c     = AppColors.of(context);
    final s     = AppStrings.of(context);
    final store = ItemsScope.of(context);

    if (_loadingProfile) {
      return Scaffold(
        backgroundColor: c.scaffold,
        body: Center(child: CircularProgressIndicator(color: AppColors.teal)),
      );
    }

    final totalItems   = store.totalCount;
    final expiringSoon = store.soonCount;
    final soonItems    = store.items
        .where((i) => i.status == ItemStatus.soon || i.status == ItemStatus.expired)
        .toList()
      ..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
    final displayItems = soonItems.take(5).toList();

    return Scaffold(
      backgroundColor: c.scaffold,
      body: SingleChildScrollView(
        child: Column(
          children: [
            FadeTransition(
              opacity: _headerFade,
              child: SlideTransition(position: _headerSlide, child: _buildHeader(c, s)),
            ),
            FadeTransition(
              opacity: _avatarFade,
              child: ScaleTransition(scale: _avatarScale, child: _buildUserInfo(c, s)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _animatedStatCard(c, s, index: 0, value: totalItems,   label: s.allItems,     icon: Icons.notifications_outlined, color: AppColors.red),
                  const SizedBox(width: 7),
                  _animatedStatCard(c, s, index: 1, value: expiringSoon, label: s.expiringSoon, icon: Icons.warning_amber_rounded,  color: AppColors.red),
                ],
              ),
            ),
            FadeTransition(opacity: _listFade,     child: _buildExpiringSoonSection(c, s, displayItems)),
            FadeTransition(opacity: _listFade,     child: _buildLinkedAccountsSection(c, s)),
            FadeTransition(opacity: _settingsFade, child: SlideTransition(position: _settingsSlide, child: _buildSettingsSection(c, s, store))),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppColors c, AppStrings s) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: c.card, shape: BoxShape.circle,
                  border: Border.all(color: AppColors.teal.withOpacity(c.isDark ? 1.0 : 0.9)),
                ),
                child: Icon(Icons.arrow_back_ios_new, color: c.textPrimary, size: 16),
              ),
            ),
            Text(s.profile,
                style: TextStyle(color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(width: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfo(AppColors c, AppStrings s) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          GestureDetector(
            onTap: _showImageSourceSheet,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 96, height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: _avatarPath == null
                        ? const LinearGradient(colors: [AppColors.purple, AppColors.teal])
                        : null,
                    border: Border.all(color: AppColors.teal, width: 2.5),
                  ),
                  child: ClipOval(
                    child: _avatarPath != null
                        ? Image.file(File(_avatarPath!), fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _defaultAvatarIcon())
                        : _defaultAvatarIcon(),
                  ),
                ),
                Container(
                  width: 30, height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.teal,
                    border: Border.all(color: c.scaffold, width: 2),
                    boxShadow: [BoxShadow(color: AppColors.teal.withOpacity(0.4), blurRadius: 8, spreadRadius: 1)],
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 15),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(_userName,  style: TextStyle(color: c.textPrimary,   fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(_userEmail, style: TextStyle(color: c.textSecondary, fontSize: 13)),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _openEditProfile,
            icon: const Icon(Icons.edit_outlined, size: 14, color: AppColors.purple),
            label: Text(s.editProfile, style: const TextStyle(color: AppColors.purple, fontSize: 13)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.purple),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultAvatarIcon() =>
      const Center(child: Icon(Icons.person, color: Colors.white, size: 44));

  Widget _animatedStatCard(AppColors c, AppStrings s, {
    required int index, required int value,
    required String label, required IconData icon, required Color color,
  }) {
    return Expanded(
      child: FadeTransition(
        opacity: _statFades[index],
        child: SlideTransition(
          position: _statSlides[index],
          child: ScaleTransition(
            scale: _statScales[index],
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.teal.withOpacity(c.isDark ? 1.0 : 1.0)),
                boxShadow: [BoxShadow(color: c.shadow, blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedBuilder(
                        animation: _statsCtrl,
                        builder: (_, __) => Text(
                          '${(_statFades[index].value * value).round()}',
                          style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(label, style: TextStyle(color: c.textSecondary, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpiringSoonSection(AppColors c, AppStrings s, List<Item> items) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time_filled, color: AppColors.red, size: 18),
              const SizedBox(width: 5),
              Text(s.expiringSoon,
                  style: TextStyle(color: c.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text(s.seeAll, style: const TextStyle(color: AppColors.purple, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.teal.withOpacity(c.isDark ? 1.0 : 0.9)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: AppColors.teal, size: 20),
                  const SizedBox(width: 12),
                  Text(s.allFresh, style: TextStyle(color: c.textSecondary, fontSize: 14)),
                ],
              ),
            )
          else
            ...items.asMap().entries.map((e) => _buildItemTile(c, s, e.value, e.key)),
        ],
      ),
    );
  }

  Widget _buildItemTile(AppColors c, AppStrings s, Item item, int index) {
    final days = item.daysLeft;
    final Color urgencyColor = days < 0 ? AppColors.red
        : days <= 2 ? AppColors.red
        : days <= 5 ? AppColors.orange
        : AppColors.teal;

    final String daysLabel = days < 0  ? s.expiredLabel
        : days == 0 ? s.today
        : days == 1 ? s.oneDayLeft
        : s.daysLeft(days);

    return TweenAnimationBuilder<double>(
      key: ValueKey(item.id),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 60).clamp(0, 300)),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) =>
          Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: child)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: urgencyColor.withOpacity(0.35)),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: urgencyColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.type.icon, color: urgencyColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
                  Text(s.typeLabelFromType(item.type),
                      style: TextStyle(color: c.textSecondary, fontSize: 11)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: urgencyColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(daysLabel,
                  style: TextStyle(color: urgencyColor, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(AppColors c, AppStrings s, ItemsStore store) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: _LogoutDialog(
          c: c, s: s,
          onConfirm: () async {
            Navigator.pop(context);
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool(PrefsKeys.isLoggedIn, false);
            await prefs.remove(PrefsKeys.currentUserId);
            if (context.mounted) store.clearInMemory();
            if (context.mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            }
          },
          onCancel: () => Navigator.pop(context),
        ),
      ),
    );
  }

  Widget _buildSettingsSection(AppColors c, AppStrings s, ItemsStore store) {
    final tiles = [
      {'icon': Icons.notifications_outlined, 'label': s.notifSettings,  'color': AppColors.purple},
      {'icon': Icons.palette_outlined,        'label': s.appearanceTile, 'color': AppColors.teal},
      {'icon': Icons.backup_outlined,         'label': s.backupRestore,  'color': AppColors.orange},
      {'icon': Icons.logout,                  'label': s.logout,         'color': AppColors.red},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.settings,
              style: TextStyle(color: c.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: c.isDark ? const Color(0xFF1C1040) : const Color(0xFFF0EDF8),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.teal.withOpacity(c.isDark ? 1.0 : 1.0)),
              boxShadow: [BoxShadow(color: c.shadow, blurRadius: 6, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: List.generate(tiles.length, (i) {
                final isLast  = i == tiles.length - 1;
                final color   = tiles[i]['color'] as Color;
                final label   = tiles[i]['label'] as String;
                return Column(
                  children: [
                    _SettingsTileAnimated(
                      c: c,
                      icon:  tiles[i]['icon'] as IconData,
                      label: label,
                      color: color,
                      isLogout: label == s.logout,
                      onTap: () {
                        if (label == s.logout) {
                          _showLogoutDialog(c, s, store);
                        } else {
                          Navigator.push(context,
                            MaterialPageRoute(builder: (_) => SettingsScreen(
                              items: store.items,
                              onClearAll: () => store.clearAll(),
                            )),
                          );
                        }
                      },
                    ),
                    if (!isLast) Divider(height: 1, color: c.divider, indent: 60),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkedAccountsSection(AppColors c, AppStrings s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.linkedAccountsTitle,
              style: TextStyle(color: c.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: c.isDark ? const Color(0xFF1C1040) : const Color(0xFFF0EDF8),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.teal.withOpacity(c.isDark ? 1.0 : 1.0)),
              boxShadow: [BoxShadow(color: c.shadow, blurRadius: 6, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                _buildLinkedAccountTile(
                  c: c,
                  s: s,
                  icon: Icons.g_mobiledata,
                  providerName: 'Google',
                  isLinked: _googleLinked,
                  onLink: () => _linkSocialProvider('google'),
                ),
                Divider(height: 1, color: c.divider, indent: 60),
                _buildLinkedAccountTile(
                  c: c,
                  s: s,
                  icon: Icons.facebook,
                  providerName: 'Facebook',
                  isLinked: _facebookLinked,
                  onLink: () => _linkSocialProvider('facebook'),
                ),
                Divider(height: 1, color: c.divider, indent: 60),
                _buildLinkedAccountTile(
                  c: c,
                  s: s,
                  icon: Icons.apple,
                  providerName: 'Apple',
                  isLinked: _appleLinked,
                  onLink: () => _linkSocialProvider('apple'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkedAccountTile({
    required AppColors c,
    required AppStrings s,
    required IconData icon,
    required String providerName,
    required bool isLinked,
    required VoidCallback onLink,
  }) {
    return ListTile(
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: isLinked ? Colors.green.withOpacity(0.12) : AppColors.purple.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: isLinked ? Colors.green : AppColors.purple, size: 20),
      ),
      title: Text(providerName, style: TextStyle(color: c.textPrimary, fontSize: 14)),
      trailing: isLinked
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                s.alreadyLinked,
                style: const TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            )
          : OutlinedButton(
              onPressed: onLink,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.purple),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              ),
              child: Text(
                s.linkAccountBtn,
                style: const TextStyle(color: AppColors.purple, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
    );
  }

  Future<void> _linkSocialProvider(String provider) async {
    final s = AppStrings.of(context);
    // Use the custom loading overlay from SocialAuthSheets
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1430),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.teal.withOpacity(0.5), width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: AppColors.teal),
                const SizedBox(height: 20),
                Text(
                  s.authenticatingSocial,
                  style: const TextStyle(color: Colors.white, fontSize: 15, decoration: TextDecoration.none),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await Future.delayed(const Duration(seconds: 1));
    await LocalAuthService.instance.linkProvider(email: _userEmail, provider: provider);
    if (mounted) {
      Navigator.pop(context); // Dismiss loader
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(s.accountLinkedSuccess),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      _loadProfile(); // Reload UI
    }
  }
}

// ── Source tile ───────────────────────────────────────────────────────────────
class _SourceTile extends StatefulWidget {
  final AppColors c;
  final bool isDark;
  final IconData icon;
  final Color color;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  const _SourceTile({required this.c, required this.isDark, required this.icon,
    required this.color, required this.label, required this.subtitle, required this.onTap});
  @override
  State<_SourceTile> createState() => _SourceTileState();
}

class _SourceTileState extends State<_SourceTile> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;
  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 90));
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: widget.isDark ? const Color(0xFF2A1848) : const Color(0xFFF5F2FF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: widget.color.withOpacity(widget.isDark ? 0.5 : 0.4)),
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: widget.color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                child: Icon(widget.icon, color: widget.color, size: 22),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.label,    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: widget.c.textPrimary)),
                  Text(widget.subtitle, style: TextStyle(fontSize: 12, color: widget.c.textSecondary)),
                ],
              ),
              const Spacer(),
              Icon(Icons.chevron_right, color: widget.c.textSecondary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Settings tile ─────────────────────────────────────────────────────────────
class _SettingsTileAnimated extends StatefulWidget {
  final AppColors c;
  final IconData icon;
  final String label;
  final Color color;
  final bool isLogout;
  final VoidCallback onTap;
  const _SettingsTileAnimated({required this.c, required this.icon, required this.label,
    required this.color, required this.isLogout, required this.onTap});
  @override
  State<_SettingsTileAnimated> createState() => _SettingsTileAnimatedState();
}

class _SettingsTileAnimatedState extends State<_SettingsTileAnimated>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;
  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.97).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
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
        child: ListTile(
          leading: Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: widget.color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(widget.icon, color: widget.color, size: 18),
          ),
          title: Text(widget.label,
              style: TextStyle(
                color: widget.isLogout ? AppColors.red : widget.c.textPrimary,
                fontSize: 14,
              )),
          trailing: !widget.isLogout
              ? Icon(Icons.chevron_right, color: widget.c.textSecondary, size: 20)
              : null,
        ),
      ),
    );
  }
}

// ── Edit profile sheet ────────────────────────────────────────────────────────
class _EditProfileSheet extends StatefulWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final void Function(String name, String email) onSave;
  const _EditProfileSheet({required this.nameController, required this.emailController, required this.onSave});
  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _sheetCtrl;
  late Animation<double>   _sheetFade;
  late Animation<Offset>   _sheetSlide;
  @override
  void initState() {
    super.initState();
    _sheetCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _sheetFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _sheetCtrl, curve: Curves.easeOut));
    _sheetSlide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _sheetCtrl, curve: Curves.easeOutCubic));
    _sheetCtrl.forward();
  }
  @override
  void dispose() { _sheetCtrl.dispose(); super.dispose(); }

  void _save() {
    final name  = widget.nameController.text.trim();
    final email = widget.emailController.text.trim();
    if (name.isEmpty) return;
    widget.onSave(name, email);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c           = AppColors.of(context);
    final s           = AppStrings.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return FadeTransition(
      opacity: _sheetFade,
      child: SlideTransition(
        position: _sheetSlide,
        child: Container(
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.teal.withOpacity(c.isDark ? 1.0 : 1.0)),
          ),
          padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: c.divider, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.editProfile,
                      style: TextStyle(color: c.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(width: 28, height: 28,
                        decoration: BoxDecoration(color: c.cardAlt, shape: BoxShape.circle),
                        child: Icon(Icons.close, size: 14, color: c.textSecondary)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(s.name,  style: TextStyle(color: c.textSecondary, fontSize: 12)),
              const SizedBox(height: 6),
              _buildField(c, widget.nameController,  s.nameHint,  Icons.person_outline),
              const SizedBox(height: 16),
              Text(s.email, style: TextStyle(color: c.textSecondary, fontSize: 12)),
              const SizedBox(height: 6),
              _buildField(c, widget.emailController, s.emailHint, Icons.email_outlined,
                  inputType: TextInputType.emailAddress),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Text(s.saveChanges,
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(AppColors c, TextEditingController ctrl, String hint, IconData icon,
      {TextInputType inputType = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: c.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.teal.withOpacity(c.isDark ? 1.0 : 1.0)),
      ),
      child: TextField(
        controller: ctrl, keyboardType: inputType,
        style: TextStyle(color: c.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint, hintStyle: TextStyle(color: c.textHint, fontSize: 14),
          prefixIcon: Icon(icon, color: c.textSecondary, size: 18),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

// ── Logout dialog ─────────────────────────────────────────────────────────────
class _LogoutDialog extends StatefulWidget {
  final AppColors c;
  final AppStrings s;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  const _LogoutDialog({required this.c, required this.s, required this.onConfirm, required this.onCancel});
  @override
  State<_LogoutDialog> createState() => _LogoutDialogState();
}

class _LogoutDialogState extends State<_LogoutDialog> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _fade;
  late Animation<double>   _scale;
  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
    _fade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward();
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final c      = widget.c;
    final s      = widget.s;
    final isDark = c.isDark;

    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1C1040) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.red.withOpacity(0.4), width: 1.5),
            boxShadow: [BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.5 : 0.15),
                blurRadius: 30, spreadRadius: 2, offset: const Offset(0, 8))],
          ),
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68, height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.red.withOpacity(0.1),
                  border: Border.all(color: AppColors.red.withOpacity(0.3), width: 1.5),
                ),
                child: const Icon(Icons.logout_rounded, color: AppColors.red, size: 32),
              ),
              const SizedBox(height: 20),
              Text(s.logoutQ,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: c.textPrimary)),
              const SizedBox(height: 10),
              Text(s.logoutMsg, textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: c.textSecondary, height: 1.5)),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onCancel,
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.07) : const Color(0xFFF0EDF8),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.teal.withOpacity(0.4)),
                        ),
                        child: Center(child: Text(s.cancel,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.textPrimary))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onConfirm,
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFB71C1C), AppColors.red],
                            begin: Alignment.centerLeft, end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: AppColors.red.withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 4))],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.logout_rounded, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Text(s.logout,
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}