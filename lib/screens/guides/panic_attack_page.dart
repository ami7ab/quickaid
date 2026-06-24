import 'package:flutter/material.dart';
import 'guide_detail_page.dart';

class PanicAttackPage extends StatelessWidget {
  const PanicAttackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const GuideDetailPage(
      title: 'Panic Attack',
      symptoms: [
        'Fast heartbeat',
        'Shortness of breath',
        'Chest tightness',
        'Dizziness or shaking',
        'Sudden intense fear',
      ],
      actions: [
        'Move the person to a calm and safe place.',
        'Help them breathe slowly and deeply.',
        'Ask them to inhale for 4 seconds and exhale for 6 seconds.',
        'Speak calmly and reassure them.',
        'Call emergency help if symptoms do not improve.',
      ],
      avoid: [
        'Do not crowd around the person.',
        'Do not shout or panic.',
        'Do not force them to stand or walk.',
      ],
    );
  }
}