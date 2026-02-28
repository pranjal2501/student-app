import 'package:flutter/material.dart';
import 'package:student_registration_app/presentation/pages/auth/employee_login_page.dart';
import 'package:student_registration_app/presentation/pages/dashboard_page.dart';
import 'package:student_registration_app/presentation/pages/enquiry_page.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    const orangePrimary = Color(0xFFFF6B00);

    return Scaffold(
      body: Stack(
        children: [

          /// Main gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFFA040),
                  Color(0xFFFF8C42),
                  Color(0xFFFF6B00),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          /// Floating circle decoration (top)
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
            ),
          ),

          /// Floating circle decoration (bottom)
          Positioned(
            bottom: -100,
            left: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),

          /// Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  const Spacer(),
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      size: 60,
                      color: orangePrimary,
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// Title
                  const Text(
                    "Orange ITech",
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// Subtitle
                  Text(
                    "Modern platform for seamless\nstudent registration",
                    style: TextStyle(
                      fontSize: 17,
                      color: Colors.white.withOpacity(0.95),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const Spacer(),

                  /// Register Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_)=> EmployeeLoginPage()));
                      },
                      style: ElevatedButton.styleFrom(
            
                        backgroundColor: Colors.white,
                        foregroundColor: orangePrimary,
                        elevation: 12,
                        shadowColor: Colors.black26,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                      child: const Text(
                        "Login",
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  // SizedBox(height: 10,),
                  // SizedBox(
                  //   width: double.infinity,
                  //   height: 60,
                  //   child: ElevatedButton(
                  //     onPressed: () {
                  //       Navigator.push(context, MaterialPageRoute(builder: (_)=> DashboardPage()));
                  //     },
                  //     style: ElevatedButton.styleFrom(
            
                  //       backgroundColor: Colors.white,
                  //       foregroundColor: orangePrimary,
                  //       elevation: 12,
                  //       shadowColor: Colors.black26,
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(40),
                  //       ),
                  //     ),
                  //     child: const Text(
                  //       "Student Details",
                  //       style: TextStyle(
                  //         fontSize: 19,
                  //         fontWeight: FontWeight.bold,
                  //       ),
                  //     ),
                  //   ),
                  // ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}