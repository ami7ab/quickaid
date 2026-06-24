import 'package:flutter/material.dart';
import 'guide_detail_page.dart';

class ChemicalExposurePage extends StatelessWidget {
  const ChemicalExposurePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const GuideDetailPage(
      title: 'Chemical Exposure',
      symptoms: [
        'Burning sensation',
        'Skin redness or irritation',
        'Eye pain or watering',
        'Coughing or breathing difficulty',
        'Dizziness or nausea',
      ],
      actions: [
        'Move the person away from the chemical source.',
        'Remove contaminated clothing carefully.',
        'Rinse affected skin or eyes with clean water for 15-20 minutes.',
        'Avoid touching the chemical directly.',
        'Call emergency services immediately for breathing difficulty.',
      ],
      avoid: [
        'Do not rub affected eyes or skin.',
        'Do not apply random creams or chemicals.',
        'Do not delay medical help for strong chemical exposure.',
      ],
    );
  }
}