import 'package:flutter/material.dart';
import 'package:student_registration_app/presentation/pages/enquiry_page.dart';
import 'package:student_registration_app/presentation/widgets/appbar.dart';
import '../../services/api_service.dart';
import 'student_details_page.dart';

class DashboardPage extends StatefulWidget {
   DashboardPage({super.key});


  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Map<String, dynamic>> students = [];
  bool loading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    final registrations = await APIService.getRegistrations();
    final enquiries = await APIService.getEnquiries();

  

    /// merge enquiry into registration using eid or courseId
    for (var reg in registrations) {
      final enquiry = enquiries.firstWhere(
        (e) => e["eid"] == reg["eid"] || e["courseName"] == reg["courseId"],
        orElse: () => {},
      );

      reg["enquiry"] = enquiry;
    }

    setState(() {
      students = registrations;
      loading = false;
    });
  }

Future<void> searchByRegistrationNo() async {
    final regNo = _searchController.text.trim();
    if (regNo.isEmpty) return;

    setState(() => loading = true);

    final result =
        await APIService.getStudentByRegistrationNo(regNo);

    if (result != null) {
      Map<String, dynamic> studentData;

      if (result.containsKey("data")) {
        studentData = result["data"];
      } else {
        studentData = result;
      }

      setState(() {
        students = [studentData];
        loading = false;
      });
    } else {
      setState(() {
        students = [];
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Student not found")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: customAppBar(context, title: "Dashboard"),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];

                final name = "${student["fname"]} ${student["lname"]}";

                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: Colors.orange, width: 1.5),
                  ),
                  margin: const EdgeInsets.only(bottom: 16),

                  child: Padding(
                    padding: const EdgeInsets.all(16),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Reg No: ${student["registration_no"]}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(name, style: const TextStyle(fontSize: 16)),

                        const SizedBox(height: 12),

                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      StudentDetailsPage(student: student),
                                ),
                              );
                            },
                            child: const Text(
                              "View Details",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_)=>const StudentEnquiryPage()));
        },
      ),
    );
  }
}
