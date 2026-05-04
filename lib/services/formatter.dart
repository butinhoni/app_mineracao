import 'package:flutter/services.dart';

class HoraInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // remove tudo que não for número
    String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // limita a 4 dígitos
    if (digits.length > 4) {
      digits = digits.substring(0, 4);
    }

    String formatted = '';

    if (digits.length >= 3) {
      formatted = digits.substring(0, 2) + ':' + digits.substring(2);
    } else {
      formatted = digits;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
