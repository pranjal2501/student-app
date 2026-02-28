import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:student_registration_app/services/session_manager.dart';

class APIService {
  static const baseUrl = "https://registrationapp-aupr.onrender.com/api";

  static Future<bool> submitFees(Map<String, dynamic> body) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/fees"),

        headers: {"Content-Type": "application/json"},

        body: jsonEncode(body),
      );

      debugPrint(res.body);

      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      debugPrint(e.toString());

      return false;
    }
  }

  static Future<bool> submitEnquiry(
    Map<String, dynamic> body) async {
  try {

    final eid = await SessionManager.getEmployeeId();

    if (eid == null) {
      debugPrint("Employee ID not found");
      return false;
    }

    body["eid"] = eid; 

    final response = await http.post(
      Uri.parse("$baseUrl/enquiries"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    return response.statusCode == 200 ||
        response.statusCode == 201;

  } catch (e) {
    debugPrint(e.toString());
    return false;
  }
}

static Future<bool> submitRegistration(
    Map<String, dynamic> body) async {

  try {

    final eid = await SessionManager.getEmployeeId();

    if (eid == null) {
      debugPrint("Employee ID missing");
      return false;
    }

    body["eid"] = eid; 

    final response = await http.post(
      Uri.parse("$baseUrl/registration"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    print(response.body);

    return response.statusCode == 200 ||
        response.statusCode == 201;

  } catch (e) {
    debugPrint(e.toString());
    return false;
  }
}




/*
  static Future<bool> submitEnquiry(Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/enquiries"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        // debugPrint("Failed: ${response.body}");
        return false;
      }
    } catch (e) {
      // debugPrint("Error: $e");
      return false;
    }
  }*/
/*
  static Future<bool> submitRegistration(Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/registration"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      print(response.body);

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }*/

  static Future<List<Map<String, dynamic>>?> getCourses() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/courses"));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List courses = decoded["data"];
        return courses.cast<Map<String, dynamic>>();
      } else {
        debugPrint("Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      debugPrint(e.toString());
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> getRegistrations() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/registration"));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(decoded["data"]);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
    return [];
  }

  static Future<List<Map<String, dynamic>>> getEnquiries() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/enquiries"));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(decoded["data"]);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
    return [];
  }

  static Future<Map<String, dynamic>?> getFeesByStudentId(
    String studentId,
  ) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/fees"));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        final List feesList = decoded["data"];

        final fees = feesList.firstWhere(
          (f) => f["studentId"] == studentId,
          orElse: () => null,
        );

        return fees;
      }

      return null;
    } catch (e) {
      debugPrint(e.toString());
      return null;
    }
  }

  //api service of payment selection

static Future<List<String>> getPaymentModes() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/fees/payment-modes"),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded["success"] == true) {
          return List<String>.from(decoded["data"]);
        }
      }

      return [];
    } catch (e) {
      debugPrint("Payment modes error: $e");
      return [];
    }
  }

  static Future<String?> getStudentIdByRegistrationNo(String regNo) async {
    final url =
        "https://registrationapp-aupr.onrender.com/api/registration/registration/$regNo";

    final response = await http.get(Uri.parse(url));

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      print("JSON DATA $json");
      if (json == null) {
        print("JSON is null");
        return null;
      }

      if (json["success"] != true) {
        print("API success false");
        return null;
      }

      if (json["data"] == null) {
        print("DATA is null");
        return null;
      }

      final studentId = json["data"]["_id"];
      debugPrint(studentId);
      if (studentId == null) {
        print("DATA empty");
      }
      return studentId;
    }

    return null;
  }

  static Future<Map<String, dynamic>> employeeLogin(Map<String,dynamic> body) async {
    try {
      final res = await http.post(Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      debugPrint("LOGIN RESPONSE: ${res.body}");
      final decoded = jsonDecode(res.body);

      if (res.statusCode == 200 || res.statusCode == 201) {
        return {
          "success": decoded["success"] ?? true,
          "message": decoded["message"],
          "data": decoded["data"],
        };
      }
      return {
        "success": false,
        "message": decoded["message"] ?? "Login failed",
        "data": null,
      };

    } catch (e) {
      debugPrint("LOGIN ERROR: $e");
      //can comment out 
      return {
        "success": false,
        "message": "Something went wrong",
        "data": null,
      };
    }
  }
  
  static Future<bool> submitEmployeeRegistration(
      Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse("https://registrationapp-aupr.onrender.com/api/empReg"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      debugPrint("Employee Reg Response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        debugPrint(
            "Employee Registration Failed: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      debugPrint("Employee Registration Error: $e");
      return false;
    }
  }
static Future<Map<String, dynamic>?> 
    getStudentByRegistrationNo(String registrationNo) async {
  try {
    final response = await http.get(
      Uri.parse(
          "https://registrationapp-aupr.onrender.com/api/registration/registration/$registrationNo"),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return null;
    }
  } catch (e) {
    debugPrint("Search Error: $e");
    return null;
  }
}


}

