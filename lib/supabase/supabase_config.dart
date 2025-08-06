import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://eqdesfyzgymlzmcctxbi.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVxZGVzZnl6Z3ltbHptY2N0eGJpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQwMzY2NTMsImV4cCI6MjA2OTYxMjY1M30.F2vrMlzIuSAsOVR8bEYQigpd03EFAgIJx8cE6yYjjbw';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: anonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
  static GoTrueClient get auth => client.auth;
  static SupabaseStorageClient get storage => client.storage;

  // Authentication helpers
  static Future<AuthResponse> signUpWithEmail(String email, String password) async {
    try {
      return await auth.signUp(email: email, password: password);
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  static Future<AuthResponse> signInWithEmail(String email, String password) async {
    try {
      return await auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  static Future<bool> signInWithGoogle() async {
    try {
      // For now, we'll use the OAuth provider directly with Supabase
      // This requires Google OAuth to be configured in Supabase dashboard
      return await auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'YOUR_REDIRECT_URL', // Configure in your app
      );
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  static Future<void> signInWithPhone(String phone) async {
    try {
      await auth.signInWithOtp(phone: phone);
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  static Future<AuthResponse> verifyOTP(String phone, String token) async {
    try {
      return await auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.sms,
      );
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  static Future<void> signOut() async {
    try {
      await auth.signOut();
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  static User? get currentUser => auth.currentUser;
  static String? get currentUserId => currentUser?.id;

  // Database helpers
  static SupabaseQueryBuilder from(String table) => client.from(table);

  // Error handling
  static String _handleAuthError(dynamic error) {
    if (error is AuthException) {
      switch (error.message) {
        case 'Invalid login credentials':
          return 'Email ou mot de passe incorrect';
        case 'User already registered':
          return 'Cet email est déjà utilisé';
        case 'Email not confirmed':
          return 'Veuillez confirmer votre email';
        default:
          return error.message;
      }
    }
    return 'Une erreur est survenue. Vérifiez votre connexion internet.';
  }
}