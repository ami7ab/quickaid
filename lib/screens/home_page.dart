import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';
import 'notification_page.dart';
import 'first_aid_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Timer? _responseTimer;

  bool hasUnreadNotification = true;
  bool isSosActive = false;
  String activeSosTitle = '';
  String activeEmergencyType = '';
  String? activeSosId;

  String _getEmergencyTitle(String title) {
    switch (title) {
      case 'MEDICAL':
        return 'Medical Issue';
      case 'ACCIDENTS':
        return 'Accident Report';
      case 'HARASSMENT':
        return 'Harassment Report';
      case 'LIFT SOS':
        return 'Lift Issue';
      case 'SEC REPORT':
        return 'Security Report';
      case 'FIRE':
        return 'Fire Emergency';
      default:
        return 'Emergency Report';
    }
  }

  Widget _getRelatedGuidePage() {
    switch (activeEmergencyType) {
      case 'MEDICAL':
        return const MedicalGuidePage();
      case 'ACCIDENTS':
        return const AccidentGuidePage();
      case 'HARASSMENT':
        return const HarassmentGuidePage();
      case 'LIFT SOS':
        return const LiftGuidePage();
      case 'SEC REPORT':
        return const SecurityGuidePage();
      case 'FIRE':
        return const FireGuidePage();
      default:
        return const FirstAidPage();
    }
  }

  Future<void> _triggerSos(String title) async {
    final user = Supabase.instance.client.auth.currentUser;
    final metadata = user?.userMetadata ?? {};

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    final emergencyTitle = _getEmergencyTitle(title);

    try {
      final insertedSos = await Supabase.instance.client
          .from('sos_alerts')
          .insert({
        'user_id': user.id,
        'user_name': metadata['full_name'] ?? 'QuickAid User',
        'user_email': user.email,
        'user_phone': metadata['phone'],
        'student_id': metadata['student_id'],
        'blood_group': metadata['blood_group'],
        'avatar_url': metadata['avatar_url'],
        'emergency_type': title,
        'emergency_title': emergencyTitle,
        'status': 'active',
      })
          .select()
          .single();

      try {
        await Supabase.instance.client.functions.invoke(
          'send-sos-push',
          body: {'sos': insertedSos},
        );
      } catch (pushError) {
        debugPrint('Push notification failed: $pushError');
      }

      setState(() {
        isSosActive = true;
        activeSosTitle = emergencyTitle;
        activeEmergencyType = title;
        activeSosId = insertedSos['id'];
      });

      _startResponseTimer();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$emergencyTitle triggered successfully')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('SOS failed: $error')),
      );
    }
  }

  void _startResponseTimer() {
    _responseTimer?.cancel();

    _responseTimer = Timer(const Duration(minutes: 1), () {
      if (!mounted) return;

      if (isSosActive) {
        _showNoResponsePopup();
      }
    });
  }

  void _showNoResponsePopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.darkNavy,
                    ),
                  ),
                ),
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 72,
                  color: Colors.orange,
                ),
                const SizedBox(height: 14),
                const Text(
                  'No Response Yet',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.darkNavy,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'No one has responded within 1 minute. Please choose an emergency action.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.mutedGray,
                    fontSize: 15,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => _getRelatedGuidePage(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.medical_services_outlined,
                      color: AppColors.white,
                    ),
                    label: const Text(
                      'First Aid Guide',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sageGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final uri = Uri(
                        scheme: 'tel',
                        path: '000',
                      );

                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );

                      if (mounted) {
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(
                      Icons.phone_rounded,
                      color: AppColors.white,
                    ),
                    label: const Text(
                      'Call University Authority',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD92332),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSosPopup(BuildContext context, String title) {
    final emergencyTitle = _getEmergencyTitle(title);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'SOS Confirmation',
      barrierColor: Colors.black.withOpacity(0.72),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Material(
              color: Colors.transparent,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 28),
                padding: const EdgeInsets.fromLTRB(26, 30, 26, 24),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.20),
                      blurRadius: 35,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE5E7),
                        borderRadius: BorderRadius.circular(43),
                      ),
                      child: const Icon(
                        Icons.gpp_maybe_outlined,
                        color: Color(0xFFB4232A),
                        size: 44,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Trigger SOS?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.darkNavy,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 14),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text:
                        'You are about to request immediate assistance for ',
                        style: const TextStyle(
                          color: AppColors.mutedGray,
                          fontSize: 15,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: emergencyTitle,
                            style: const TextStyle(
                              color: Color(0xFFD83A3A),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          Navigator.pop(context);
                          await _triggerSos(title);
                        },
                        icon: const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.white,
                          size: 22,
                        ),
                        label: const Text(
                          'Trigger Alert',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF5A5F),
                          elevation: 8,
                          shadowColor:
                          const Color(0xFFFF5A5F).withOpacity(0.35),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFF1F7FA),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: Color(0xFF5E707A),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          ),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  Future<void> _stopSos() async {
    try {
      _responseTimer?.cancel();

      if (activeSosId != null) {
        await Supabase.instance.client
            .from('sos_alerts')
            .update({'status': 'stopped'})
            .eq('id', activeSosId!);
      }

      setState(() {
        isSosActive = false;
        activeSosTitle = '';
        activeEmergencyType = '';
        activeSosId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('SOS stopped successfully')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stop SOS failed: $error')),
      );
    }
  }

  @override
  void dispose() {
    _responseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final metadata = user?.userMetadata ?? {};
    final avatarUrl = metadata['avatar_url'];
    final userName = metadata['full_name'] ?? 'QuickAid User';

    final emergencyItems = [
      _EmergencyItem(
        title: 'MEDICAL',
        icon: Icons.monitor_heart_outlined,
        color: Colors.redAccent,
      ),
      _EmergencyItem(
        title: 'ACCIDENTS',
        icon: Icons.directions_car_outlined,
        color: Colors.orange,
      ),
      _EmergencyItem(
        title: 'HARASSMENT',
        icon: Icons.warning_amber_rounded,
        color: Colors.amber,
      ),
      _EmergencyItem(
        title: 'LIFT SOS',
        icon: Icons.swap_vert_rounded,
        color: Colors.blue,
      ),
      _EmergencyItem(
        title: 'SEC REPORT',
        icon: Icons.gpp_maybe_outlined,
        color: Colors.teal,
      ),
      _EmergencyItem(
        title: 'FIRE',
        icon: Icons.local_fire_department_outlined,
        color: Colors.red,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/images/quickaid_logo.png',
                    height: 50,
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () async {
                      setState(() {
                        hasUnreadNotification = false;
                      });

                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationPage(),
                        ),
                      );
                    },
                    child: Stack(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            color: AppColors.darkNavy,
                          ),
                        ),
                        if (hasUnreadNotification)
                          Positioned(
                            right: 6,
                            top: 6,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF8BC5A3),
                        width: 2.5,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFFE9E9E9),
                      backgroundImage:
                      avatarUrl != null ? NetworkImage(avatarUrl) : null,
                      child: avatarUrl == null
                          ? const Icon(
                        Icons.person,
                        color: AppColors.mutedGray,
                      )
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              isSosActive
                  ? _ActiveSosBanner(
                userName: userName,
                sosTitle: activeSosTitle,
                onStop: _stopSos,
              )
                  : _WelcomeBanner(),
              const SizedBox(height: 34),
              const Text(
                'CAMPUS EMERGENCIES',
                style: TextStyle(
                  color: AppColors.mutedGray,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              GridView.builder(
                itemCount: emergencyItems.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 18,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.86,
                ),
                itemBuilder: (context, index) {
                  final item = emergencyItems[index];

                  return GestureDetector(
                    onTap: () => _showSosPopup(context, item.title),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: item.color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              item.icon,
                              color: item.color,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.darkNavy,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
      decoration: BoxDecoration(
        color: AppColors.sageGreen.withOpacity(0.18),
        borderRadius: BorderRadius.circular(32),
      ),
      child: const Column(
        children: [
          Text(
            'Welcome To, QuickAid',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF24483A),
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Real-time campus safety network is active.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF426657),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveSosBanner extends StatelessWidget {
  final String userName;
  final String sosTitle;
  final VoidCallback onStop;

  const _ActiveSosBanner({
    required this.userName,
    required this.sosTitle,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 24),
      decoration: BoxDecoration(
        color: const Color(0xFFD92332),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD92332).withOpacity(0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _DotGridPainter(),
        child: Column(
          children: [
            const Text(
              'SOS ALERT ACTIVE',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 25,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$userName - $sosTitle',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: onStop,
                icon: const Icon(
                  Icons.gpp_maybe_outlined,
                  color: Color(0xFFD92332),
                  size: 23,
                ),
                label: const Text(
                  'STOP SOS',
                  style: TextStyle(
                    color: Color(0xFFD92332),
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.white,
                  elevation: 8,
                  shadowColor: Colors.black.withOpacity(0.20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..style = PaintingStyle.fill;

    const spacing = 18.0;
    const radius = 1.3;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _EmergencyItem {
  final String title;
  final IconData icon;
  final Color color;

  _EmergencyItem({
    required this.title,
    required this.icon,
    required this.color,
  });
}