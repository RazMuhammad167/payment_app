class AppConfig {
  const AppConfig._();

  static const String appDisplayName = 'payment_app';
  static const String currency = 'usd';
  static const String demoUserId = 'payment_app_demo_user';
  static const String demoCustomerEmail = 'customer@paymentapp.dev';
  static const String stripeMerchantIdentifier =
      'merchant.com.example.payment_app';
  static const String stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue: '',
  );
  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_BASE_URL',
    defaultValue: '',
  );
  static const bool forceDemoPayments = bool.fromEnvironment(
    'FORCE_DEMO_PAYMENTS',
    defaultValue: false,
  );
  static const String demoStripeKey =
      'pk_test_51PaymentAppDemoKey0000000000000000000000000000000000000';

  static bool get stripeKeyConfigured =>
      stripePublishableKey.isNotEmpty && !stripePublishableKey.contains('Demo');

  static bool get backendConfigured => backendBaseUrl.isNotEmpty;

  static String get paymentIntentEndpoint =>
      '$backendBaseUrl/create-payment-intent';

  static String get orderConfirmationEndpoint =>
      '$backendBaseUrl/send-order-confirmation';
}
