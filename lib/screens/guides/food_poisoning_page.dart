import 'package:flutter/material.dart';
import 'guide_detail_page.dart';

class FoodPoisoningPage extends StatelessWidget {
  const FoodPoisoningPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const GuideDetailPage(
      title: 'Food Poisoning & Acute Diarrhea',
      symptoms: [
        'Vomiting',
        'Diarrhea',
        'Stomach cramps',
        'Fever',
        'Weakness or dehydration',
      ],
      actions: [
        'Encourage rest.',
        'Give oral rehydration solution or clean water.',
        'Avoid solid heavy food at first.',
        'Seek medical help if symptoms are severe.',
        'Call emergency help if blood appears in stool or vomit.',
      ],
      avoid: [
        'Do not give random antibiotics.',
        'Do not give oily or spicy food.',
        'Do not ignore signs of dehydration.',
      ],
    );
  }
}