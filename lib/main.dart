import 'package:fitbrain/screens/auth_screen.dart';
import 'package:fitbrain/screens/dashboard_screen.dart';
import 'package:fitbrain/screens/onboarding_screen.dart';
import 'package:fitbrain/screens/personal_info_screen.dart';
import 'package:fitbrain/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Immersive status bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  
  try {
    final notificationService = NotificationService();
    await notificationService.init();
  } catch (e) {
    debugPrint("Notification Service Error: $e");
  }

  // Check Login Status
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;
  final bool isOnboarded = prefs.getBool('is_onboarded') ?? false;
  final String? userName = prefs.getString('user_name');
  
  // Determine Init Screen
  Widget initialScreen;
  
  if (!isLoggedIn) {
     initialScreen = const AuthScreen();
  } else if (userName == null) {
      initialScreen = const PersonalInfoScreen();
  } else if (!isOnboarded) {
      initialScreen = const OnboardingScreen();
  } else {
     initialScreen = const DashboardScreen();
  }

  runApp(MyApp(initialScreen: initialScreen));
}

class MyApp extends StatelessWidget {
  final Widget initialScreen;
  const MyApp({super.key, required this.initialScreen});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitBrain',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
      ),
      home: initialScreen,
    );
  }
}
