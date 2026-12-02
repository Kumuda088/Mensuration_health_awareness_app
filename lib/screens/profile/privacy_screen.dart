import 'package:flutter/material.dart';

import '../../utils/constants.dart';
import '../../widgets/insight_card.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy')),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          children: const [
            SectionHeader(
              title: 'Your data stays yours',
              subtitle: 'This app is built for private, respectful health tracking.',
            ),
            InsightCard(
              icon: Icons.lock_outline,
              title: 'Private to your account',
              message:
                  'Period and symptom records are stored only under your authenticated user ID in Firestore. Another signed-in user cannot read or change your logs.',
            ),
            SizedBox(height: 12),
            InsightCard(
              icon: Icons.verified_user_outlined,
              title: 'Account security',
              message:
                  'Login uses Firebase Authentication with email and password. The app does not display or store your password.',
            ),
            SizedBox(height: 12),
            InsightCard(
              icon: Icons.cloud_outlined,
              title: 'What is stored',
              message:
                  'Your profile stores name and email. Period dates, symptom logs, and reminders are saved in collections under your user document.',
            ),
            SizedBox(height: 12),
            InsightCard(
              icon: Icons.visibility_off_outlined,
              title: 'What we do not do',
              message:
                  'This app does not sell your health data. Education and tips are general information and are not a medical diagnosis.',
            ),
          ],
        ),
      ),
    );
  }
}
