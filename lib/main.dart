import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_registration_app/presentation/pages/auth/employee_login_page.dart';

import 'package:student_registration_app/presentation/pages/auth/employee_registration_page.dart';
import 'package:student_registration_app/presentation/pages/landing_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '',
      home: AuthChecker(), 
    );
  }
}

/// ------------------------------------------------
/// AUTH CHECKER
/// decides login or registration automatically
/// ------------------------------------------------
class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {

  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();

    // we saved this after login
    final employeeId = prefs.getString("employeeId");

    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    if (employeeId != null && employeeId.isNotEmpty) {
      //user logged in
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LandingPage()),
      );
    } else {
      //user not logged in
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const EmployeeLoginPage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    /// simple loading screen while checking login
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}


/*import 'package:flutter/material.dart';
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
      home: LandingPage(),
    );
  }
}*/