import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_config.dart';
import '../models/payment_transaction.dart';
import 'backend_service.dart';
import 'local_storage_service.dart';

class PaymentService {
  PaymentService({
    required LocalStorageService storage,
    required BackendService backendService,
    required bool useDemoPayments,
  })  : _storage = storage,
        _backendService = backendService,
        _useDemoPayments = useDemoPayments;

  final LocalStorageService _storage;
  final BackendService _backendService;
  final bool _useDemoPayments;
  final Uuid _uuid = const Uuid();

  bool get isLiveMode => !_useDemoPayments;

  Future<List<PaymentTransaction>> fetchTransactions() {
    return _storage.loadTransactions();
  }

  Future<PaymentTransaction> confirmCardPayment({
    required double amount,
    required String customerName,
    required String customerEmail,
    String? orderId,
  }) async {
    final PaymentIntentPayload intent = await _backendService.createPaymentIntent(
      amount: amount,
      currency: AppConfig.currency,
      customerName: customerName,
      customerEmail: customerEmail,
      orderId: orderId,
    );

    try {
      if (isLiveMode) {
        await Stripe.instance.confirmPayment(
          paymentIntentClientSecret: intent.clientSecret,
          data: PaymentMethodParams.card(
            paymentMethodData: PaymentMethodData(
              billingDetails: BillingDetails(
                name: customerName,
                email: customerEmail,
              ),
            ),
          ),
        );
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 900));
      }

      final PaymentTransaction transaction = _buildTransaction(
        amount: amount,
        status: 'Succeeded',
        method: 'CardField',
        customerName: customerName,
        customerEmail: customerEmail,
        gatewayReference: intent.paymentIntentId,
        orderId: orderId,
      );
      await _storage.saveTransaction(transaction);
      return transaction;
    } catch (error) {
      final PaymentTransaction transaction = _buildTransaction(
        amount: amount,
        status: 'Failed',
        method: 'CardField',
        customerName: customerName,
        customerEmail: customerEmail,
        gatewayReference: intent.paymentIntentId,
        orderId: orderId,
        rawResponse: _mapError(error),
      );
      await _storage.saveTransaction(transaction);
      throw Exception(_mapError(error));
    }
  }

  Future<PaymentTransaction> payWithPaymentSheet({
    required double amount,
    required String customerName,
    required String customerEmail,
    String? orderId,
  }) async {
    final PaymentIntentPayload intent = await _backendService.createPaymentIntent(
      amount: amount,
      currency: AppConfig.currency,
      customerName: customerName,
      customerEmail: customerEmail,
      orderId: orderId,
    );

    try {
      if (isLiveMode) {
        await Stripe.instance.initPaymentSheet(
          paymentSheetParameters: SetupPaymentSheetParameters(
            paymentIntentClientSecret: intent.clientSecret,
            merchantDisplayName: AppConfig.appDisplayName,
          ),
        );
        await Stripe.instance.presentPaymentSheet();
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 800));
      }

      final PaymentTransaction transaction = _buildTransaction(
        amount: amount,
        status: 'Succeeded',
        method: 'PaymentSheet',
        customerName: customerName,
        customerEmail: customerEmail,
        gatewayReference: intent.paymentIntentId,
        orderId: orderId,
      );
      await _storage.saveTransaction(transaction);
      return transaction;
    } catch (error) {
      final PaymentTransaction transaction = _buildTransaction(
        amount: amount,
        status: 'Failed',
        method: 'PaymentSheet',
        customerName: customerName,
        customerEmail: customerEmail,
        gatewayReference: intent.paymentIntentId,
        orderId: orderId,
        rawResponse: _mapError(error),
      );
      await _storage.saveTransaction(transaction);
      throw Exception(_mapError(error));
    }
  }

  PaymentTransaction _buildTransaction({
    required double amount,
    required String status,
    required String method,
    required String customerName,
    required String customerEmail,
    required String gatewayReference,
    String? orderId,
    String? rawResponse,
  }) {
    return PaymentTransaction(
      id: _uuid.v4(),
      userId: AppConfig.demoUserId,
      amount: amount,
      currency: AppConfig.currency,
      status: status,
      method: method,
      customerName: customerName,
      customerEmail: customerEmail,
      createdAt: DateTime.now(),
      gatewayReference: gatewayReference,
      orderId: orderId,
      rawResponse: rawResponse,
    );
  }

  String _mapError(Object error) {
    if (error is StripeException) {
      return error.error.localizedMessage ?? 'Stripe payment failed.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}
