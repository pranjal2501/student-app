import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:student_registration_app/presentation/pages/dashboard_page.dart';
import '../../services/api_service.dart';

class FeesDetailsPage extends StatefulWidget {
  final String studentId;
final String registrationNo;

const FeesDetailsPage({
  super.key,
  required this.studentId,
  required this.registrationNo,
});

  @override
  State<FeesDetailsPage> createState() => _FeesDetailsPageState();
}

class _FeesDetailsPageState extends State<FeesDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  /// payment modes (must match backend enum EXACTLY)
  final List<String> paymentModes = ["CASH", "UPI", "CARD", "NET_BANKING"];

  String paymentMode = "CASH";

  /// fetched studentId
  // String studentId = "";

  bool loadingStudent = true;

  final totalAmountController = TextEditingController();
  final discountController = TextEditingController();
  final finalPriceController = TextEditingController();
  final installmentController = TextEditingController();
  final paidAmountController = TextEditingController();
  final remainingAmountController = TextEditingController();
  final paymentDateController = TextEditingController();
  final dueDateController = TextEditingController();

  String transactionId = "";
  String receiptNumber = "";

  /// FETCH STUDENT ID FROM REGISTRATION NO
  // Future<void> fetchStudentId() async {
  //   try {
  //     print("RegistrationNo received: ${widget.registrationNo}");

  //     final url =
  //         "https://registrationapp-aupr.onrender.com/api/registration/registration/${widget.registrationNo}";

  //     print("Calling URL: $url");

  //     final response = await http.get(Uri.parse(url));

  //     print("Status: ${response.statusCode}");
  //     print("Body: ${response.body}");

  //     if (response.statusCode == 200) {
  //       final json = jsonDecode(response.body);

  //       if (json["success"] == true &&
  //           json["data"] != null &&
  //           json["data"].isNotEmpty) {
  //         studentId = json["data"][0]["_id"];

  //         print("StudentId fetched successfully: $studentId");
  //       } else {
  //         print("Student not found in API");
  //       }
  //     } else {
  //       print("API call failed");
  //     }
  //   } catch (e) {
  //     print("ERROR fetching studentId: $e");
  //   }

  //   setState(() {
  //     loadingStudent = false;
  //   });
  // }

  /// generate transaction id
  String generateTransactionId() {
    final random = Random();
    return "TXN${DateTime.now().millisecondsSinceEpoch}${random.nextInt(999)}";
  }

  /// generate receipt number
  String generateReceiptNo() {
    final date = DateFormat("yyyyMMdd").format(DateTime.now());
    final random = Random().nextInt(999).toString().padLeft(3, "0");
    return "RCPT$date-$random";
  }

  /// calculate final price
  void calculateFinalPrice() {
    double total = double.tryParse(totalAmountController.text) ?? 0;

    double discountPercent = double.tryParse(discountController.text) ?? 0;

    double discountAmount = total * discountPercent / 100;

    double finalPrice = total - discountAmount;

    finalPriceController.text = finalPrice.toStringAsFixed(2);

    calculateInstallment();
  }

  /// calculate installment
  void calculateInstallment() {
    double finalPrice = double.tryParse(finalPriceController.text) ?? 0;

    int installments = int.tryParse(installmentController.text) ?? 0;

    if (installments > 0) {
      double paid = finalPrice / installments;

      double remaining = finalPrice - paid;

      paidAmountController.text = paid.toStringAsFixed(2);

      remainingAmountController.text = remaining.toStringAsFixed(2);
    }
  }

  /// date picker
  Future<void> selectPaymentDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      paymentDateController.text = DateFormat('dd-MM-yyyy').format(picked);

      dueDateController.text = DateFormat(
        'dd-MM-yyyy',
      ).format(picked.add(const Duration(days: 30)));
    }
  }

  /// convert to ISO
  String toISO(String date) {
    final parts = date.split("-");

    return "${parts[2]}-${parts[1]}-${parts[0]}T00:00:00.000Z";
  }

  Widget field(
    String label,
    IconData icon,
    TextEditingController controller, {

    bool readOnly = false,
    Function(String)? onChanged,
    VoidCallback? onTap,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),

      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: type,
        onChanged: onChanged,
        onTap: onTap,

        validator: (v) => v == null || v.isEmpty ? "Enter $label" : null,

        decoration: InputDecoration(
          labelText: label,

          prefixIcon: Icon(icon, color: Colors.orange),

          filled: true,

          fillColor: Colors.grey.shade100,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),

            borderSide: BorderSide.none,
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),

            borderSide: const BorderSide(color: Colors.orange),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    print("INIT registrationNo: ${widget.registrationNo}");

    transactionId = generateTransactionId();

    receiptNumber = generateReceiptNo();

    // studentId = widget.studentId;
  }

  /// SUBMIT
  Future<void> submitFees() async {
    if (!_formKey.currentState!.validate()) return;

    // if (studentId.isEmpty) {
    //   ScaffoldMessenger.of(
    //     context,
    //   ).showSnackBar(const SnackBar(content: Text("Student not loaded")));

    //   return;
    // }

    Map<String, dynamic> body = {
      "studentId": widget.studentId,

      "employeeId": 101,

      "remainingAmount": double.parse(remainingAmountController.text),

      "installmentNo": int.parse(installmentController.text),

      "paidAmount": double.parse(paidAmountController.text),

      "actualFees": double.parse(totalAmountController.text),

      "discount": double.parse(discountController.text),

      "discountPercentage": double.parse(discountController.text),

      "finalSellingPrice": double.parse(finalPriceController.text),

      "total": double.parse(finalPriceController.text),

      "statementDate": toISO(paymentDateController.text),

      "dueDate": toISO(dueDateController.text),

      "currentDate": DateTime.now().toIso8601String(),

      "modeOfPayment": paymentMode,

      "transactionId": transactionId,

      "receiptNumber": receiptNumber,
    };

    print("Submitting body:");
    print(body);

    bool success = await APIService.submitFees(body);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(success ? "Fees Saved" : "Failed")));

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DashboardPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fees Entry", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.orange,
      ),

      body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Form(
                key: _formKey,

                child: Column(
                  children: [
                    /// debug visible
                    Text(
                      "StudentId: ${widget.studentId}",
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 10),

                    field(
                      "Total Fees",
                      Icons.money,
                      totalAmountController,
                      type: TextInputType.number,
                      onChanged: (_) => calculateFinalPrice(),
                    ),

                    field(
                      "Discount %",
                      Icons.percent,
                      discountController,
                      type: TextInputType.number,
                      onChanged: (_) => calculateFinalPrice(),
                    ),

                    field(
                      "Final Selling Price",
                      Icons.sell,
                      finalPriceController,
                      readOnly: true,
                    ),

                    field(
                      "Installments",
                      Icons.format_list_numbered,
                      installmentController,
                      type: TextInputType.number,
                      onChanged: (_) => calculateInstallment(),
                    ),

                    field(
                      "Paid Amount",
                      Icons.payments,
                      paidAmountController,
                      readOnly: true,
                    ),

                    field(
                      "Remaining Amount",
                      Icons.calculate,
                      remainingAmountController,
                      readOnly: true,
                    ),

                    field(
                      "Payment Date",
                      Icons.calendar_today,
                      paymentDateController,
                      readOnly: true,
                      onTap: selectPaymentDate,
                    ),

                    field(
                      "Due Date",
                      Icons.event,
                      dueDateController,
                      readOnly: true,
                    ),

                    DropdownButtonFormField<String>(
                      value: paymentMode,

                      decoration: const InputDecoration(
                        labelText: "Payment Mode",
                        prefixIcon: Icon(Icons.payment, color: Colors.orange),
                      ),

                      items: paymentModes
                          .map(
                            (mode) => DropdownMenuItem(
                              value: mode,
                              child: Text(mode),
                            ),
                          )
                          .toList(),

                      onChanged: (value) {
                        setState(() {
                          paymentMode = value!;
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: submitFees,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),

                      child: const Text(
                        "SAVE",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
