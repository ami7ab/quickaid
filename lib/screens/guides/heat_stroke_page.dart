import 'package:flutter/material.dart';
import 'guide_detail_page.dart';

class HeatStrokePage extends StatelessWidget {
  const HeatStrokePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const GuideDetailPage(
      title: 'Heat Stroke & Severe Dehydration',
      symptoms: [
        'Very high body temperature',
        'Confusion or fainting',
        'Dry mouth and extreme thirst',
        'Fast heartbeat',
        'Weakness or dizziness',
      ],
      actions: [
        'Move the person to a cool shaded area.',
        'Loosen tight clothing.',
        'Apply cool wet cloths to the body.',
        'Give small sips of water if conscious.',
        'Call emergency services immediately if fainting occurs.',
      ],
      avoid: [
        'Do not give caffeine or energy drinks.',
        'Do not leave the person alone.',
        'Do not force water if the person is unconscious.',
      ],
    );
  }
}