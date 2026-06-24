import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

import 'guides/panic_attack_page.dart';
import 'guides/heat_stroke_page.dart';
import 'guides/food_poisoning_page.dart';
import 'guides/burn_injury_page.dart';

class FirstAidPage extends StatelessWidget {
  const FirstAidPage({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      _CategoryItem(
        title: 'MEDICAL',
        subtitle: 'Heat stroke, food poisoning, panic attack, common emergency',
        icon: Icons.monitor_heart_outlined,
        page: const MedicalGuidePage(),
      ),
      _CategoryItem(
        title: 'ACCIDENTS',
        subtitle: 'Burn injury, road accident, bleeding',
        icon: Icons.directions_car_outlined,
        page: const AccidentGuidePage(),
      ),
      _CategoryItem(
        title: 'HARASSMENT',
        subtitle: 'Safety guide and panic support',
        icon: Icons.warning_amber_rounded,
        page: const HarassmentGuidePage(),
      ),
      _CategoryItem(
        title: 'LIFT SOS',
        subtitle: 'Panic control and stuck in lift guide',
        icon: Icons.swap_vert_rounded,
        page: const LiftGuidePage(),
      ),
      _CategoryItem(
        title: 'SEC REPORT',
        subtitle: 'Security threat and suspicious activity',
        icon: Icons.gpp_maybe_outlined,
        page: const SecurityGuidePage(),
      ),
      _CategoryItem(
        title: 'FIRE',
        subtitle: 'Burn injury and fire safety',
        icon: Icons.local_fire_department_outlined,
        page: const FireGuidePage(),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 120),
          children: [
            const Text(
              'First Aid Library',
              style: TextStyle(
                color: AppColors.darkNavy,
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'SOS BASED EMERGENCY GUIDES',
              style: TextStyle(
                color: AppColors.mutedGray,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            ...categories.map(
                  (item) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => item.page),
                    );
                  },
                  child: Container(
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
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F6F1),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            item.icon,
                            color: const Color(0xFF2A9D8F),
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  color: AppColors.darkNavy,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.subtitle,
                                style: const TextStyle(
                                  color: AppColors.mutedGray,
                                  fontSize: 12,
                                  height: 1.3,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFFB5BBC0),
                          size: 28,
                        ),
                      ],
                    ),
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

class MedicalGuidePage extends StatelessWidget {
  const MedicalGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final guides = [
      _GuideItem('Heat Stroke & Severe Dehydration', const HeatStrokePage()),
      _GuideItem('Food Poisoning & Acute Diarrhea', const FoodPoisoningPage()),
      _GuideItem('Panic Attack', const PanicAttackPage()),
      _GuideItem(
        'Common Medical Emergency',
        const DetailGuidePage(
          title: 'Common Medical Emergency',
          symptoms: [
            'Sudden weakness or dizziness',
            'Shortness of breath',
            'Severe pain or discomfort',
            'Confusion or unconsciousness',
          ],
          actions: [
            'Move the person to a safe and comfortable place.',
            'Check breathing and consciousness.',
            'Call emergency support if the condition looks serious.',
            'Stay with the person until help arrives.',
          ],
          donts: [
            'Do not give food or drink to an unconscious person.',
            'Do not move the person if serious injury is suspected.',
            'Do not ignore chest pain or breathing problems.',
          ],
        ),
      ),
    ];

    return GuideCategoryPage(
      title: 'Medical Guide',
      subtitle: 'Emergency care for common medical situations',
      guides: guides,
    );
  }
}

class AccidentGuidePage extends StatelessWidget {
  const AccidentGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final guides = [
      _GuideItem('Burn Injury', const BurnInjuryPage()),
      _GuideItem(
        'Road Accident',
        const DetailGuidePage(
          title: 'Road Accident',
          symptoms: [
            'Pain, swelling, or visible injury',
            'Bleeding or bruising',
            'Difficulty moving',
            'Dizziness or confusion',
          ],
          actions: [
            'Move yourself to a safe place if possible.',
            'Call emergency service or campus authority.',
            'Control bleeding with clean cloth and firm pressure.',
            'Keep the injured person still and calm.',
          ],
          donts: [
            'Do not move a seriously injured person unnecessarily.',
            'Do not give food or drink if surgery may be needed.',
            'Do not crowd around the injured person.',
          ],
        ),
      ),
      _GuideItem(
        'Bleeding Control',
        const DetailGuidePage(
          title: 'Bleeding Control',
          symptoms: [
            'Blood coming from a wound',
            'Weakness or dizziness',
            'Pale or sweaty skin',
            'Fast breathing or confusion',
          ],
          actions: [
            'Apply firm pressure with clean cloth or bandage.',
            'Raise the injured area if possible.',
            'Add another cloth if the first one becomes soaked.',
            'Call emergency help if bleeding does not stop.',
          ],
          donts: [
            'Do not remove the soaked cloth.',
            'Do not touch the wound with dirty hands.',
            'Do not delay emergency help for heavy bleeding.',
          ],
        ),
      ),
    ];

    return GuideCategoryPage(
      title: 'Accident Guide',
      subtitle: 'Immediate help for accident-related emergencies',
      guides: guides,
    );
  }
}

class HarassmentGuidePage extends StatelessWidget {
  const HarassmentGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final guides = [
      _GuideItem(
        'Harassment Safety Guide',
        const DetailGuidePage(
          title: 'Harassment Safety Guide',
          symptoms: [
            'Feeling unsafe or threatened',
            'Being followed, harassed, or verbally abused',
            'Panic, fear, or confusion',
            'Need for immediate support',
          ],
          actions: [
            'Move to a public or safe place immediately.',
            'Call campus security or a trusted person.',
            'Share your live location if possible.',
            'Save evidence and report the incident.',
          ],
          donts: [
            'Do not confront the harasser alone.',
            'Do not go to an isolated place.',
            'Do not delete messages, photos, or proof.',
          ],
        ),
      ),
      _GuideItem('Panic Support', const PanicAttackPage()),
    ];

