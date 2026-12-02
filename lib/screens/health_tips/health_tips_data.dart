import 'package:flutter/material.dart';

class HealthTip {
  final String category;
  final IconData icon;
  final String title;
  final String body;
  final Set<String> relatedSymptoms;

  const HealthTip({
    required this.category,
    required this.icon,
    required this.title,
    required this.body,
    this.relatedSymptoms = const {},
  });
}

/// Local, general wellness tips. These are not medical advice.
const healthTips = <HealthTip>[
  HealthTip(
    category: 'Hydration',
    icon: Icons.water_drop_outlined,
    title: 'Sip water through the day',
    body:
        'A regular water bottle nearby can make it easier to drink a little at a time. This is a general comfort habit, not a treatment.',
    relatedSymptoms: {'Headache', 'Bloating', 'Fatigue'},
  ),
  HealthTip(
    category: 'Hydration',
    icon: Icons.local_cafe_outlined,
    title: 'Notice drinks that leave you thirsty',
    body:
        'Some people feel better limiting very sugary drinks around a period. Choose what already fits your routine.',
    relatedSymptoms: {'Headache', 'Bloating'},
  ),
  HealthTip(
    category: 'Nutrition',
    icon: Icons.restaurant_outlined,
    title: 'Eat regular, simple meals',
    body:
        'Skipping meals can make tiredness feel stronger for some people. A balanced plate with foods you already eat is enough.',
    relatedSymptoms: {'Fatigue', 'Nausea', 'Bloating'},
  ),
  HealthTip(
    category: 'Nutrition',
    icon: Icons.eco_outlined,
    title: 'Include iron-rich foods if they suit you',
    body:
        'Beans, lentils, greens, eggs, or fortified cereals are common options. This is not a diet plan or a supplement recommendation.',
    relatedSymptoms: {'Fatigue'},
  ),
  HealthTip(
    category: 'Exercise & movement',
    icon: Icons.directions_walk_outlined,
    title: 'Try gentle movement',
    body:
        'A short walk or light stretch may feel soothing. Stop if anything hurts. Movement is optional, not a prescription.',
    relatedSymptoms: {'Cramps', 'Back Pain', 'Mood Swings'},
  ),
  HealthTip(
    category: 'Exercise & movement',
    icon: Icons.self_improvement_outlined,
    title: 'Stretch your lower back and hips',
    body:
        'Slow, comfortable stretches help some people loosen tight muscles. Skip any pose that increases pain.',
    relatedSymptoms: {'Cramps', 'Back Pain'},
  ),
  HealthTip(
    category: 'Rest & sleep',
    icon: Icons.hotel_outlined,
    title: 'Give yourself extra rest',
    body:
        'It is okay to slow down on heavier days. A short nap or earlier bedtime can support energy.',
    relatedSymptoms: {'Fatigue', 'Nausea', 'Headache'},
  ),
  HealthTip(
    category: 'Rest & sleep',
    icon: Icons.bedtime_outlined,
    title: 'Keep a steady sleep window',
    body:
        'Going to bed and waking up around the same time, when you can, may help mood and energy. This is general wellbeing advice.',
    relatedSymptoms: {'Fatigue', 'Mood Swings'},
  ),
  HealthTip(
    category: 'Period comfort',
    icon: Icons.spa_outlined,
    title: 'Use warmth if it helps',
    body:
        'A warm compress on the lower abdomen or back is a common comfort choice. Avoid extreme heat and never sleep on a heating pad that can burn skin.',
    relatedSymptoms: {'Cramps', 'Back Pain'},
  ),
  HealthTip(
    category: 'Period comfort',
    icon: Icons.checkroom_outlined,
    title: 'Choose comfortable clothes',
    body:
        'Loose waistbands and familiar fabrics can reduce irritation. Comfort looks different for everyone.',
    relatedSymptoms: {'Cramps', 'Bloating', 'Breast Tenderness'},
  ),
  HealthTip(
    category: 'Stress & mood',
    icon: Icons.favorite_outline,
    title: 'Ask for support',
    body:
        'Talk with someone you trust if mood feels heavy. A healthcare professional can give personal advice. This app cannot treat mood conditions.',
    relatedSymptoms: {'Mood Swings'},
  ),
  HealthTip(
    category: 'Stress & mood',
    icon: Icons.air,
    title: 'Take a few slow breaths',
    body:
        'A short pause, a walk outside, or quiet music helps some people feel steadier. This is a coping idea, not therapy.',
    relatedSymptoms: {'Mood Swings', 'Headache'},
  ),
  HealthTip(
    category: 'Hygiene',
    icon: Icons.clean_hands_outlined,
    title: 'Wash hands when changing products',
    body:
        'Clean hands before and after changing pads, tampons, cups, or other products support everyday hygiene.',
  ),
  HealthTip(
    category: 'Hygiene',
    icon: Icons.inventory_2_outlined,
    title: 'Change products as needed',
    body:
        'Follow the product guidance, or change sooner if you feel uncomfortable. Access to products varies; use what you have safely.',
  ),
];

const healthTipCategories = [
  'Hydration',
  'Nutrition',
  'Exercise & movement',
  'Rest & sleep',
  'Period comfort',
  'Stress & mood',
  'Hygiene',
];
