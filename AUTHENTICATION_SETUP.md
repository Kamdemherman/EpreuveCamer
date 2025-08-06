# Guide de Configuration de l'Authentification

## Configuration Supabase

### 1. Configuration des providers d'authentification

Dans votre tableau de bord Supabase:

1. **Authentification par téléphone (SMS)**:
   - Allez dans `Authentication > Settings`
   - Activez "Phone" dans les Auth providers
   - Configurez un provider SMS (Twilio, etc.)
   - Ajoutez votre template de message SMS

2. **Authentification Google**:
   - Allez dans `Authentication > Settings`
   - Activez "Google" dans les Auth providers
   - Configurez les clés OAuth Google:
     - Client ID
     - Client Secret
   - Ajoutez les URLs de redirection autorisées

### 2. Configuration de la base de données

Mettez à jour le schéma de la table `users` pour supporter les nouveaux champs:

```sql
-- Ajout des colonnes phone et avatar_url
ALTER TABLE users 
ADD COLUMN phone VARCHAR(20),
ADD COLUMN avatar_url TEXT;

-- Rendre email nullable (car on peut avoir phone à la place)
ALTER TABLE users 
ALTER COLUMN email DROP NOT NULL;
```

### 3. Configuration Android

Dans `android/app/src/main/AndroidManifest.xml`, ajoutez les permissions nécessaires:

```xml
<uses-permission android:name="android.permission.RECEIVE_SMS" />
<uses-permission android:name="android.permission.READ_SMS" />
<uses-permission android:name="android.permission.INTERNET" />
```

### 4. Configuration iOS

Dans `ios/Runner/Info.plist`, ajoutez:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

### 5. Configuration Google Sign-In

1. **Android**: Placez le fichier `google-services.json` dans `android/app/`
2. **iOS**: Placez le fichier `GoogleService-Info.plist` dans `ios/Runner/`

### 6. Configuration des URLs de redirection

Dans `lib/supabase/supabase_config.dart`, remplacez:
```dart
redirectTo: 'YOUR_REDIRECT_URL'
```

Par votre URL de redirection configurée dans Supabase, par exemple:
```dart
redirectTo: 'com.yourapp.epreuvecamer://auth-callback'
```

## Fonctionnalités implémentées

✅ **Authentification par email/mot de passe**
✅ **Authentification par téléphone avec vérification OTP**
✅ **Authentification Google OAuth**
✅ **Configuration automatique du profil utilisateur**
✅ **Écran de finalisation du profil pour nouveaux utilisateurs**
✅ **Support des utilisateurs avec téléphone uniquement (sans email)**
✅ **Gestion des erreurs en français**

## Utilisation

1. **Connexion par email**: Formulaire classique email/mot de passe
2. **Connexion par téléphone**: 
   - Saisie du numéro (format international avec code pays)
   - Réception du code SMS
   - Vérification OTP à 6 chiffres
3. **Connexion Google**: Un clic, redirection vers Google OAuth
4. **Finalisation du profil**: Pour les nouveaux utilisateurs (Google/téléphone)

## Notes importantes

- Les utilisateurs connectés via téléphone n'auront pas d'email
- Les utilisateurs Google auront leur email et potentiellement leur photo de profil
- Tous les nouveaux utilisateurs via Google/téléphone passent par l'écran de finalisation du profil
- Le système d'enseignement par défaut est "francophone"