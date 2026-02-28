import 'package:flutter/material.dart';
import 'package:student_registration_app/presentation/pages/auth/buildfield.dart';
import 'otp_verification_page.dart';

class EmployeeRegistrationPage extends StatefulWidget {
  const EmployeeRegistrationPage({super.key});

  @override
  State<EmployeeRegistrationPage> createState() =>
      _EmployeeRegistrationPageState();
}

class _EmployeeRegistrationPageState
    extends State<EmployeeRegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  final fullNameController = TextEditingController();
  final mobileController = TextEditingController();
  final designationController = TextEditingController();
  final qualificationController = TextEditingController();

  String department = "Admin";
  String gender = "Male";

  bool otpVerified = false;

  Map<String, String> parseName(String fullName) {
    List<String> parts = fullName.trim().split(" ");

    String fname = parts.isNotEmpty ? parts.first : "";
    String lname = parts.length > 1 ? parts.last : "";
    String mname =
        parts.length > 2 ? parts.sublist(1, parts.length - 1).join(" ") : "";

    return {
      "fname": fname,
      "mname": mname,
      "lname": lname,
    };
  }

  void openOtpPage() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OTPVerificationPage(),
      ),
    );

    if (result == true) {
      setState(() => otpVerified = true);
    }
  }

  void register() {
    if (!_formKey.currentState!.validate()) return;

    if (!otpVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please verify OTP first")),
      );
      return;
    }

    final parsed = parseName(fullNameController.text);

    debugPrint(parsed.toString());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Employee Registered ✅")),
    );
  }

 @override
Widget build(BuildContext context) {
  const orange = Color(0xFFFF6A00);

  return Scaffold(
    backgroundColor: Colors.grey.shade100,
    body: SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  vertical: 40, horizontal: 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF6A00), Color(0xFFFF8C42)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.badge, color: Colors.white, size: 50),
                  SizedBox(height: 10),
                  Text(
                    "Employee Registration",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Create your employee account",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -30),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 18),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),

                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      buildField(
                        controller: fullNameController,
                        label: "Full Name",
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: buildField(
                              controller: mobileController,
                              label: "Mobile Number",
                              icon: Icons.phone_outlined,
                              keyboard:
                                  TextInputType.phone,
                            ),
                          ),
                          const SizedBox(width: 10),
                          AnimatedContainer(
                            duration:
                                const Duration(milliseconds: 300),
                            child: ElevatedButton(
                              onPressed: openOtpPage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: otpVerified
                                    ? Colors.green
                                    : orange,
                                padding:
                                    const EdgeInsets.symmetric(
                                        vertical: 14,
                                        horizontal: 16),
                                shape:
                                    RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                otpVerified
                                    ? "Verified ✓"
                                    : "Verify",
                                    style: TextStyle(color: Colors.white),
                              ),
                            ),
                          )
                        ],
                      ),

                      const SizedBox(height: 18),

                      buildField(
                        controller: designationController,
                        label: "Designation",
                        icon: Icons.work_outline,
                      ),
                      const SizedBox(height: 18),
                      DropdownButtonFormField(
                        value: department,
                        decoration:
                            inputDecoration("Department",
                                Icons.apartment),
                        items: const [
                          DropdownMenuItem(
                              value: "Admin",
                              child: Text("Admin")),
                          DropdownMenuItem(
                              value: "Finance",
                              child: Text("Finance")),
                        ],
                        onChanged: (v) =>
                            setState(() => department = v!),
                      ),

                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 10,
                          children: ["Male", "Female", "Other"]
                              .map((g) => ChoiceChip(
                                    label: Text(g),
                                    selected: gender == g,
                                    selectedColor:
                                        orange.withOpacity(.2),
                                    onSelected: (_) =>
                                        setState(() =>
                                            gender = g),
                                  ))
                              .toList(),
                        ),
                      ),

                      const SizedBox(height: 18),

                      buildField(
                        controller: qualificationController,
                        label: "Qualification",
                        icon: Icons.school_outlined,
                      ),

                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orange,
                            elevation: 6,
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            "REGISTER",
                            style: TextStyle(
                              color: Colors.white,
                                fontSize: 16,
                                fontWeight:
                                    FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    ),
  );
}
}