/// Central registry for all SharedPreferences keys.
class PrefsKeys {
  PrefsKeys._();

  // ── Global ──────────────────────────────────────────────────────────────────
  static const String hasLaunched   = 'has_launched';
  static const String darkMode      = 'dark_mode';
  static const String language      = 'language';        // ← NEW: 'en' | 'ar'
  static const String isLoggedIn    = 'is_logged_in';
  static const String currentUserId = 'current_user_id';

  // ── User-scoped helpers ────────────────────────────────────────────────────
  static String _u(String userId, String key) => 'u_${userId}_$key';

  static String profileName          (String userId) => _u(userId, 'profile_name');
  static String profileEmail         (String userId) => _u(userId, 'profile_email');
  static String items                (String userId) => _u(userId, 'items');
  static String idCounter            (String userId) => _u(userId, 'id_counter');
  static String notificationsEnabled (String userId) => _u(userId, 'notifications_enabled');
  static String notifyUnit           (String userId) => _u(userId, 'notify_unit');
  static String notifyValue          (String userId) => _u(userId, 'notify_value');
  static String authToken            (String userId) => _u(userId, 'auth_token');
  static String passwordHash         (String userId) => _u(userId, 'password_hash');
  static String passwordSalt         (String userId) => _u(userId, 'password_salt');
  static String isRegistered         (String userId) => _u(userId, 'registered');
}