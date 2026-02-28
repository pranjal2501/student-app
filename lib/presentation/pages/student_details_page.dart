// import 'package:flutter/material.dart';

// class StudentDetailsPage extends StatelessWidget {
//   final Map<String, dynamic> student;

//   const StudentDetailsPage({super.key, required this.student});

//   Widget buildTile(String title, dynamic value) {
//     if (value == null || value.toString().isEmpty) {
//       return const SizedBox();
//     }

//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),

//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 140,
//             child: Text(
//               title,
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//           ),

//           Expanded(child: Text(value.toString())),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final enquiry = student["enquiry"] ?? {};

//     return Scaffold(
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(60),
//         child: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFFFF8C00), Color(0xFFFFB74D)],
//             ),
//           ),
//           child: AppBar(
//             title: Text(
//               "Student Details",
//               style: TextStyle(color: Colors.white),
//             ),
//             backgroundColor: Colors.transparent,
//             elevation: 0,
//             iconTheme: const IconThemeData(
//               color: Colors.white, // any color you want
//             ),
//           ),
//         ),
//       ),

//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),

//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             buildTile("Registration No", student["registration_no"]),

//             buildTile(
//               "Name",
//               "${student["fname"]} ${student["mname"]} ${student["lname"]}",
//             ),

//             buildTile("Contact", student["contact"]),

//             buildTile("Email", student["email"]),

//             buildTile("Address", student["address"]),

//             buildTile("Qualification", student["qualification"]),

//             buildTile("Course", student["requiredCourse"]),

//             buildTile("Location", student["requiredLocation"]),

//             buildTile("DOB", student["DOB"]),

//             buildTile("Gender", student["gender"]),

//             buildTile("Parent Name", student["parentName"]),

//             buildTile("Parent Contact", student["parentContact"]),

//             buildTile("Grade %", student["gradePercentage"]),

//             const Divider(),

//             const Text(
//               "Enquiry Details",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),

//             buildTile("Enquiry Number", enquiry["enquiryNumber"]),

//             buildTile("Test Score", enquiry["testScore"]),

//             buildTile("Reference", enquiry["reference"]),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class StudentDetailsPage extends StatefulWidget {
  final Map<String, dynamic> student;

  const StudentDetailsPage({super.key, required this.student});

  @override
  State<StudentDetailsPage> createState() => _StudentDetailsPageState();
}

class _StudentDetailsPageState extends State<StudentDetailsPage> {
  Map<String, dynamic>? enquiry;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadEnquiry();
  }

  /// Fetch enquiry using contact number
  Future<void> loadEnquiry() async {
    try {
      final enquiries = await APIService.getEnquiries();

      final studentContact = widget.student["contact"]?.toString().trim();

      for (var e in enquiries) {
        if (e["contact"]?.toString().trim() == studentContact) {
          enquiry = e;
          break;
        }
      }

      debugPrint("Matched enquiry: $enquiry");
    } catch (e) {
      debugPrint("Error loading enquiry: $e");
    }

    setState(() {
      loading = false;
    });
  }

  Widget buildTile(String title, dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value.toString())),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final student = widget.student;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF8C00), Color(0xFFFFB74D)],
            ),
          ),
          child: AppBar(
            title: Text(
              "Student Details",
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
          ),
        ),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildTile("Registration No", student["registration_no"]),

                  buildTile(
                    "Name",
                    "${student["fname"]} ${student["mname"]} ${student["lname"]}",
                  ),

                  buildTile("Contact", student["contact"]),
                  buildTile("Email", student["email"]),
                  buildTile("Address", student["address"]),
                  buildTile("Qualification", student["qualification"]),
                  buildTile("Course", student["requiredCourse"]),
                  buildTile("Location", student["requiredLocation"]),
                  buildTile("DOB", student["DOB"]),
                  buildTile("Gender", student["gender"]),
                  buildTile("Parent Name", student["parentName"]),
                  buildTile("Parent Contact", student["parentContact"]),
                  buildTile("Grade %", student["gradePercentage"]),

                  const Divider(),

                  const Text(
                    "Enquiry Details",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  enquiry == null
                      ? const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text("No enquiry found"),
                        )
                      : Column(
                          children: [
                            buildTile(
                                "Enquiry Number", enquiry!["enquiryNumber"]),
                            buildTile("Test Score", enquiry!["testScore"]),
                            buildTile("Reference", enquiry!["reference"]),
                          ],
                        ),
                ],
              ),
            ),
    );
  }
}