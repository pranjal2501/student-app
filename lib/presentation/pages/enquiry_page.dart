import 'dart:math';
import 'package:flutter/material.dart';
import 'package:student_registration_app/presentation/pages/registration_page.dart';
import 'package:student_registration_app/services/api_service.dart';

class StudentEnquiryPage extends StatefulWidget {
  const StudentEnquiryPage({super.key});

  @override
  State<StudentEnquiryPage> createState() => _StudentEnquiryPageState();
}

class _StudentEnquiryPageState extends State<StudentEnquiryPage> {
  final _formKey = GlobalKey<FormState>();

  final List<Map<String, String>> courseList = [
    {"id": "69a02a00b0d5d73310e8cbe9", "name": "Salesforce Developer"},
    {"id": "69a029e9b0d5d73310e8cbe6", "name": "Full Stack Python Developer"},
    {"id": "69a029d1b0d5d73310e8cbe3", "name": "Full Stack .NET Developer"},
    {"id": "69a029bdb0d5d73310e8cbe0", "name": "Full Stack PHP Developer"},
    {"id": "69a029a9b0d5d73310e8cbdd", "name": "Full Stack Java Developer"},
    {"id": "699fdd93691e34981911e20a", "name": "Full Stack Web Development"},
  ];

  String? selectedCourseId;

  final firstNameController = TextEditingController();
  final middleNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final contactController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final qualificationController = TextEditingController();
  final locationController = TextEditingController();
  //final employeeNameController = TextEditingController();
  final testScoreController = TextEditingController();
  final referenceController = TextEditingController();

  String? gender;

  String generateEnquiryId() {
    final random = Random();
    final time =
        DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    final rand = random.nextInt(999).toString().padLeft(3, '0');
    return "ENQ$time$rand";
  }

  String? requiredValidator(String? value) =>
      (value == null || value.isEmpty) ? "Required" : null;

  String? mobileValidator(String? value) {
    if (value == null || value.isEmpty) return "Enter mobile";
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
      return "Enter valid 10 digit mobile";
    }
    return null;
  }

  String? emailValidator(String? value) {
    if (value == null || value.isEmpty) return "Enter email";
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return "Invalid email";
    }
    return null;
  }

  Future<Map<String, dynamic>?> submitEnquiry() async {
    String enquiryId = generateEnquiryId();

    Map<String, dynamic> body = {
      "fname": firstNameController.text,
      "mname": middleNameController.text,
      "lname": lastNameController.text,
      "contact": contactController.text,
      "email": emailController.text,
      "address": addressController.text,
      "qualification": qualificationController.text,
      "requiredCourse": selectedCourseId,
      "requiredLocation": locationController.text,
      //"employeeName": employeeNameController.text,
      "testScore": int.tryParse(testScoreController.text) ?? 0,
      "reference": referenceController.text,
      "gender": gender,
      "enquiryNumber": enquiryId,
    };

    bool success = await APIService.submitEnquiry(body);
    return success ? body : null;
  }

  Widget buildField(
    String label,
    IconData icon,
    TextEditingController controller,
    String? Function(String?) validator, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        validator: validator,
        cursorColor: Colors.black,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          prefixIcon: Icon(icon, color: Colors.orange),
          labelStyle: const TextStyle(color: Colors.orange),
          floatingLabelStyle: const TextStyle(
              color: Colors.orange, fontWeight: FontWeight.w600),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
        ),
      ),
    );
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
    locationController.dispose();
    //employeeNameController.dispose();
    testScoreController.dispose();
    referenceController.dispose();
    super.dispose();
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
              gradient:
                  LinearGradient(colors: [Color(0xFFFF8C00), Color(0xFFFFB74D)]),
            ),
            child: const Center(
              child: Text(
                "Student Enquiry",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600),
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
                    buildField("First Name", Icons.person,
                        firstNameController, requiredValidator),
                    buildField("Middle Name", Icons.person_outline,
                        middleNameController, requiredValidator),
                    buildField("Last Name", Icons.person,
                        lastNameController, requiredValidator),
                    buildField("Contact", Icons.phone, contactController,
                        mobileValidator,
                        keyboard: TextInputType.number),
                    buildField("Email", Icons.email, emailController,
                        emailValidator),
                    buildField("Address", Icons.location_on,
                        addressController, requiredValidator),
                    buildField("Qualification", Icons.school,
                        qualificationController, requiredValidator),

                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedCourseId,
                          items: courseList
                              .map((c) => DropdownMenuItem(
                                    value: c["id"],
                                    child: Text(c["name"]!),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => selectedCourseId = v),
                          validator: (v) =>
                              v == null ? "Select course" : null,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            labelText: "Select Course",
                            prefixIcon: const Icon(Icons.menu_book,
                                color: Colors.orange),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                    ),

                    buildField("Location", Icons.location_city,
                        locationController, requiredValidator),

                    /*buildField("Employee Name", Icons.badge,
                        employeeNameController, requiredValidator),*/

                    buildField("Test Score", Icons.score,
                        testScoreController, requiredValidator,
                        keyboard: TextInputType.number),

                    buildField("Reference", Icons.people,
                        referenceController, requiredValidator),

                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: DropdownButtonFormField<String>(
                        value: gender,
                        items: const [
                          DropdownMenuItem(
                              value: "Male", child: Text("Male")),
                          DropdownMenuItem(
                              value: "Female", child: Text("Female")),
                          DropdownMenuItem(
                              value: "Other", child: Text("Other")),
                        ],
                        onChanged: (v) => setState(() => gender = v),
                        validator: (v) =>
                            v == null ? "Select gender" : null,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          labelText: "Gender",
                          prefixIcon:
                              const Icon(Icons.wc, color: Colors.orange),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange),
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const Center(
                                child: CircularProgressIndicator()),
                          );

                          final data = await submitEnquiry();
                          Navigator.pop(context);

                          if (data != null) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    StudentRegistrationPage(
                                        enquiryData: data),
                              ),
                            );
                          }
                        },
                        child: const Text("Go To Registration",
                            style:
                                TextStyle(fontSize: 18, color: Colors.white)),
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


