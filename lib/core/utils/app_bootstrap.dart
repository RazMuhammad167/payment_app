import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_config.dart';
import '../../data/services/local_storage_service.dart';

class AppEnvironment {
  const AppEnvironment({
    required this.useDemoPayments,
    required this.startupMessage,
    required this.stripeInitialized,
  });

  final bool useDemoPayments;
  final bool stripeInitialized;
  final String startupMessage;
}

class AppBootstrapResult {
  const AppBootstrapResult({
    required this.environment,
    required this.storage,
  });

  final AppEnvironment environment;
  final LocalStorageService storage;
}

class AppBootstrap {
  const AppBootstrap._();

  static Future<AppBootstrapResult> initialize() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final LocalStorageService storage = LocalStorageService(prefs: prefs);

    bool stripeInitialized = false;
    final List<String> notes = <String>[
      'Local persistence: SharedPreferences',
    ];

    try {
      Stripe.publishableKey = AppConfig.stripeKeyConfigured
          ? AppConfig.stripePublishableKey
          : AppConfig.demoStripeKey;
      Stripe.merchantIdentifier = AppConfig.stripeMerchantIdentifier;
      await Stripe.instance.applySettings();
      stripeInitialized = true;
    } catch (_) {
      notes.add('Stripe package loaded without live platform support');
    }

    final bool useDemoPayments = AppConfig.forceDemoPayments ||
        !AppConfig.stripeKeyConfigured ||
        !AppConfig.backendConfigured;

    notes.add(
      useDemoPayments
          ? 'Demo payment mode'
          : 'Live Stripe backend configured',
    );

    return AppBootstrapResult(
      environment: AppEnvironment(
        useDemoPayments: useDemoPayments,
        startupMessage: notes.join('  •  '),
        stripeInitialized: stripeInitialized,
      ),
      storage: storage,
    );
  }
}
