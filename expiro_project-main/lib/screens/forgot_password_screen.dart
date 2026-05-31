import 'dart:math';
import 'package:flutter/material.dart';
import '../service/local_auth_service.dart';
import '../theme/app_strings.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0; // 0: Email, 1: OTP, 2: New Password, 3: Success
  bool _isLoading = false;
  String _email = '';
  String _otpCode = '';

  // Controllers
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  // Animation Controllers
  late AnimationController _fadeCtrl;
  late AnimationController _notificationCtrl;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();

    _notificationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fadeCtrl.dispose();
    _notificationCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    _fadeCtrl.reverse().then((_) {
      if (mounted) {
        setState(() {
          _currentStep++;
        });
        _fadeCtrl.forward();
        if (_currentStep == 1) {
          // Trigger mock push notification for OTP
          _notificationCtrl.forward();
        }
      }
    });
  }

  void _prevStep() {
    if (_currentStep == 0) {
      Navigator.pop(context);
      return;
    }
    _fadeCtrl.reverse().then((_) {
      if (mounted) {
        setState(() {
          _currentStep--;
        });
        _fadeCtrl.forward();
      }
    });
  }

  Future<void> _handleEmailSubmit() async {
    final s = AppStrings.of(context);
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showError(s.errEnterEmail);
      return;
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      _showError(s.errValidEmail);
      return;
    }

    setState(() => _isLoading = true);

    // Check email registration
    final exists = await LocalAuthService.instance.checkEmailExists(email);
    setState(() => _isLoading = false);

    if (!exists) {
      _showError(s.errEmailNotRegistered);
      return;
    }

    _email = email;
    // Generate 4-digit code
    _otpCode = (Random().nextInt(9000) + 1000).toString();
    _nextStep();
  }

  void _handleOtpSubmit() {
    final s = AppStrings.of(context);
    final code = _otpController.text.trim();

    if (code.isEmpty) {
      _showError(s.errInvalidOtp);
      return;
    }

    if (code != _otpCode) {
      _showError(s.errInvalidOtp);
      return;
    }

    // Dismiss mock notification if active
    _notificationCtrl.reverse();
    _nextStep();
  }

  Future<void> _handlePasswordResetSubmit() async {
    final s = AppStrings.of(context);
    final pass = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (pass.isEmpty) {
      _showError(s.errEnterPassword);
      return;
    }
    if (pass.length < 6) {
      _showError(s.errPasswordLen);
      return;
    }
    if (confirm.isEmpty) {
      _showError(s.errEnterConfirm);
      return;
    }
    if (pass != confirm) {
      _showError(s.errPassMatch);
      return;
    }

    setState(() => _isLoading = true);

    // Save/reset password in SharedPreferences
    await LocalAuthService.instance.resetPassword(
      email: _email,
      newPassword: pass,
    );

    setState(() => _isLoading = false);
    _nextStep();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: const Color(0xFFE53935),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF271930), Color(0xFF8C0AE5)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Main content
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: Row(
                      children: [
                        if (_currentStep < 3)
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                            onPressed: _prevStep,
                          )
                        else
                          const SizedBox(width: 48),
                        Expanded(
                          child: Center(
                            child: Text(
                              s.forgotPasswordTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48), // Balancing spacer
                      ],
                    ),
                  ),

                  // Wizard Card
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFF000000),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
                        child: FadeTransition(
                          opacity: _fadeCtrl,
                          child: _buildCurrentStepView(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Mock Push Notification for OTP
              _buildMockOtpNotification(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStepView() {
    switch (_currentStep) {
      case 0:
        return _buildEmailStep();
      case 1:
        return _buildOtpStep();
      case 2:
        return _buildPasswordStep();
      case 3:
      default:
        return _buildSuccessStep();
    }
  }

  // STEP 0: Email Input
  Widget _buildEmailStep() {
    final s = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.forgotPasswordTitle,
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          s.forgotPasswordSub,
          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
        ),
        const SizedBox(height: 36),
        _buildLabel(s.email),
        _buildTextField(
          controller: _emailController,
          hint: s.emailHint,
          icon: Icons.email_outlined,
          inputType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity, height: 55,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleEmailSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8C0AE5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 0,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    s.next,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
            ),
        ),
      ],
    );
  }

  // STEP 1: OTP Input
  Widget _buildOtpStep() {
    final s = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.enterOtpTitle,
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          '${s.enterOtpSub} ($_email)',
          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 36),
        _buildLabel(s.enterOtpTitle),
        _buildTextField(
          controller: _otpController,
          hint: '1234',
          icon: Icons.lock_clock_outlined,
          inputType: TextInputType.number,
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity, height: 55,
          child: ElevatedButton(
            onPressed: _handleOtpSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8C0AE5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 0,
            ),
            child: Text(
              s.verifyCodeBtn,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  // STEP 2: Password Reset Input
  Widget _buildPasswordStep() {
    final s = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.createNewPassTitle,
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          s.createNewPassSub,
          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
        ),
        const SizedBox(height: 36),
        _buildLabel(s.password),
        _buildTextField(
          controller: _passwordController,
          hint: s.passwordHint,
          icon: Icons.lock_outline,
          isPassword: true,
          obscure: _obscurePassword,
          onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
        const SizedBox(height: 20),
        _buildLabel(s.confirmPassword),
        _buildTextField(
          controller: _confirmPasswordController,
          hint: s.confirmPassHint,
          icon: Icons.lock_outline,
          isPassword: true,
          obscure: _obscureConfirm,
          onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity, height: 55,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handlePasswordResetSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8C0AE5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 0,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    s.resetPasswordBtn,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ],
    );
  }

  // STEP 3: Success Step
  Widget _buildSuccessStep() {
    final s = AppStrings.of(context);
    return Column(
      children: [
        const SizedBox(height: 20),
        Container(
          width: 100, height: 100,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.green, width: 2),
          ),
          child: const Center(
            child: Icon(Icons.check, color: Colors.green, size: 54),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          s.resetSuccessTitle,
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          s.resetSuccessSub,
          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 48),
        SizedBox(
          width: double.infinity, height: 55,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8C0AE5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 0,
            ),
            child: Text(
              s.login,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withOpacity(0.7),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool obscure = false,
    VoidCallback? onToggle,
    TextInputType inputType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: inputType,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.35), size: 20),
        suffixIcon: isPassword
            ? GestureDetector(
                onTap: onToggle,
                child: Icon(
                  obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: Colors.white.withOpacity(0.35), size: 20,
                ),
              )
            : null,
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF8C0AE5), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  // Sleek animated system-like notification banner
  Widget _buildMockOtpNotification() {
    final s = AppStrings.of(context);
    final width = MediaQuery.of(context).size.width;

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, -1.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _notificationCtrl,
        curve: Curves.easeOutBack,
      )),
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: width * 0.9,
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1C2C),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.6),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              // Mock Icon
              Container(
                width: 38, height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFF8C0AE5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.security, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 14),
              // Message
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.appName,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, decoration: TextDecoration.none),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${s.otpSentNotification}$_otpCode',
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12, decoration: TextDecoration.none),
                    ),
                  ],
                ),
              ),
              // Clear action
              GestureDetector(
                onTap: () => _notificationCtrl.reverse(),
                child: Icon(Icons.close, color: Colors.white.withOpacity(0.4), size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
