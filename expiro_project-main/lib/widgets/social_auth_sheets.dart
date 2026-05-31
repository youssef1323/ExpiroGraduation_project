import 'dart:async';
import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../service/local_auth_service.dart';
import '../state/items_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_strings.dart';

class SocialAuthSheets {
  SocialAuthSheets._();

  static void _showLoadingOverlay(BuildContext context, String message) {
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
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 15, decoration: TextDecoration.none),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> _completeSocialLogin(
    BuildContext context, {
    required String email,
    required String name,
    required String provider,
  }) async {
    final s = AppStrings.of(context);
    _showLoadingOverlay(context, s.authenticatingSocial);

    // Call LocalAuthService to log in/register
    await LocalAuthService.instance.socialLogin(
      email: email,
      name: name,
      provider: provider,
    );

    // Refresh memory database
    if (context.mounted) {
      final store = ItemsScope.read(context);
      store.clearInMemory();
      await store.load();
    }

    // Dismiss loading dialog
    if (context.mounted) Navigator.pop(context);

    // Navigate to home screen
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }
  }

  static void showGoogleSheet(BuildContext context) {
    final s = AppStrings.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFF130E20),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: AppColors.teal.withOpacity(0.3), width: 1),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44, height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'G',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    s.googleAccountSelect,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildGoogleAccountTile(
              context: context,
              name: 'Yousef Metwally',
              email: 'yousef@gmail.com',
              initials: 'Y',
              avatarColor: const Color(0xFF673AB7),
            ),
            const SizedBox(height: 8),
            _buildGoogleAccountTile(
              context: context,
              name: 'Expiro Demo',
              email: 'expiro.guest@gmail.com',
              initials: 'ED',
              avatarColor: const Color(0xFF009688),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
              title: Text(
                s.useAnotherAccount,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _showCustomEmailDialog(context, 'google');
              },
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildGoogleAccountTile({
    required BuildContext context,
    required String name,
    required String email,
    required String initials,
    required Color avatarColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: avatarColor,
        child: Text(
          initials,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(
        name,
        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        email,
        style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
      ),
      onTap: () {
        Navigator.pop(context);
        _completeSocialLogin(context, email: email, name: name, provider: 'google');
      },
    );
  }

  static void showFacebookSheet(BuildContext context) {
    final s = AppStrings.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFF130E20),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: AppColors.teal.withOpacity(0.3), width: 1),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 44, height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              width: 54, height: 54,
              decoration: const BoxDecoration(
                color: Color(0xFF1877F2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.facebook, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 20),
            const Text(
              'Facebook',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              s.fbPermissionRequest,
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _completeSocialLogin(
                    context,
                    email: 'yousef.fb@facebook.com',
                    name: 'Yousef Metwally',
                    provider: 'facebook',
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1877F2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  '${s.continueAsFb}Yousef',
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity, height: 52,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.white.withOpacity(0.15)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  s.cancel,
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void showAppleSheet(BuildContext context) {
    final s = AppStrings.of(context);
    bool hideEmail = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0F0F1A),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
            ),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 44, height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.apple, color: Colors.white, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Apple ID',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  s.appleIdSignIn,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(s.fullName, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                        subtitle: const Text('Yousef Metwally', style: TextStyle(color: Colors.white, fontSize: 14)),
                      ),
                      Divider(color: Colors.white.withOpacity(0.08), height: 1),
                      ListTile(
                        title: Text(s.email, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                        subtitle: Text(
                          hideEmail ? 'y*******@privaterelay.appleid.com' : 'yousef@icloud.com',
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Hide / Share Email Selector
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => hideEmail = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: !hideEmail ? Colors.white.withOpacity(0.08) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: !hideEmail ? AppColors.teal.withOpacity(0.5) : Colors.white.withOpacity(0.05)),
                          ),
                          child: Center(
                            child: Text(
                              s.shareMyEmail,
                              style: TextStyle(color: !hideEmail ? Colors.white : Colors.white60, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => hideEmail = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: hideEmail ? Colors.white.withOpacity(0.08) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: hideEmail ? AppColors.teal.withOpacity(0.5) : Colors.white.withOpacity(0.05)),
                          ),
                          child: Center(
                            child: Text(
                              s.hideMyEmail,
                              style: TextStyle(color: hideEmail ? Colors.white : Colors.white60, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity, height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showAppleFaceIdScanner(
                        context,
                        email: hideEmail ? 'yousef.relay@privaterelay.appleid.com' : 'yousef@icloud.com',
                        name: 'Yousef Metwally',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: Text(
                      s.continueApple,
                      style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static void _showAppleFaceIdScanner(
    BuildContext context, {
    required String email,
    required String name,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (ctx) => _AppleFaceIdScanner(
        onSuccess: () {
          Navigator.pop(ctx);
          _completeSocialLogin(context, email: email, name: name, provider: 'apple');
        },
      ),
    );
  }

  static void _showCustomEmailDialog(BuildContext context, String provider) {
    final s = AppStrings.of(context);
    final emailController = TextEditingController();
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF130E20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.teal.withOpacity(0.4)),
        ),
        title: Text(
          s.useAnotherAccount,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: s.fullNameHint,
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: s.emailHint,
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel, style: const TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final email = emailController.text.trim();
              if (email.isEmpty || name.isEmpty) return;
              Navigator.pop(ctx);
              _completeSocialLogin(context, email: email, name: name, provider: provider);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
            child: Text(s.login, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _AppleFaceIdScanner extends StatefulWidget {
  final VoidCallback onSuccess;
  const _AppleFaceIdScanner({required this.onSuccess});

  @override
  State<_AppleFaceIdScanner> createState() => _AppleFaceIdScannerState();
}

class _AppleFaceIdScannerState extends State<_AppleFaceIdScanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    Timer(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() {
          _isSuccess = true;
        });
        _controller.stop();
        Timer(const Duration(milliseconds: 800), widget.onSuccess);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isSuccess
                ? Container(
                    key: const ValueKey('success'),
                    width: 90, height: 90,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 54),
                  )
                : RotationTransition(
                    key: const ValueKey('scanner'),
                    turns: _controller,
                    child: Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.teal, width: 3),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.face,
                          color: AppColors.teal,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Face ID',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}
