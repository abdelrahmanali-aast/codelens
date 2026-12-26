import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Firebase Analytics: we track which programming languages are searched.
class AnalyticsService {
  Future<void> logLanguageSearch(String language) async {
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: 'search_language',
        parameters: {'language': language},
      );
    } catch (error) {
      // Analytics must never break the search itself.
      debugPrint('Analytics error: $error');
    }
  }
}

final analyticsProvider = Provider((ref) => AnalyticsService());
