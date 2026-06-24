import 'package:flutter/material.dart';
import 'guide_detail_page.dart';

class BurnInjuryPage extends StatelessWidget {
  const BurnInjuryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const GuideDetailPage(
      title: 'Burn Injury',
      symptoms: [
        'Red or painful skin',
        'Blisters',
        'Swelling',
        'Peeling skin',
        'Severe pain or numbness',
      ],
      actions: [
        'Cool the burn under clean running water for 20 minutes.',
        'Remove tight items like rings or watches.',
        'Cover with clean cloth or sterile dressing.',
        'Seek medical help for large or deep burns.',
        'Call emergency services for burns on face, hands, or genitals.',
      ],
      avoid: [
        'Do not apply toothpaste, oil, or butter.',
        'Do not burst blisters.',
        'Do not place ice directly on the burn.',
      ],
    );
  }
}