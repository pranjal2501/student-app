import 'package:flutter/material.dart';
import 'dart:async';

class ForgotPass extends StatefulWidget {
  const ForgotPass({super.key});

  @override
  State<ForgotPass> createState() => _ForgotPassState();
}

class _ForgotPassState extends State<ForgotPass> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController newPasswordController =
      TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  int currentStep = 1;
  String generatedCode = "";

  Timer? timer;
  int secondsRemaining = 60;
  bool canResend = false;

  void startTimer() {
    secondsRemaining = 60;
    canResend = false;

    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsRemaining == 0) {
        t.cancel();
        setState(() {
          canResend = true;
        });
      } else {
        setState(() {
          secondsRemaining--;
        });
      }
    });
  }

  void handleBack() {
    if (currentStep > 1) {
      setState(() {
        currentStep--;
      });
    } else {
      if (Navigator.of(context).canPop()) {
        Navigator.pop(context);
      }
    }
  }

  Widget buildTextField(
    String label,
    IconData icon, {
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "Please enter $label";
          }

          if (label == "Email") {
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                .hasMatch(value)) {
              return "Enter valid email address";
            }
          }

          if (label == "Verification Code") {
            if (value != generatedCode) {
              return "Invalid verification code";
            }
          }

          if (label == "New Password") {
            if (value.length < 6) {
              return "Password must be at least 6 characters";
            }
          }

          if (label == "Confirm Password") {
            if (value != newPasswordController.text) {
              return "Passwords do not match";
            }
          }

          return null;
        },
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey.shade100,
          labelText: label,
          labelStyle: const TextStyle(color: Colors.orange),
          prefixIcon: Icon(icon, color: Colors.orange),
          suffixIcon: suffixIcon,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Colors.orange, width: 2),
          ),
        ),
      ),
    );
  }

  void sendCode() {
    if (_formKey.currentState!.validate()) {
      generatedCode = "123456";

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Verification code sent to email"),
          backgroundColor: Color.fromARGB(255, 35, 149, 54),
        ),
      );

      setState(() {
        currentStep = 2;
      });

      startTimer();
    }
  }

  void resendCode() {
    generatedCode = "123456";
    codeController.clear();
    startTimer();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Verification code resent"),
        backgroundColor: Color.fromARGB(255, 35, 149, 54),
      ),
    );
  }

  void verifyCode() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        currentStep = 3;
      });
    }
  }

  void changePassword() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password Changed Successfully"),
          backgroundColor: Color.fromARGB(255, 35, 149, 54),
        ),
      );

      setState(() {
        currentStep = 1;
      });

      emailController.clear();
      codeController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    emailController.dispose();
    codeController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool showBackArrow =
        currentStep > 1 || Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 35, bottom: 10),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFF8C00),
                  Color(0xFFFFB74D),
                ],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (showBackArrow)
                  Positioned(
                    left: 0,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white),
                      onPressed: handleBack,
                    ),
                  ),
                const Text(
                  "Forgot Password",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (currentStep == 1)
                      buildTextField(
                        "Email",
                        Icons.email,
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                    if (currentStep == 2) ...[
                      buildTextField(
                        "Verification Code",
                        Icons.verified,
                        controller: codeController,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        canResend
                            ? "Didn't receive code?"
                            : "Resend in 00:${secondsRemaining.toString().padLeft(2, '0')}",
                        style: const TextStyle(color: Colors.grey),
                      ),
                      if (canResend)
                        TextButton(
                          onPressed: resendCode,
                          child: const Text(
                            "Resend Code",
                            style:
                                TextStyle(color: Colors.orange),
                          ),
                        ),
                    ],
                    if (currentStep == 3) ...[
                      buildTextField(
                        "New Password",
                        Icons.lock,
                        controller: newPasswordController,
                        obscureText: !isPasswordVisible,
                        suffixIcon: IconButton(
                          icon: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.orange,
                          ),
                          onPressed: () {
                            setState(() {
                              isPasswordVisible =
                                  !isPasswordVisible;
                            });
                          },
                        ),
                      ),
                      buildTextField(
                        "Confirm Password",
                        Icons.lock_outline,
                        controller:
                            confirmPasswordController,
                        obscureText:
                            !isConfirmPasswordVisible,
                        suffixIcon: IconButton(
                          icon: Icon(
                            isConfirmPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.orange,
                          ),
                          onPressed: () {
                            setState(() {
                              isConfirmPasswordVisible =
                                  !isConfirmPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: currentStep == 1
                            ? sendCode
                            : currentStep == 2
                                ? verifyCode
                                : changePassword,
                        child: Text(
                          currentStep == 1
                              ? "Send Code"
                              : currentStep == 2
                                  ? "Verify Code"
                                  : "Change Password",
                          style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}