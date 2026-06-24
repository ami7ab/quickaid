import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';

class CallPage extends StatelessWidget {
  const CallPage({super.key});

  Future<void> makeCall(String number) async {
    final uri = Uri(scheme: 'tel', path: number);

    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }

  void showCallDialog(
      BuildContext context,
      String title,
      String number,
      ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text(
          'Call $title?',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.darkNavy,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          'Call number: $number',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.mutedGray,
            fontSize: 15,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: _DialogButton(
                  text: 'Cancel',
                  color: Colors.red,
                  onTap: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DialogButton(
                  text: 'Call Now',
                  color: const Color(0xFF2A9D8F),
                  onTap: () async {
                    Navigator.pop(context);
                    await makeCall(number);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contacts = [
      _EmergencyContact('Ambulance', Icons.local_shipping_outlined, '00000'),
      _EmergencyContact('Police', Icons.shield_outlined, '00000'),
      _EmergencyContact('Fire Safety', Icons.local_fire_department_outlined, '00000'),
      _EmergencyContact('Road Accident', Icons.directions_car_outlined, '00000'),
      _EmergencyContact('University Authority', Icons.account_balance_outlined, '00000'),
    ];

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 88,
              width: double.infinity,
              alignment: Alignment.center,
              color: const Color(0xFFF5A623),
              child: const Text(
                'EMERGENCY CALL HUB',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 120),
                itemCount: contacts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 18),
                itemBuilder: (context, index) {
                  final item = contacts[index];

                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F4F5),
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Icon(
                            item.icon,
                            color: AppColors.darkNavy,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              color: AppColors.darkNavy,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => showCallDialog(
                            context,
                            item.title,
                            item.number,
                          ),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE4F3EF),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Icon(
                              Icons.phone_rounded,
                              color: Color(0xFF2A9D8F),
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onTap;

  const _DialogButton({
    required this.text,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _EmergencyContact {
  final String title;
  final IconData icon;
  final String number;

  _EmergencyContact(this.title, this.icon, this.number);
}