/*import 'dart:math';
import 'package:flutter/material.dart';
import 'package:student_registration_app/presentation/pages/registration_page.dart';
import 'package:student_registration_app/services/api_service.dart';

class StudentEnquiryPage extends StatefulWidget {
  const StudentEnquiryPage({super.key});

  @override
  State<StudentEnquiryPage> createState() => _StudentEnquiryPageState();
}

class _StudentEnquiryPageState extends State<StudentEnquiryPage> {
  final _formKey = GlobalKey<FormState>();

  final List<Map<String, String>> courseList = [
    {"id": "69a02a00b0d5d73310e8cbe9", "name": "Salesforce Developer"},
    {"id": "69a029e9b0d5d73310e8cbe6", "name": "Full Stack Python Developer"},
    {"id": "69a029d1b0d5d73310e8cbe3", "name": "Full Stack .NET Developer"},
    {"id": "69a029bdb0d5d73310e8cbe0", "name": "Full Stack PHP Developer"},
    {"id": "69a029a9b0d5d73310e8cbdd", "name": "Full Stack Java Developer"},
    {"id": "699fdd93691e34981911e20a", "name": "Full Stack Web Development"},
  ];

  String? selectedCourseId;

  /// Controllers
  final firstNameController = TextEditingController();
  final middleNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final contactController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final qualificationController = TextEditingController();
  final locationController = TextEditingController();
  final employeeIdController = TextEditingController();
  final testScoreController = TextEditingController();
  final referenceController = TextEditingController();

  String? gender;
  List<Map<String, dynamic>> courses = [];
  String? selectedCourse;
  bool isLoading = true;

  /// Generate enquiry number
  String generateEnquiryId() {
    final random = Random();
    final time = DateTime.now().millisecondsSinceEpoch.toString().substring(7);

    final rand = random.nextInt(999).toString().padLeft(3, '0');

    return "ENQ$time$rand";
  }

  /// validators
  String? requiredValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Required";
    }
    return null;
  }

  String? mobileValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Enter mobile";
    }

    if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
      return "Enter valid 10 digit mobile";
    }

    return null;
  }

  String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Enter email";
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return "Invalid email";
    }

    return null;
  }

  /// submit enquiry
  Future<Map<String, dynamic>?> submitEnquiry() async {
    String enquiryId = generateEnquiryId();

    Map<String, dynamic> body = {
      "fname": firstNameController.text,
      "mname": middleNameController.text,
      "lname": lastNameController.text,

      "contact": contactController.text,

      "email": emailController.text,

      "address": addressController.text,

      "qualification": qualificationController.text,

      "requiredCourse": selectedCourseId,

      "requiredLocation": locationController.text,

      "eid": employeeIdController.text,

      "testScore": int.tryParse(testScoreController.text) ?? 0,

      "reference": referenceController.text,

      "gender": gender,

      "enquiryNumber": enquiryId,
    };

    bool success = await APIService.submitEnquiry(body);

    if (success) {
      return body;
    }

    return null;
  }

  /// reusable field
  Widget buildField(
    String label,
    IconData icon,
    TextEditingController controller,
    String? Function(String?) validator, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        validator: validator,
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
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // loadCourses();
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
    locationController.dispose();
    employeeIdController.dispose();
    testScoreController.dispose();
    referenceController.dispose();

    super.dispose();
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
                "Student Enquiry",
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
                      requiredValidator,
                    ),

                    buildField(
                      "Middle Name",
                      Icons.person_outline,
                      middleNameController,
                      requiredValidator,
                    ),

                    buildField(
                      "Last Name",
                      Icons.person,
                      lastNameController,
                      requiredValidator,
                    ),

                    buildField(
                      "Contact",
                      Icons.phone,
                      contactController,
                      mobileValidator,
                      keyboard: TextInputType.number,
                    ),

                    buildField(
                      "Email",
                      Icons.email,
                      emailController,
                      emailValidator,
                    ),

                    buildField(
                      "Address",
                      Icons.location_on,
                      addressController,
                      requiredValidator,
                    ),

                    buildField(
                      "Qualification",
                      Icons.school,
                      qualificationController,
                      requiredValidator,
                    ),

                    // COURSE DROPDOWN (SAFE VERSION)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: DropdownButtonFormField<String>(
                        value: selectedCourseId,

                        items: courseList.map((course) {
                          return DropdownMenuItem<String>(
                            value: course["id"],
                            child: Text(course["name"]!),
                          );
                        }).toList(),

                        onChanged: (value) {
                          setState(() {
                            selectedCourseId = value;
                          });
                        },

                        validator: (value) =>
                            value == null ? "Select course" : null,

                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          labelText: "Select Course",

                          labelStyle: const TextStyle(color: Colors.orange),
                          floatingLabelStyle: const TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),

                          prefixIcon: const Icon(
                            Icons.menu_book,
                            color: Colors.orange,
                          ),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    buildField(
                      "Location",
                      Icons.location_city,
                      locationController,
                      requiredValidator,
                    ),

                    buildField(
                      "Employee ID",
                      Icons.badge,
                      employeeIdController,
                      requiredValidator,
                      keyboard: TextInputType.number,
                    ),

                    buildField(
                      "Test Score",
                      Icons.score,
                      testScoreController,
                      requiredValidator,
                      keyboard: TextInputType.number,
                    ),

                    buildField(
                      "Reference",
                      Icons.people,
                      referenceController,
                      requiredValidator,
                    ),

                    const SizedBox(height: 15),

                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: DropdownButtonFormField<String>(
                        value: gender,
                        items: const [
                          DropdownMenuItem(value: "Male", child: Text("Male")),
                          DropdownMenuItem(
                            value: "Female",
                            child: Text("Female"),
                          ),
                          DropdownMenuItem(
                            value: "Other",
                            child: Text("Other"),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            gender = value;
                          });
                        },
                        validator: (value) =>
                            value == null ? "Select gender" : null,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          labelText: "Gender",
                          labelStyle: const TextStyle(color: Colors.orange),
                          floatingLabelStyle: const TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                          prefixIcon: const Icon(
                            Icons.wc,
                            color: Colors.orange,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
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

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );

                          final data = await submitEnquiry();

                          // ignore: use_build_context_synchronously
                          Navigator.pop(context);

                          if (data != null) {
                            Navigator.pushReplacement(
                              // ignore: use_build_context_synchronously
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    StudentRegistrationPage(enquiryData: data),
                              ),
                            );
                          }
                        },

                        child: const Text(
                          "Go To Registration",
                          style: TextStyle(fontSize: 18, color: Colors.white),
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
}*/
