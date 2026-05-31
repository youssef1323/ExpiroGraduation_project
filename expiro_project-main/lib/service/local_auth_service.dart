import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'prefs_keys.dart';

/// Local authentication service — hashes passwords with SHA-256 + random salt
/// and stores them in SharedPreferences.
///
/// This provides real per-account credential verification without a backend.
class LocalAuthService {
  LocalAuthService._();
  static final LocalAuthService instance = LocalAuthService._();

  // ── Register ───────────────────────────────────────────────────────────────

  /// Registers a new user locally.
  ///
  /// Returns `null` on success, or an error key string on failure:
  ///  • `'email_exists'` — the email is already registered.
  Future<String?> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Check if already registered
    if (prefs.getBool(PrefsKeys.isRegistered(email)) == true) {
      return 'email_exists';
    }

    // Generate a random salt and hash the password
    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);

    // Persist credentials
    await prefs.setString(PrefsKeys.passwordHash(email), hash);
    await prefs.setString(PrefsKeys.passwordSalt(email), salt);
    await prefs.setBool(PrefsKeys.isRegistered(email), true);

    // Persist profile info
    await prefs.setString(PrefsKeys.profileName(email), name);
    await prefs.setString(PrefsKeys.profileEmail(email), email);

    // Mark as logged-in
    await prefs.setString(PrefsKeys.currentUserId, email);
    await prefs.setBool(PrefsKeys.isLoggedIn, true);

    return null; // success
  }

  // ── Login ──────────────────────────────────────────────────────────────────

  /// Logs in an existing user.
  ///
  /// Returns `null` on success, or an error key string on failure:
  ///  • `'not_registered'` — no account with this email.
  ///  • `'wrong_password'` — password doesn't match.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Check if the account exists
    if (prefs.getBool(PrefsKeys.isRegistered(email)) != true) {
      return 'not_registered';
    }

    // Compare hashes
    final storedHash = prefs.getString(PrefsKeys.passwordHash(email)) ?? '';
    final storedSalt = prefs.getString(PrefsKeys.passwordSalt(email)) ?? '';
    final inputHash  = _hashPassword(password, storedSalt);

    if (inputHash != storedHash) {
      return 'wrong_password';
    }

    // Mark as logged-in
    await prefs.setString(PrefsKeys.currentUserId, email);
    await prefs.setBool(PrefsKeys.isLoggedIn, true);

    // Ensure profile email is stored
    await prefs.setString(PrefsKeys.profileEmail(email), email);
    final existingName = prefs.getString(PrefsKeys.profileName(email)) ?? '';
    if (existingName.isEmpty || existingName == 'Your Name') {
      final namePart = email.contains('@') ? email.split('@')[0] : email;
      await prefs.setString(PrefsKeys.profileName(email), namePart);
    }

    return null; // success
  }

  // ── Social Auth & Reset Password ──────────────────────────────────────────

  /// Simulates a social login (Google, Facebook, Apple).
  /// Registers the account if not already exists, and logs the user in.
  Future<String?> socialLogin({
    required String email,
    required String name,
    required String provider,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Mark provider as linked for this email
    await prefs.setBool('u_${email}_provider_$provider', true);
    await prefs.setBool(PrefsKeys.isRegistered(email), true);

    // Save profile if empty
    final existingName = prefs.getString(PrefsKeys.profileName(email)) ?? '';
    if (existingName.isEmpty || existingName == 'Your Name') {
      await prefs.setString(PrefsKeys.profileName(email), name);
    }
    await prefs.setString(PrefsKeys.profileEmail(email), email);

    // Mark as logged-in
    await prefs.setString(PrefsKeys.currentUserId, email);
    await prefs.setBool(PrefsKeys.isLoggedIn, true);

    return null; // success
  }

  /// Checks if a social provider is linked to the email.
  Future<bool> isProviderLinked({
    required String email,
    required String provider,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('u_${email}_provider_$provider') == true;
  }

  /// Explicitly links a provider to the logged-in email.
  Future<void> linkProvider({
    required String email,
    required String provider,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('u_${email}_provider_$provider', true);
  }

  /// Checks if an email is registered locally.
  Future<bool> checkEmailExists(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(PrefsKeys.isRegistered(email)) == true;
  }

  /// Resets/updates the password for a registered email.
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final salt = _generateSalt();
    final hash = _hashPassword(newPassword, salt);
    await prefs.setString(PrefsKeys.passwordHash(email), hash);
    await prefs.setString(PrefsKeys.passwordSalt(email), salt);
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// SHA-256 hash of `password + salt`.
  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$password\$$salt');
    return sha256.convert(bytes).toString();
  }

  /// Generates a 32-character random hex salt.
  String _generateSalt() {
    final random = Random.secure();
    final values = List<int>.generate(16, (_) => random.nextInt(256));
    return values.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}

