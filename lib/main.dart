import 'package:flutter/material.dart';
import 'package:epreuvecamer/theme.dart';
import 'package:epreuvecamer/supabase/supabase_config.dart';
import 'package:epreuvecamer/services/auth_service.dart';
import 'package:epreuvecamer/services/first_launch_service.dart';
import 'package:epreuvecamer/screens/auth/login_screen.dart';
import 'package:epreuvecamer/screens/home_screen.dart';
import 'package:epreuvecamer/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EpreuveCamer',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: const AppInitializer(),
    );
  }
}

class AppInitializer extends StatelessWidget {
  final bool forceSplash;
  
  const AppInitializer({super.key, this.forceSplash = false});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: FirstLaunchService.isFirstLaunch(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final isFirstLaunch = snapshot.data ?? true;
        
        if (isFirstLaunch || forceSplash) {
          return const SplashScreen();
        } else {
          return const AuthWrapper();
        }
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (AuthService.isLoggedIn) {
          return const HomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
