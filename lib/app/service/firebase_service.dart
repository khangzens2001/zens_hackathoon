import 'package:eat_clean/app/common/utils/logger_utils.dart';
import 'package:eat_clean/firebase_options.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  static Future<void> initialize() async {
    /// Init Firebase App
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    initCrashlytics();
  }

  static void initCrashlytics() {
    if (kDebugMode) {
      FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
    } else {
      FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    }
  }

  static void logEvent({
    required String eventName,
    Map<String, Object>? parameters,
  }) {
    LoggerUtil.info('event: $eventName | $parameters');
    if (kDebugMode) return;
    FirebaseAnalytics.instance.logEvent(
      name: eventName,
      parameters: parameters,
    );
  }

  static void logScreenView({
    required String screenName,
    required String screenClass,
  }) {
    LoggerUtil.info('screenView: $screenName | $screenClass');
    if (kDebugMode) return;
    FirebaseAnalytics.instance.logScreenView(
      screenClass: screenClass,
      screenName: screenName,
    );
  }
}
