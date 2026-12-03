import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Brand {
  static const olive = Color(0xFF455440);
  static const sage = Color(0xFF849179);
  static const eucalyptus = Color(0xFFC4CBB9);
  static const linen = Color(0xFFE5DFD3);
  static const cream = Color(0xFFF8F5EF);
  static const error = Color(0xFF9E3B33);
}

final _number = NumberFormat('#,##0');
String ugx(num value) => 'UGX ${_number.format(value)}';
int parseAmount(String text) =>
    int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
