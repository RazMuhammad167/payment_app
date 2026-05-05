import '../../core/utils/parsers.dart';

class PaymentTransaction {
  const PaymentTransaction({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.method,
    required this.customerName,
    required this.customerEmail,
    required this.createdAt,
    required this.gatewayReference,
    this.orderId,
    this.rawResponse,
  });

  final String id;
  final String userId;
  final double amount;
  final String currency;
  final String status;
  final String method;
  final String customerName;
  final String customerEmail;
  final DateTime createdAt;
  final String gatewayReference;
  final String? orderId;
  final String? rawResponse;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'amount': amount,
      'currency': currency,
      'status': status,
      'method': method,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'createdAt': createdAt.toIso8601String(),
      'gatewayReference': gatewayReference,
      'orderId': orderId,
      'rawResponse': rawResponse,
    };
  }

  factory PaymentTransaction.fromMap(Map<String, dynamic> map) {
    return PaymentTransaction(
      id: map['id']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',
      amount: parseDouble(map['amount']),
      currency: map['currency']?.toString() ?? 'usd',
      status: map['status']?.toString() ?? 'Unknown',
      method: map['method']?.toString() ?? 'Unknown',
      customerName: map['customerName']?.toString() ?? '',
      customerEmail: map['customerEmail']?.toString() ?? '',
      createdAt: parseDate(map['createdAt']),
      gatewayReference: map['gatewayReference']?.toString() ?? '',
      orderId: map['orderId']?.toString(),
      rawResponse: map['rawResponse']?.toString(),
    );
  }
}
