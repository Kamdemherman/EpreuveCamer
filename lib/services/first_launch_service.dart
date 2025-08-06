import 'package:shared_preferences/shared_preferences.dart';

/// Service pour gérer l'affichage du splash screen uniquement lors du premier lancement
/// 
/// Ce service utilise SharedPreferences pour stocker l'état du premier lancement
/// et s'assurer que le splash screen ne s'affiche qu'une seule fois.
/// 
/// Fonctionnalités:
/// - Détecte le premier lancement de l'application
/// - Marque le premier lancement comme terminé
/// - Peut être réinitialisé pour les tests
/// - Supporte la détection des mises à jour
class FirstLaunchService {
  static const String _firstLaunchKey = 'first_launch_completed';
  static const String _appVersionKey = 'app_version';
  static const String _lastSplashDateKey = 'last_splash_date';

  /// Vérifie si c'est le premier lancement de l'application
  static Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_firstLaunchKey) ?? false);
  }

  /// Marque le premier lancement comme terminé
  static Future<void> markFirstLaunchComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstLaunchKey, true);
    await prefs.setString(_lastSplashDateKey, DateTime.now().toIso8601String());
  }

  /// Réinitialise le statut du premier lancement (utile pour les tests)
  static Future<void> resetFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_firstLaunchKey);
    await prefs.remove(_lastSplashDateKey);
  }

  /// Vérifie si l'application a été mise à jour (optionnel pour afficher le splash sur les mises à jour)
  static Future<bool> isAppUpdated(String currentVersion) async {
    final prefs = await SharedPreferences.getInstance();
    final savedVersion = prefs.getString(_appVersionKey);
    
    if (savedVersion == null || savedVersion != currentVersion) {
      await prefs.setString(_appVersionKey, currentVersion);
      return savedVersion != null; // true si c'était une mise à jour, false si première installation
    }
    
    return false;
  }

  /// Récupère la date du dernier affichage du splash screen
  static Future<DateTime?> getLastSplashDate() async {
    final prefs = await SharedPreferences.getInstance();
    final dateString = prefs.getString(_lastSplashDateKey);
    return dateString != null ? DateTime.tryParse(dateString) : null;
  }
}