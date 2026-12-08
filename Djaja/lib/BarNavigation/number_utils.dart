import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formats a number string by adding a space as a thousands separator and removing decimals.
/// Example: "23000" -> "23 000", "1234.56" -> "1 235"
String formatNumber(String numberString) {
  final number = double.tryParse(numberString);
  if (number == null) {
    return numberString; // Return original if not a valid number
  }
  // Round to the nearest integer to remove decimals, then format with thousands separator.
  final formatter = NumberFormat('#,##0', 'en_US');
  String formatted = formatter.format(number.round());
  return formatted.replaceAll(',', ' '); // Replace comma with space
}

/// Cleans a number string by removing any non-digit characters (except for a single decimal point).
/// Useful before parsing the string to a double.
String cleanNumberString(String numberString) {
  // Remove any non-digit characters, including spaces and commas, but allow a single dot for decimals.
  String cleaned = numberString.replaceAll(RegExp(r'[^\d.]'), '');
  // Handle multiple decimal points (keep only the first one)
  List<String> parts = cleaned.split('.');
  if (parts.length > 2) {
    cleaned = '${parts[0]}.${parts.sublist(1).join()}';
  }
  return cleaned;
}

/// Shows a dialog for editing a numeric value with input validation.
void showEditDialogWithValidation({
  required BuildContext context,
  required String currentValue,
  required Function(String) onChanged,
}) {
  TextEditingController controller = TextEditingController(text: cleanNumberString(currentValue));

Directionality(
  textDirection: Directionality.of(context), // يستعمل الاتجاه الحالي للتطبيق
  child: AlertDialog(
    title: const Text('تعديل القيمة'),
    content: TextField(
      controller: controller,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText: 'أدخل القيمة',
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('إلغاء'),
      ),
      ElevatedButton(
        onPressed: () {
          onChanged(cleanNumberString(controller.text));
          Navigator.pop(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        child: const Text('حفظ'),
      ),
    ],
  ),
);

}
