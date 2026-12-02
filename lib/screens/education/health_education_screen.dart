import 'package:flutter/material.dart';

import '../../utils/constants.dart';
import '../../widgets/app_icon_badge.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';

class HealthEducationScreen extends StatelessWidget {
  const HealthEducationScreen({super.key});

  static const _topics = [
    EducationTopic(
      title: 'Menstrual Cycle Basics',
      icon: Icons.sync,
      summary: 'What a menstrual cycle is and how it is usually described.',
      explanation:
          'A menstrual cycle is the time from the first day of one period to the first day of the next. Many cycles last about 21 to 35 days, but this can vary from person to person and from month to month. This is general education only. It is not a diagnosis and cannot tell you what is “normal” for you.',
      points: [
        'Day 1 is usually counted as the first day of bleeding.',
        'Common phases people learn about are menstruation, the follicular phase, ovulation, and the luteal phase.',
        'Cycle length can change with stress, sleep, illness, travel, or life stage.',
        'Tracking your own dates can help you notice patterns. It does not diagnose a condition.',
      ],
    ),
    EducationTopic(
      title: 'Period Hygiene',
      icon: Icons.clean_hands_outlined,
      summary: 'Everyday habits that support comfort and cleanliness.',
      explanation:
          'Period hygiene means keeping your body and menstrual products as clean and comfortable as you reasonably can. Access to water, products, and private bathrooms is not the same for everyone. Choose what is available, affordable, and comfortable for you.',
      points: [
        'Wash your hands before and after changing a pad, tampon, cup, or other product.',
        'Change products as often as the package suggests, or sooner if they feel full or uncomfortable.',
        'Wear clean underwear when you can, and bathe regularly if you have access to water.',
        'Store used products in a bag or bin until you can throw them away or wash reusable items as directed.',
      ],
    ),
    EducationTopic(
      title: 'Nutrition & Hydration',
      icon: Icons.restaurant_outlined,
      summary: 'Simple food and drink ideas that support wellbeing.',
      explanation:
          'Eating a mix of foods and drinking water can support energy during your cycle. Needs differ by culture, budget, and health. This is general wellness information, not a diet plan, supplement plan, or treatment.',
      points: [
        'Sip water through the day if you can. Dehydration can make tiredness feel worse for some people.',
        'A balanced plate may include fruits or vegetables, grains, and a protein source you already eat.',
        'Iron-rich foods such as beans, lentils, greens, eggs, or fortified cereals may be useful if they fit your diet.',
        'Ask a clinician or dietitian before making big diet changes or taking supplements.',
      ],
    ),
    EducationTopic(
      title: 'Common Symptoms',
      icon: Icons.favorite_outline,
      summary: 'Feelings some people notice around a period.',
      explanation:
          'Some people notice cramps, tiredness, bloating, headaches, back pain, nausea, breast tenderness, or skin changes around a period. Others notice very little. These experiences are common, but they are not the same for everyone and they are not a diagnosis.',
      points: [
        'Writing down symptoms next to your dates can help you see your own pattern.',
        'Rest, a warm compress, hydration, and gentle movement help some people feel more comfortable.',
        'Pain that stops school, work, or sleep is a reason to talk with a healthcare professional.',
        'This app cannot tell you why a symptom is happening.',
      ],
    ),
    EducationTopic(
      title: 'PMS & Mood Changes',
      icon: Icons.mood_outlined,
      summary: 'Mood shifts some people notice before a period.',
      explanation:
          'Premenstrual symptoms (often called PMS) can include irritability, sadness, worry, low energy, or feeling more sensitive in the days before a period. Not everyone has this, and mood can also be affected by sleep, stress, and life events. Learning about PMS is not the same as receiving a medical diagnosis.',
      points: [
        'Notice whether mood changes tend to appear a few days before bleeding starts.',
        'Sleep, movement, and talking with someone you trust can support emotional wellbeing.',
        'Keep a simple note of mood alongside your cycle dates if that feels helpful.',
        'If mood changes feel unmanageable, last most of the month, or include thoughts of self-harm, seek professional help.',
      ],
    ),
    EducationTopic(
      title: 'When to Seek Medical Help',
      icon: Icons.health_and_safety_outlined,
      summary: 'Situations that deserve a conversation with a clinician.',
      explanation:
          'A healthcare professional can give personal advice. This app cannot diagnose conditions, decide if something is urgent, or replace emergency care. Use the points below as awareness, not as a checklist that proves you do or do not need help.',
      points: [
        'Very heavy bleeding, soaking through products quickly, or bleeding that lasts much longer than usual for you.',
        'Pain that is severe, sudden, or stops daily activities.',
        'Bleeding between periods, or several missed periods when that is unusual for you.',
        'Fever, fainting, or feeling very unwell. If you feel unsafe, seek local emergency care.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Education')),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          children: [
            const SectionHeader(
              title: 'Learn at your pace',
              subtitle: 'Clear, general information. Not a diagnosis.',
            ),
            ..._topics.map(
              (topic) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: AppIconBadge(icon: topic.icon),
                    title: Text(topic.title),
                    subtitle: Text(topic.summary),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EducationTopicScreen(topic: topic),
                        ),
                      );
                    },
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

class EducationTopic {
  final String title;
  final IconData icon;
  final String summary;
  final String explanation;
  final List<String> points;

  const EducationTopic({
    required this.title,
    required this.icon,
    required this.summary,
    required this.explanation,
    required this.points,
  });
}

class EducationTopicScreen extends StatelessWidget {
  const EducationTopicScreen({super.key, required this.topic});

  final EducationTopic topic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppIconBadge(icon: topic.icon, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      topic.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      topic.explanation,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Practical points',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...topic.points.map(
                      (point) => Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.check_circle_outline,
                                size: 18,
                                color: AppColors.sage,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                point,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
