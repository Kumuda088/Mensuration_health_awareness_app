import 'package:flutter/material.dart';

import '../../models/symptom_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../widgets/app_icon_badge.dart';
import '../../widgets/insight_card.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';
import 'health_tips_data.dart';

class HealthTipsScreen extends StatefulWidget {
  const HealthTipsScreen({super.key});

  @override
  State<HealthTipsScreen> createState() => _HealthTipsScreenState();
}

class _HealthTipsScreenState extends State<HealthTipsScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();

  bool _isLoading = true;
  Set<String> _loggedSymptoms = {};

  @override
  void initState() {
    super.initState();
    _loadLoggedSymptoms();
  }

  Future<void> _loadLoggedSymptoms() async {
    if (_authService.currentUser == null) {
      setState(() {
        _isLoading = false;
        _loggedSymptoms = {};
      });
      return;
    }

    try {
      final logs = await _firestoreService.getSymptoms();
      if (!mounted) {
        return;
      }
      setState(() {
        _loggedSymptoms = _uniqueSymptoms(logs);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loggedSymptoms = {};
        _isLoading = false;
      });
    }
  }

  Set<String> _uniqueSymptoms(List<SymptomModel> logs) {
    final names = <String>{};
    for (final log in logs) {
      names.addAll(log.symptoms);
    }
    return names;
  }

  List<HealthTip> get _suggestedTips {
    return healthTips.where((tip) {
      return tip.relatedSymptoms.any(_loggedSymptoms.contains);
    }).toList();
  }

  List<HealthTip> _tipsForCategory(String category, {required bool generalOnly}) {
    return healthTips.where((tip) {
      if (tip.category != category) {
        return false;
      }
      if (!generalOnly) {
        return true;
      }
      return !tip.relatedSymptoms.any(_loggedSymptoms.contains);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final suggested = _suggestedTips;

    return Scaffold(
      appBar: AppBar(title: const Text('Health Tips')),
      body: ResponsiveBody(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                children: [
                  const InsightCard(
                    icon: Icons.info_outline,
                    title: 'General information only',
                    message:
                        'These tips are general wellbeing ideas. They are not medical advice, a diagnosis, or a treatment for any condition.',
                  ),
                  const SizedBox(height: 20),
                  if (suggested.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Based on symptoms you logged',
                      subtitle:
                          'Matched to: ${_loggedSymptoms.join(', ')}. These are still general tips.',
                    ),
                    ...suggested.map(_tipCard),
                    const SizedBox(height: 12),
                  ] else
                    const SectionHeader(
                      title: 'Gentle daily ideas',
                      subtitle:
                          'No symptom logs yet, so here are general tips for every category.',
                    ),
                  ...healthTipCategories.map((category) {
                    final tips = suggested.isEmpty
                        ? _tipsForCategory(category, generalOnly: false)
                        : _tipsForCategory(category, generalOnly: true);
                    if (tips.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        SectionHeader(title: category),
                        ...tips.map(_tipCard),
                      ],
                    );
                  }),
                ],
              ),
      ),
    );
  }

  Widget _tipCard(HealthTip tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          leading: AppIconBadge(icon: tip.icon),
          title: Text(tip.title),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(tip.body),
          ),
          isThreeLine: true,
        ),
      ),
    );
  }
}
