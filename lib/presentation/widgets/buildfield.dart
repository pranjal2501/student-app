import 'package:flutter/material.dart';

Widget buildField({
  required TextEditingController controller,
  required String label,
  required IconData icon,
  TextInputType keyboard = TextInputType.text,
  String? Function(String?)? validator, 
}) {
  return TextFormField(
    controller: controller,
    keyboardType: keyboard,
    validator: validator,
    decoration: inputDecoration(label, icon),
  );
}

InputDecoration inputDecoration(String label, IconData icon) {
  const orange = Color(0xFFFF6A00);

  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: Colors.grey.shade50,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: orange, width: 2),
    ),
  );
}