import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_registration_app/presentation/pages/dashboard_page.dart';
import 'package:student_registration_app/services/api_service.dart';
import 'package:student_registration_app/services/session_manager.dart';

class EmployeeLoginPage extends StatefulWidget {
  const EmployeeLoginPage({super.key});

  @override
  State<EmployeeLoginPage> createState() => _EmployeeLoginPageState();
}

class _EmployeeLoginPageState extends State<EmployeeLoginPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController loginController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool loginWithEmail = true;
  bool _isLoading = false;

  static const Color primaryColor = Color(0xFFFF6A00);

  String? validateLogin(String? value) {
    if (value == null || value.isEmpty) {
      return loginWithEmail
          ? "Email cannot be empty"
          : "Mobile number required";
    }

    if (loginWithEmail) {
      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$').hasMatch(value)) {
        return "Enter valid email address";
      }
    } else {
      if (!RegExp(r'^\d{10}$').hasMatch(value)) {
        return "Enter valid 10 digit mobile number";
      }
    }
    return null;
  }

  String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return "Password cannot be empty";
  }
  final passwordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&#^()_\-])[A-Za-z\d@$!%*?&#^()_\-]{8,}$',
  );
  if (!passwordRegex.hasMatch(value)) {
    return "Password must be 8+ chars with uppercase, lowercase, number & special symbol";
  }
  return null;
}

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final input = loginController.text.trim();
    final password = passwordController.text.trim();

    Map<String, dynamic> body = {
      "password": password,
    };
    if (loginWithEmail) {
      body["email"] = input;
    } else {
      body["mobileNo"] = input;
    }

    final result = await APIService.employeeLogin(body);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result["success"] == true) {
      //save the session 
      await SessionManager.saveUser(result["data"]);
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString("employeeId", result["data"]["_id"]);
      await prefs.setString("fname", result["data"]["fname"]);

      //print in terminal
      debugPrint("Saved Employee ID: ${prefs.getString("employeeId")}");
      debugPrint("Saved Name: ${prefs.getString("fname")}");

      //UI related snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result["message"] ?? "Login Successful"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacement(context,
         MaterialPageRoute(builder: (_) => DashboardPage()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result["message"] ?? "Login Failed"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    loginController.dispose();
    passwordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Icon(Icons.badge,
                      size: 80, color: primaryColor),
                  const SizedBox(height: 12),

                  const Text(
                    "Employee Login",
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 35),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withAlpha(40),
                          blurRadius: 20,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              _buildLoginTypeButton(
                                  title: "Email", isEmail: true),
                              _buildLoginTypeButton(
                                  title: "Mobile", isEmail: false),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),
                        TextFormField(
                          controller: loginController,
                          keyboardType: loginWithEmail
                              ? TextInputType.emailAddress
                              : TextInputType.phone,
                          inputFormatters: loginWithEmail
                              ? []
                              : [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                          validator: validateLogin,
                          decoration: InputDecoration(
                            labelText: loginWithEmail
                                ? "Email Address"
                                : "Mobile Number",
                            prefixIcon: Icon(loginWithEmail
                                ? Icons.email_outlined
                                : Icons.phone_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        TextFormField(
                          controller: passwordController,
                          obscureText: obscurePassword,
                          validator: validatePassword,
                          decoration: InputDecoration(
                            labelText: "Password",
                            prefixIcon:
                                const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        /// LOGIN BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(12),
                              ),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    "LOGIN",
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildLoginTypeButton(
      {required String title, required bool isEmail}) {
    final bool selected =
        (isEmail && loginWithEmail) || (!isEmail && !loginWithEmail);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            loginWithEmail = isEmail;
            loginController.clear();
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}