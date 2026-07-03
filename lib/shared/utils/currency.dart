import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Shared across Payments, ITR, VAT Returns, AIT screens
// Angular equivalent: `{{ amount | currency:'BDT':'৳ ' }}`
final _fmt = NumberFormat('#,##0', 'en_US');

/// ৳ 85,000
String fmtCurrency(double? amount) {
  if (amount == null) return '৳ 0';
  return '৳ ${_fmt.format(amount)}';
}

/// 85,000  (no symbol — for cells where header has ৳)
String fmtAmount(double? amount) => _fmt.format(amount ?? 0);

// Semantic amount colors matching Angular portal
const kGreen = Color(0xFF1A7A4A);
const kRed   = Color(0xFFC62828);
const kBlue  = Color(0xFF1565C0);
