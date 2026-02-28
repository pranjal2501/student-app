import 'package:flutter/material.dart';

Widget buildDropdown(
  String label,
  IconData icon,
  String? value,
  List<DropdownMenuItem<String>> items,
  void Function(String?) onChanged,
  String? Function(String?) validator,
) {
  /// only use value if it exists in items
  String? safeValue;

  if (value != null &&
      items.any((item) => item.value == value)) {
    safeValue = value;
  } else {
    safeValue = null;
  }

  return Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: DropdownButtonFormField<String>(
      value: safeValue,
      items: items,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey.shade100,
        labelText: label,
        labelStyle: const TextStyle(color: Colors.orange),
        floatingLabelStyle: const TextStyle(
          color: Colors.orange,
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: Icon(icon, color: Colors.orange),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );
}