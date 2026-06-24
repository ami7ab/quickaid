import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/app_colors.dart';
import '../navigation/main_navigation.dart';
import 'login_page.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  bool isLoggedIn = false;

  @override
  void initState() {
    super.initState();

    final session = Supabase.instance.client.auth.currentSession;
    isLoggedIn = session != null;

    if (isLoggedIn) {
      Timer(const Duration(seconds: 5), () {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigation()),
        );
      });
    }
  }

  void goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            children: [
              const Spacer(),

              Image.asset(
                'assets/images/quickaid_logo.png',
                height: 130,
              ),

              const SizedBox(height: 28),

              const Text(
                'QuickAid',
                style: TextStyle(
                  color: AppColors.darkNavy,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Stay Safe. Stay Connected.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.sageGreen,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Real-Time Campus Safety Network',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.mutedGray,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 40),

              _FeatureRow(
                icon: Icons.warning_amber_rounded,
                text: 'Instant SOS Alerts',
              ),
              _FeatureRow(
                icon: Icons.notifications_active_outlined,
                text: 'Real-Time Notifications',
              ),
              _FeatureRow(
                icon: Icons.medical_services_outlined,
                text: 'Emergency First Aid Guides',
              ),

              const Spacer(),

              if (isLoggedIn)
                const Text(
                  'Redirecting to home...',
                  style: TextStyle(
                    color: AppColors.mutedGray,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton.icon(
                    onPressed: goToLogin,
                    icon: const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.white,
                    ),
                    label: const Text(
                      'GET STARTED',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sageGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.sageGreen,
          ),
          const SizedBox(width: 14),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.darkNavy,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}