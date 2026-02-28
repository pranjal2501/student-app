import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:student_registration_app/presentation/pages/auth/forgot_password.dart';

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

  final orange = Color(0xFFFF6A00);


  String? validateLogin(String? value) {
    if (value == null || value.isEmpty) {
      return loginWithEmail
          ? "Email cannot be empty"
          : "Mobile number required";
    }

    if (loginWithEmail) {
      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$')
          .hasMatch(value)) {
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
    if (value.length < 8) {
      return "Password must be at least 8 characters";
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return "Include one uppercase letter";
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return "Include one lowercase letter";
    }
    if (!RegExp(r'\d').hasMatch(value)) {
      return "Include one number";
    }
    if (!RegExp(r'[@$!%*?&#^()_\-]').hasMatch(value)) {
      return "Include one special symbol";
    }
    return null;
  }

  void login() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login Successful ✅"),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [

                  /// HEADER
                  Icon(Icons.badge, size: 80, color: orange),
                  const SizedBox(height: 12),

                  const Text(
                    "Employee Login",
                    style: TextStyle(
                        fontSize: 26, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 35),

                  /// LOGIN CARD
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: orange.withOpacity(.2),
                          blurRadius: 20,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      loginWithEmail = true;
                                      loginController.clear();
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    decoration: BoxDecoration(
                                      color: loginWithEmail
                                          ? orange
                                          : Colors.transparent,
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      "Email",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: loginWithEmail
                                            ? Colors.white
                                            : Colors.black54,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      loginWithEmail = false;
                                      loginController.clear();
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    decoration: BoxDecoration(
                                      color: !loginWithEmail
                                          ? orange
                                          : Colors.transparent,
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      "Mobile",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: !loginWithEmail
                                            ? Colors.white
                                            : Colors.black54,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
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
                            focusedBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: orange, width: 2),
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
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
                                  obscurePassword =
                                      !obscurePassword;
                                });
                              },
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: orange, width: 2),
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.center,
                          child: GestureDetector(
                            onTap: (){
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (_)=> const ForgotPass()));
                            },
                            child: Text(
                              "Forgot Password?",
                              style: TextStyle(
                                color: Color(0xFFFF6A00),
                                fontWeight: FontWeight.w600,
                                decoration:
                                    TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: orange,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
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
}