import 'dart:math';
import 'package:flutter/material.dart';
import 'package:student_registration_app/presentation/pages/fees_details_page.dart';
import 'package:student_registration_app/services/api_service.dart';

class StudentRegistrationPage extends StatefulWidget {
  final Map<String, dynamic> enquiryData;

  const StudentRegistrationPage({super.key, required this.enquiryData});

  @override
  State<StudentRegistrationPage> createState() =>
      _StudentRegistrationPageState();
}

class _StudentRegistrationPageState extends State<StudentRegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  // non editable controllers
  late TextEditingController firstNameController;
  late TextEditingController middleNameController;
  late TextEditingController lastNameController;
  late TextEditingController contactController;
  late TextEditingController emailController;
  late TextEditingController addressController;
  late TextEditingController qualificationController;
  late TextEditingController courseController;
  late TextEditingController locationController;
  //late TextEditingController employeeIdController;

  // editable controllers
  final parentNameController = TextEditingController();
  final parentContactController = TextEditingController();
  final parentOccupationController = TextEditingController();
  final percentageController = TextEditingController();
  final photoController = TextEditingController();
  final signatureController = TextEditingController();
  final studentIdController = TextEditingController();

  DateTime? selectedDOB;
  String? studentId;
  String registration_no = "";

  /// Generate registration number
  String generateRegistrationNumber() {
    final random = Random();

    final date =
        "${DateTime.now().year}"
        "${DateTime.now().month.toString().padLeft(2, '0')}"
        "${DateTime.now().day.toString().padLeft(2, '0')}";

    final rand = random.nextInt(999).toString().padLeft(3, '0');

    return "STU$date$rand";
  }

  /// Submit registration
  Future<bool> submitRegistration() async {
    Map<String, dynamic> body = {
      "registration_no": registration_no,
      "studentId": "69835ce99112682ff9b0543d",
      "fname": firstNameController.text,
      "mname": middleNameController.text,
      "lname": lastNameController.text,

      "contact": contactController.text,
      "email": emailController.text,

      "address": addressController.text,

      "qualification": qualificationController.text,

      "courseId": widget.enquiryData["requiredCourse"],

      "requiredLocation": locationController.text,

      /*"eid": "69a2bda33f143fae5cd4a1df",*/

      "gender": widget.enquiryData["gender"],

      "enquiryNumber": widget.enquiryData["enquiryNumber"],

      "DOB": selectedDOB?.toIso8601String(),

      "parentName": parentNameController.text,

      "parentContact": parentContactController.text,

      "parentOccupation": parentOccupationController.text,

      "gradePercentage": double.tryParse(percentageController.text) ?? 0,

      "photo": photoController.text,

      "signature": signatureController.text,
    };
    studentId = studentIdController.text;

    debugPrint(body.toString());

    return await APIService.submitRegistration(body);
  }

  @override
  void initState() {
    super.initState();
    registration_no = generateRegistrationNumber();

    /// autofill from enquiry page
    firstNameController = TextEditingController(
      text: widget.enquiryData["fname"],
    );

    middleNameController = TextEditingController(
      text: widget.enquiryData["mname"],
    );

    lastNameController = TextEditingController(
      text: widget.enquiryData["lname"],
    );

    contactController = TextEditingController(
      text: widget.enquiryData["contact"],
    );

    emailController = TextEditingController(text: widget.enquiryData["email"]);

    addressController = TextEditingController(
      text: widget.enquiryData["address"],
    );

    qualificationController = TextEditingController(
      text: widget.enquiryData["qualification"],
    );

    courseController = TextEditingController(
      text: widget.enquiryData["courseName"],
    );

    locationController = TextEditingController(
      text: widget.enquiryData["requiredLocation"],
    );

    /*employeeIdController = TextEditingController(
      text: widget.enquiryData["eid"],
    );*/
  }

  @override
  void dispose() {
    firstNameController.dispose();
    middleNameController.dispose();
    lastNameController.dispose();
    contactController.dispose();
    emailController.dispose();
    addressController.dispose();
    qualificationController.dispose();
    courseController.dispose();
    locationController.dispose();
    //employeeIdController.dispose();

    parentNameController.dispose();
    parentContactController.dispose();
    parentOccupationController.dispose();
    percentageController.dispose();
    photoController.dispose();
    signatureController.dispose();
    studentIdController.dispose();

    super.dispose();
  }

  /// validators
  String? requiredValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Required";
    }

    return null;
  }

  /// reusable field
  Widget buildField(
    String label,
    IconData icon,
    TextEditingController controller,
    bool readOnly,
    String? Function(String?) validator, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),

      child: TextFormField(
        controller: controller,

        readOnly: readOnly,

        validator: validator,

        keyboardType: keyboard,

        cursorColor: Colors.black,

        decoration: InputDecoration(
          labelStyle: const TextStyle(color: Colors.orange),

          floatingLabelStyle: const TextStyle(
            color: Colors.orange,
            fontWeight: FontWeight.w600,
          ),

          filled: true,

          fillColor: Colors.grey.shade100,

          labelText: label,

          prefixIcon: Icon(icon, color: Colors.orange),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Future<void> pickDOB() async {
    DateTime now = DateTime.now();

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18),
      firstDate: DateTime(1950),
      lastDate: now,
    );

    if (picked != null) {
      setState(() {
        selectedDOB = picked;
      });
    }
  }

  Widget buildDOBField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),

      child: GestureDetector(
        onTap: pickDOB,

        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),

          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),

          child: Row(
            children: [
              const Icon(Icons.calendar_today, color: Colors.orange),

              const SizedBox(width: 10),

              Text(
                selectedDOB == null
                    ? "Select DOB"
                    : "${selectedDOB!.day}/"
                          "${selectedDOB!.month}/"
                          "${selectedDOB!.year}",
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 35, bottom: 10),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF8C00), Color(0xFFFFB74D)],
              ),
            ),
            child: const Center(
              child: Text(
                "Student Registration",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Form(
                key: _formKey,

                child: Column(
                  children: [
                    buildField(
                      "First Name",
                      Icons.person,
                      firstNameController,
                      true,
                      requiredValidator,
                    ),

                    buildField(
                      "Middle Name",
                      Icons.person_outline,
                      middleNameController,
                      true,
                      requiredValidator,
                    ),

                    buildField(
                      "Last Name",
                      Icons.person,
                      lastNameController,
                      true,
                      requiredValidator,
                    ),

                    buildField(
                      "Contact",
                      Icons.phone,
                      contactController,
                      true,
                      requiredValidator,
                    ),

                    buildField(
                      "Email",
                      Icons.email,
                      emailController,
                      true,
                      requiredValidator,
                    ),

                    buildField(
                      "Address",
                      Icons.location_on,
                      addressController,
                      true,
                      requiredValidator,
                    ),

                    buildField(
                      "Qualification",
                      Icons.school,
                      qualificationController,
                      true,
                      requiredValidator,
                    ),

                    buildField(
                      "Location",
                      Icons.location_city,
                      locationController,
                      true,
                      requiredValidator,
                    ),
/*
                    buildField(
                      "Employee ID",
                      Icons.badge,
                      employeeIdController,
                      true,
                      requiredValidator,
                    ),
*/
                    buildDOBField(),

                    buildField(
                      "Parent Name",
                      Icons.person,
                      parentNameController,
                      false,
                      requiredValidator,
                    ),

                    buildField(
                      "Parent Contact",
                      Icons.phone,
                      parentContactController,
                      false,
                      requiredValidator,
                    ),

                    buildField(
                      "Parent Occupation",
                      Icons.work,
                      parentOccupationController,
                      false,
                      requiredValidator,
                    ),

                    buildField(
                      "Percentage",
                      Icons.percent,
                      percentageController,
                      false,
                      requiredValidator,
                    ),

                    buildField(
                      "Photo",
                      Icons.image,
                      photoController,
                      false,
                      requiredValidator,
                    ),

                    buildField(
                      "Signature",
                      Icons.edit,
                      signatureController,
                      false,
                      requiredValidator,
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 55,

                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),

                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;

                          if (selectedDOB == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Select DOB")),
                            );
                            return;
                          }

                          /// 1 submit registration
                          bool success = await submitRegistration();

                          if (!success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Registration Failed"),
                              ),
                            );
                            return;
                          }

                          /// 2 fetch studentId using registration_no
                          debugPrint(registration_no);
                          String? fetchedStudentId =
                              await APIService.getStudentIdByRegistrationNo(
                                registration_no,
                              );

                          if (fetchedStudentId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Student ID fetch failed"),
                              ),
                            );
                            return;
                          }

                          /// 3 navigate and pass studentId directly
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FeesDetailsPage(
                                studentId: fetchedStudentId,
                                registrationNo: registration_no,
                              ),
                            ),
                          );
                        },

                        child: const Text(
                          "Register",
                          style: TextStyle(color: Colors.white, fontSize: 18),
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