    return GuideCategoryPage(
      title: 'Harassment Guide',
      subtitle: 'Safety steps and panic support',
      guides: guides,
    );
  }
}

class LiftGuidePage extends StatelessWidget {
  const LiftGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final guides = [
      _GuideItem('Panic Attack', const PanicAttackPage()),
      _GuideItem(
        'Stuck in Lift Guide',
        const DetailGuidePage(
          title: 'Stuck in Lift Guide',
          symptoms: [
            'Feeling trapped or anxious',
            'Difficulty breathing due to panic',
            'Dizziness or sweating',
            'Lift not moving or door not opening',
          ],
          actions: [
            'Stay calm and press the alarm/help button.',
            'Call university authority and share your location.',
            'Sit down if you feel dizzy.',
            'Wait for trained help to arrive.',
          ],
          donts: [
            'Do not force the lift door open.',
            'Do not jump or shake the lift.',
            'Do not panic or shout continuously.',
          ],
        ),
      ),
    ];

    return GuideCategoryPage(
      title: 'Lift SOS Guide',
      subtitle: 'What to do if stuck in a lift',
      guides: guides,
    );
  }
}

class SecurityGuidePage extends StatelessWidget {
  const SecurityGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final guides = [
      _GuideItem(
        'Security Threat Guide',
        const DetailGuidePage(
          title: 'Security Threat Guide',
          symptoms: [
            'Dangerous person or suspicious threat nearby',
            'Physical fight or aggressive behavior',
            'Unsafe crowd situation',
            'Fear of immediate harm',
          ],
          actions: [
            'Move away from danger quietly.',
            'Inform campus security immediately.',
            'Stay with other people if possible.',
            'Follow authority instructions.',
          ],
          donts: [
            'Do not confront the threat directly.',
            'Do not spread panic.',
            'Do not stay near the danger area.',
          ],
        ),
      ),
      _GuideItem(
        'Suspicious Activity Guide',
        const DetailGuidePage(
          title: 'Suspicious Activity Guide',
          symptoms: [
            'Unknown person acting unusually',
            'Unattended suspicious object',
            'Repeated following or observation',
            'Security concern in campus area',
          ],
          actions: [
            'Observe from a safe distance.',
            'Report location and details to security.',
            'Stay in a public area.',
            'Warn nearby people calmly if needed.',
          ],
          donts: [
            'Do not touch suspicious objects.',
            'Do not confront the person directly.',
            'Do not ignore repeated suspicious behavior.',
          ],
        ),
      ),
    ];

    return GuideCategoryPage(
      title: 'Security Report Guide',
      subtitle: 'Guidance for security-related incidents',
      guides: guides,
    );
  }
}

class FireGuidePage extends StatelessWidget {
  const FireGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final guides = [
      _GuideItem('Burn Injury', const BurnInjuryPage()),
      _GuideItem(
        'Fire Safety Guide',
        const DetailGuidePage(
          title: 'Fire Safety Guide',
          symptoms: [
            'Smoke, flame, or burning smell',
            'Difficulty breathing due to smoke',
            'Heat or fire spreading nearby',
            'Panic or blocked exit route',
          ],
          actions: [
            'Leave the area immediately.',
            'Use stairs, not lift.',
            'Cover nose and mouth if smoke is present.',
            'Call fire service or campus authority.',
          ],
          donts: [
            'Do not use lift during fire.',
            'Do not go back inside for belongings.',
            'Do not open hot doors with bare hands.',
          ],
        ),
      ),
    ];

    return GuideCategoryPage(
      title: 'Fire Guide',
      subtitle: 'Fire safety and burn injury support',
      guides: guides,
    );
  }
}

class GuideCategoryPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<_GuideItem> guides;

  const GuideCategoryPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.guides,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 120),
          children: [
            _Header(title: title),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.mutedGray,
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 28),
            ...guides.map(
                  (guide) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => guide.page),
                    );
                  },
                  child: Container(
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
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F6F1),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.medical_services_outlined,
                            color: Color(0xFF2A9D8F),
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            guide.title,
                            style: const TextStyle(
                              color: AppColors.darkNavy,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFFB5BBC0),
                          size: 28,
                        ),
                      ],
                    ),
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

class DetailGuidePage extends StatelessWidget {
  final String title;
  final List<String> symptoms;
  final List<String> actions;
  final List<String> donts;

  const DetailGuidePage({
    super.key,
    required this.title,
    required this.symptoms,
    required this.actions,
    required this.donts,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 40),
          children: [
            _Header(title: title),
            const SizedBox(height: 30),
            _InfoCard(title: 'SYMPTOMS', items: symptoms),
            const SizedBox(height: 22),
            _InfoCard(title: 'IMMEDIATE ACTIONS', items: actions),
            const SizedBox(height: 22),
            _InfoCard(title: 'WHAT NOT TO DO', items: donts),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;

  const _Header({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.darkNavy,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.darkNavy,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<String> items;

  const _InfoCard({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 26),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF2A9D8F),
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          ...items.map(
                (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '• $item',
                style: const TextStyle(
                  color: AppColors.darkNavy,
                  fontSize: 16,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget page;

  _CategoryItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.page,
  });
}

class _GuideItem {
  final String title;
  final Widget page;

  _GuideItem(this.title, this.page);
}