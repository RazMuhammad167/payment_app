import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String formatCurrency(double amount) {
  return NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(amount);
}

String formatDateTime(DateTime value) {
  return DateFormat('MMM d, yyyy • h:mm a').format(value);
}

Color colorFromHex(String hexCode) {
  final String cleaned = hexCode.replaceAll('#', '');
  final String normalized = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
  return Color(int.parse(normalized, radix: 16));
}
