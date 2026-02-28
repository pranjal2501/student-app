import 'package:flutter/material.dart';
import 'package:student_registration_app/presentation/widgets/buildfield.dart';
import 'package:student_registration_app/presentation/widgets/password_field_widget.dart';
import 'package:student_registration_app/services/api_service.dart';


class EmployeeRegistrationPage extends StatefulWidget {
  const EmployeeRegistrationPage({super.key});

  @override
  State<EmployeeRegistrationPage> createState() => _EmployeeRegistrationPageState();
}

class _EmployeeRegistrationPageState extends State<EmployeeRegistrationPage> {

  final _formKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final middleNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final designationController = TextEditingController();
  final mobileController = TextEditingController();

  String department = "Admin";
  String gender = "Male";

  bool otpVerified = false;

    // EMPLOYEE REGISTRATION 
Future<void> register() async {
  if (!_formKey.currentState!.validate()) return;

  final body = {
    "fname": firstNameController.text.trim(),
    "mname": middleNameController.text.trim(),
    "lname": lastNameController.text.trim(),
    "designation": designationController.text.trim(),
    "dept_id": "67c1234567890abcdef12345",
    "gender": gender,
    "qualification": "B.Tech Computer Science",
    "email": emailController.text.trim(),
    "mobileNo": mobileController.text.trim(),
    "password": passwordController.text.trim(),
  };

  bool success =await APIService.submitEmployeeRegistration(body);

  if (success) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Employee Registered Successfully ✅")),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Registration Failed ❌")),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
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
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            buildField(
                            controller: firstNameController,
                            label: "First Name",
                            icon: Icons.person_outline,
                            validator: (v) =>
                                v!.isEmpty ? "First name required" : null,
                          ),
                          const SizedBox(height: 16),
                          buildField(
                            controller: middleNameController,
                            label: "Middle Name",
                            icon: Icons.person_outline,
                            validator: (v) =>
                                v!.isEmpty ? "Middle name required" : null,
                          ),
                          const SizedBox(height: 16),
                          buildField(
                            controller: lastNameController,
                            label: "Last Name",
                            icon: Icons.person_outline,
                            validator: (v) =>
                                v!.isEmpty ? "Last name required" : null,
                          ),
                          const SizedBox(height: 16),
                          buildField(
                            controller: designationController,
                            label: "Designation",
                            icon: Icons.work_outline,
                            validator: (v) =>
                                v!.isEmpty ? "Designation required" : null,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField(
                            value: department,
                            decoration:
                                inputDecoration("Department", Icons.apartment),
                            items: const [
                              DropdownMenuItem(
                                  value: "Admin", child: Text("Admin")),
                              DropdownMenuItem(
                                  value: "Finance", child: Text("Finance")),
                            ],
                            onChanged: (v) =>
                                setState(() => department = v!),
                          ),
                
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            children: ["Male", "Female", "Other"]
                                .map(
                                  (g) => ChoiceChip(
                                    label: Text(g),
                                    selected: gender == g,
                                    selectedColor:
                                        const Color(0xFFFF6A00).withOpacity(.2),
                                    onSelected: (_) =>
                                        setState(() => gender = g),
                                  ),
                                )
                                .toList(),
                          ),
                
                          const SizedBox(height: 16),
                          buildField(
                            controller: emailController,
                            label: "Email",
                            icon: Icons.email_outlined,
                            keyboard: TextInputType.emailAddress,
                            validator: (v) {
                              if (v!.isEmpty) return "Email required";
                              if (!RegExp(
                                      r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$')
                                  .hasMatch(v)) {
                                return "Enter valid email";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          buildField(
                            controller: mobileController,
                            label: "Mobile Number",
                            icon: Icons.phone_outlined,
                            keyboard: TextInputType.phone,
                            validator: (v) =>
                                v!.length != 10 ? "Enter valid mobile" : null,
                          ),
                
                          const SizedBox(height: 16),
                          PasswordField(
                            controller: passwordController,
                            label: "Password",
                          ),
                
                          const SizedBox(height: 16),
                          PasswordField(
                            controller: confirmPasswordController,
                            label: "Confirm Password",
                            validator: (v) {
                              if (v != passwordController.text) {
                                return "Passwords do not match";
                              }
                              return null;
                            },
                          ),
                
                          const SizedBox(height: 30),
                          SizedBox(
                            height: 55,
                            child: ElevatedButton(
                              onPressed: register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF6A00),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                "REGISTER",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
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
          ),
        ),
      ),
    );
  }
}