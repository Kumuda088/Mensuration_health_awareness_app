import 'package:flutter/material.dart';

import '../../widgets/luna_ui.dart';
import '../education/health_education_screen.dart';
import '../health_tips/health_tips_screen.dart';

class WellnessHubScreen extends StatelessWidget {
  const WellnessHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Luna.cream,
      appBar: AppBar(
        backgroundColor: Luna.cream,
        title: const Text('Wellness'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
        children: [
          const LunaSectionHeader(
            title: 'Care, at your pace',
            subtitle: 'Health Tips and Health Education live here.',
          ),
          Luna3DCard(
            onTap: () {
              Navigator.push(context, lunaRoute(const HealthTipsScreen()));
            },
            child: const Row(
              children: [
                Luna3DIcon(icon: Icons.spa_outlined, tint: Color(0xFFE8F6EE)),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Health Tips',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: Luna.ink,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Gentle ideas matched to symptoms you have logged.',
                        style: TextStyle(color: Luna.muted, height: 1.35),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Luna.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Luna3DCard(
            onTap: () {
              Navigator.push(context, lunaRoute(const HealthEducationScreen()));
            },
            child: const Row(
              children: [
                Luna3DIcon(
                  icon: Icons.menu_book_outlined,
                  tint: Color(0xFFE8F1FF),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Health Education',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: Luna.ink,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Clear articles. Not a diagnosis.',
                        style: TextStyle(color: Luna.muted, height: 1.35),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Luna.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
