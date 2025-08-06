import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:epreuvecamer/supabase/supabase_config.dart';
import 'package:epreuvecamer/models/user_model.dart';

class AuthService {
  static Future<UserModel?> signUpWithEmail(String email, String password, {
    String? fullName,
    String? educationLevel,
    String? specialty,
    String? systemPreference,
  }) async {
    try {
      final response = await SupabaseConfig.signUpWithEmail(email, password);
      if (response.user != null) {
        // Create user profile
        final userData = {
          'id': response.user!.id,
          'email': email,
          'full_name': fullName,
          'education_level': educationLevel,
          'specialty': specialty,
          'system_preference': systemPreference ?? 'francophone',
        };

        await SupabaseConfig.from('users').insert(userData);
        
        // Return the created user
        return await getCurrentUser();
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<UserModel?> signInWithEmail(String email, String password) async {
    try {
      final response = await SupabaseConfig.signInWithEmail(email, password);
      if (response.user != null) {
        return await getCurrentUser();
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<UserModel?> signInWithGoogle() async {
    try {
      final success = await SupabaseConfig.signInWithGoogle();
      if (success) {
        // Wait a moment for auth state to update
        await Future.delayed(const Duration(seconds: 1));
        
        final currentUser = SupabaseConfig.currentUser;
        if (currentUser != null) {
          // Check if user profile exists, create if not
          final existingUser = await _getUserProfile(currentUser.id);
          if (existingUser == null) {
            // Create basic profile for Google user
            final userData = {
              'id': currentUser.id,
              'email': currentUser.email,
              'full_name': currentUser.userMetadata?['full_name'] ?? currentUser.userMetadata?['name'],
              'avatar_url': currentUser.userMetadata?['avatar_url'],
              'system_preference': 'francophone',
            };
            await SupabaseConfig.from('users').insert(userData);
          }
          return await getCurrentUser();
        }
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> signInWithPhone(String phone) async {
    try {
      await SupabaseConfig.signInWithPhone(phone);
    } catch (e) {
      rethrow;
    }
  }

  static Future<UserModel?> verifyPhoneOTP(String phone, String otp, {
    String? fullName,
    String? educationLevel,
    String? specialty,
    String? systemPreference,
  }) async {
    try {
      final response = await SupabaseConfig.verifyOTP(phone, otp);
      if (response.user != null) {
        // Check if user profile exists, create if not
        final existingUser = await _getUserProfile(response.user!.id);
        if (existingUser == null) {
          final userData = {
            'id': response.user!.id,
            'phone': phone,
            'full_name': fullName,
            'education_level': educationLevel,
            'specialty': specialty,
            'system_preference': systemPreference ?? 'francophone',
          };
          await SupabaseConfig.from('users').insert(userData);
        }
        return await getCurrentUser();
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> signOut() async {
    try {
      await SupabaseConfig.signOut();
    } catch (e) {
      throw Exception('Erreur lors de la déconnexion');
    }
  }

  static Future<UserModel?> getCurrentUser() async {
    try {
      final user = SupabaseConfig.currentUser;
      if (user == null) return null;

      final response = await SupabaseConfig.from('users')
          .select()
          .eq('id', user.id)
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  static Future<UserModel?> updateUserProfile({
    String? fullName,
    String? educationLevel,
    String? specialty,
    String? systemPreference,
  }) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) throw Exception('Utilisateur non connecté');

      final updateData = <String, dynamic>{};
      if (fullName != null) updateData['full_name'] = fullName;
      if (educationLevel != null) updateData['education_level'] = educationLevel;
      if (specialty != null) updateData['specialty'] = specialty;
      if (systemPreference != null) updateData['system_preference'] = systemPreference;
      
      updateData['updated_at'] = DateTime.now().toIso8601String();

      await SupabaseConfig.from('users')
          .update(updateData)
          .eq('id', userId);

      return await getCurrentUser();
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du profil');
    }
  }

  static Future<Map<String, dynamic>?> _getUserProfile(String userId) async {
    try {
      final response = await SupabaseConfig.from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return response;
    } catch (e) {
      return null;
    }
  }

  static Stream<AuthState> get authStateChanges => SupabaseConfig.auth.onAuthStateChange;

  static bool get isLoggedIn => SupabaseConfig.currentUser != null;
  static String? get currentUserId => SupabaseConfig.currentUserId;
}