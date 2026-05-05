import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

import '../core/constants/app_config.dart';
import '../data/models/payment_transaction.dart';
import '../data/services/payment_service.dart';

class PaymentViewModel extends ChangeNotifier {
  PaymentViewModel({
    required PaymentService paymentService,
  }) : _paymentService = paymentService;

  final PaymentService _paymentService;

  final TextEditingController amountController =
      TextEditingController(text: '129.99');
  final TextEditingController nameController =
      TextEditingController(text: 'Payment App Shopper');
  final TextEditingController emailController =
      TextEditingController(text: AppConfig.demoCustomerEmail);

  List<PaymentTransaction> transactions = <PaymentTransaction>[];
  bool isBusy = false;
  String? errorMessage;
  CardFieldInputDetails? cardDetails;

  bool get isLiveMode => _paymentService.isLiveMode;
  bool get isCardComplete => cardDetails?.complete ?? false;

  Future<void> loadTransactions() async {
    transactions = await _paymentService.fetchTransactions();
    notifyListeners();
  }

  void updateCardDetails(CardFieldInputDetails? details) {
    cardDetails = details;
    notifyListeners();
  }

  Future<PaymentTransaction?> confirmCardPayment() async {
    if (!_validateAmount()) {
      return null;
    }
    if (!isCardComplete && isLiveMode) {
      errorMessage = 'Please complete the card details before confirming.';
      notifyListeners();
      return null;
    }
    return _runPayment(
      () => _paymentService.confirmCardPayment(
        amount: _parsedAmount,
        customerName: nameController.text.trim(),
        customerEmail: emailController.text.trim(),
      ),
    );
  }

  Future<PaymentTransaction?> presentPaymentSheet() async {
    if (!_validateAmount()) {
      return null;
    }
    return _runPayment(
      () => _paymentService.payWithPaymentSheet(
        amount: _parsedAmount,
        customerName: nameController.text.trim(),
        customerEmail: emailController.text.trim(),
      ),
    );
  }

  Future<PaymentTransaction?> _runPayment(
    Future<PaymentTransaction> Function() action,
  ) async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();

    try {
      final PaymentTransaction transaction = await action();
      await loadTransactions();
      return transaction;
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  bool _validateAmount() {
    final bool hasCustomer =
        nameController.text.trim().isNotEmpty && emailController.text.trim().isNotEmpty;
    if (!hasCustomer) {
      errorMessage = 'Name and email are required.';
      notifyListeners();
      return false;
    }
    if (_parsedAmount <= 0) {
      errorMessage = 'Enter a valid amount greater than zero.';
      notifyListeners();
      return false;
    }
    return true;
  }

  double get _parsedAmount => double.tryParse(amountController.text.trim()) ?? 0;

  @override
  void dispose() {
    amountController.dispose();
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
