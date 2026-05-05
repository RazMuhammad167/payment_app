import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_config.dart';
import '../models/order.dart';

class PaymentIntentPayload {
  const PaymentIntentPayload({
    required this.clientSecret,
    required this.paymentIntentId,
  });

  final String clientSecret;
  final String paymentIntentId;
}

class BackendService {
  BackendService({
    http.Client? client,
    required this.useDemoMode,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final bool useDemoMode;

  bool get isConfigured => AppConfig.backendConfigured && !useDemoMode;

  Future<PaymentIntentPayload> createPaymentIntent({
    required double amount,
    required String currency,
    required String customerName,
    required String customerEmail,
    String? orderId,
  }) async {
    if (!isConfigured) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      final int now = DateTime.now().millisecondsSinceEpoch;
      return PaymentIntentPayload(
        clientSecret: 'pi_demo_secret_$now',
        paymentIntentId: 'pi_demo_$now',
      );
    }

    final http.Response response = await _client.post(
      Uri.parse(AppConfig.paymentIntentEndpoint),
      headers: const <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(
        <String, dynamic>{
          'amount': (amount * 100).round(),
          'currency': currency,
          'customerName': customerName,
          'customerEmail': customerEmail,
          'orderId': orderId,
        },
      ),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Backend payment intent request failed.');
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;
    return PaymentIntentPayload(
      clientSecret: data['clientSecret']?.toString() ?? '',
      paymentIntentId: data['paymentIntentId']?.toString() ?? '',
    );
  }

  Future<void> sendOrderConfirmation(OrderModel order) async {
    if (!isConfigured) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return;
    }

    final http.Response response = await _client.post(
      Uri.parse(AppConfig.orderConfirmationEndpoint),
      headers: const <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(order.toEmailPayload()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Order confirmation email request failed.');
    }
  }
}
