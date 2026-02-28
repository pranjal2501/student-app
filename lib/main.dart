import 'package:flutter/material.dart';
import 'package:student_registration_app/presentation/pages/auth/employee_registration_page.dart';
import 'package:student_registration_app/presentation/pages/landing_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '',
      home: EmployeeRegistrationPage(),
    );
  }
}