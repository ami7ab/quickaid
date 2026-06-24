import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/welcome_page.dart';
import 'firebase_options.dart';
import 'screens/login_page.dart';
import 'screens/reset_password_page.dart';
import 'theme/app_colors.dart';
import 'navigation/main_navigation.dart';
import 'services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: 'https://mxgdjbbmgdiinhxhicgf.supabase.co',
    anonKey:
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im14Z2RqYmJtZ2RpaW5oeGhpY2dmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEyNDUxNjIsImV4cCI6MjA5NjgyMTE2Mn0.4bsTrBCVfjZ0CS4orzQbiGNWeQQK9sGzMWBuhuArAJY',
  );

  runApp(const QuickAidApp());
}

class QuickAidApp extends StatefulWidget {
  const QuickAidApp({super.key});

  @override
  State<QuickAidApp> createState() => _QuickAidAppState();
}

class _QuickAidAppState extends State<QuickAidApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  bool notificationStarted = false;
  bool isPasswordRecovery = false;

  Future<void> startNotificationService() async {
    if (notificationStarted) return;

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    notificationStarted = true;

    try {
      debugPrint('Starting notification service...');
      await PushNotificationService.initialize();
      debugPrint('Notification service started');
    } catch (error) {
      notificationStarted = false;
      debugPrint('Notification init failed: $error');
    }
  }

  void openResetPasswordPage() {
    isPasswordRecovery = true;

    Future.delayed(const Duration(milliseconds: 300), () {
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const ResetPasswordPage(),
        ),
            (route) => false,
      );
    });
  }

  @override
  void initState() {
    super.initState();

    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      final session = data.session;

      if (event == AuthChangeEvent.passwordRecovery) {
        openResetPasswordPage();
        return;
      }

      if (session != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          startNotificationService();
        });
      } else {
        notificationStarted = false;
        isPasswordRecovery = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;

    if (session != null && !isPasswordRecovery) {
      Future.delayed(const Duration(milliseconds: 500), () {
        startNotificationService();
      });
    }

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'QuickAid',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.offWhite,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: isPasswordRecovery
          ? const LoginPage()
          : const WelcomePage(),
    );
  }
}