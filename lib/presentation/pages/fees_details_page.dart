// fees details

import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart'; // <-- Fixed import for PdfPageFormat
import 'package:printing/printing.dart';
import '../../services/api_service.dart';
import 'dashboard_page.dart';

/// PAYMENT RECEIPT PAGE
class PaymentReceiptPage extends StatelessWidget {
  final String studentId;
  final String receiptNumber;
  final String transactionId;
  final double total;
  final double paid;
  final double remaining;
  final String paymentMode;
  final DateTime paymentDate;
  final DateTime dueDate;

  const PaymentReceiptPage({
    super.key,
    required this.studentId,
    required this.receiptNumber,
    required this.transactionId,
    required this.total,
    required this.paid,
    required this.remaining,
    required this.paymentMode,
    required this.paymentDate,
    required this.dueDate,
  });

  /// Generate PDF in memory
  Future<Uint8List> generatePdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  "Payment Receipt",
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 20),
                pw.Text("Receipt Number: $receiptNumber"),
                pw.Text("Transaction ID: $transactionId"),
                pw.Text("Student ID: $studentId"),
                pw.Text("Payment Mode: $paymentMode"),
                pw.Text("Total Amount: ₹${total.toStringAsFixed(2)}"),
                pw.Text("Paid Amount: ₹${paid.toStringAsFixed(2)}"),
                pw.Text("Remaining Amount: ₹${remaining.toStringAsFixed(2)}"),
                pw.Text(
                    "Payment Date: ${DateFormat('dd-MM-yyyy').format(paymentDate)}"),
                pw.Text(
                    "Next Due Date: ${DateFormat('dd-MM-yyyy').format(dueDate)}"),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 0,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const Text(
                  "Payment Receipt",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Student ID: $studentId"),
                  Text("Receipt No: $receiptNumber"),
                  Text("Transaction ID: $transactionId"),
                  Text("Payment Mode: $paymentMode"),
                  Text("Total Amount: ₹${total.toStringAsFixed(2)}"),
                  Text("Paid Amount: ₹${paid.toStringAsFixed(2)}"),
                  Text("Remaining Amount: ₹${remaining.toStringAsFixed(2)}"),
                  Text(
                      "Payment Date: ${DateFormat('dd-MM-yyyy').format(paymentDate)}"),
                  Text(
                      "Next Due Date: ${DateFormat('dd-MM-yyyy').format(dueDate)}"),
                  const SizedBox(height: 30),
                  Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        final pdfData = await generatePdf();
                        debugPrint(
                            "PDF Generated, bytes length: ${pdfData.length}");

                        // Preview PDF using Printing package
                        await Printing.layoutPdf(
                          onLayout: (format) async => pdfData,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 30),
                      ),
                      child: const Text(
                        "Generate PDF Receipt",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// FEES DETAILS PAGE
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

  List<String> paymentModes = [];
  String? paymentMode;
  bool loadingPaymentModes = true;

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

  @override
  void initState() {
    super.initState();
    transactionId = generateTransactionId();
    receiptNumber = generateReceiptNo();
    fetchPaymentModes();
  }

  Future<void> fetchPaymentModes() async {
    final modes = await APIService.getPaymentModes();
    setState(() {
      paymentModes = modes;
      if (modes.isNotEmpty) paymentMode = modes.first;
      loadingPaymentModes = false;
    });
  }

  String generateTransactionId() =>
      "TXN${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(999)}";

  String generateReceiptNo() {
    final date = DateFormat("yyyyMMdd").format(DateTime.now());
    final random = Random().nextInt(999).toString().padLeft(3, "0");
    return "RCPT$date-$random";
  }

  void calculateFinalPrice() {
    double total = double.tryParse(totalAmountController.text) ?? 0;
    double discountPercent = double.tryParse(discountController.text) ?? 0;
    double finalPrice = total - (total * discountPercent / 100);
    finalPriceController.text = finalPrice.toStringAsFixed(2);
    calculateInstallment();
  }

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

  Future<void> selectPaymentDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      paymentDateController.text = DateFormat('dd-MM-yyyy').format(picked);
      dueDateController.text =
          DateFormat('dd-MM-yyyy').format(picked.add(const Duration(days: 30)));
    }
  }

  String toISO(String date) {
    final parts = date.split("-");
    return "${parts[2]}-${parts[1]}-${parts[0]}T00:00:00.000Z";
  }

  Future<void> submitFees() async {
    if (!_formKey.currentState!.validate() || paymentMode == null) return;

    final body = {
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

    final success = await APIService.submitFees(body);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? "Fees Saved" : "Failed")),
    );

    if (success) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentReceiptPage(
            studentId: widget.studentId,
            receiptNumber: receiptNumber,
            transactionId: transactionId,
            total: double.parse(finalPriceController.text),
            paid: double.parse(paidAmountController.text),
            remaining: double.parse(remainingAmountController.text),
            paymentMode: paymentMode!,
            paymentDate:
                DateFormat('dd-MM-yyyy').parse(paymentDateController.text),
            dueDate: DateFormat('dd-MM-yyyy').parse(dueDateController.text),
          ),
        ),
      );
    }
  }

  Widget field(String label, IconData icon, TextEditingController controller,
      {TextInputType type = TextInputType.text,
      bool readOnly = false,
      Function(String)? onChanged,
      VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        readOnly: readOnly,
        onChanged: onChanged,
        onTap: onTap,
        validator: (value) =>
            (value == null || value.isEmpty) ? "Required" : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.orange),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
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
              Text("StudentId: ${widget.studentId}",
                  style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 10),
              field("Total Fees", Icons.money, totalAmountController,
                  type: TextInputType.number,
                  onChanged: (_) => calculateFinalPrice()),
              field("Discount %", Icons.percent, discountController,
                  type: TextInputType.number,
                  onChanged: (_) => calculateFinalPrice()),
              field("Final Selling Price", Icons.sell, finalPriceController,
                  readOnly: true),
              field("Installments", Icons.format_list_numbered,
                  installmentController,
                  type: TextInputType.number,
                  onChanged: (_) => calculateInstallment()),
              field("Paid Amount", Icons.payments, paidAmountController,
                  readOnly: true),
              field("Remaining Amount", Icons.calculate, remainingAmountController,
                  readOnly: true),
              field("Payment Date", Icons.calendar_today, paymentDateController,
                  readOnly: true, onTap: selectPaymentDate),
              field("Due Date", Icons.event, dueDateController, readOnly: true),
              const SizedBox(height: 15),
              loadingPaymentModes
                  ? const CircularProgressIndicator()
                  : DropdownButtonFormField<String>(
                      value: paymentMode,
                      decoration: const InputDecoration(
                        labelText: "Payment Mode",
                        prefixIcon: Icon(Icons.payment, color: Colors.orange),
                        border: OutlineInputBorder(),
                      ),
                      items: paymentModes
                          .map((mode) => DropdownMenuItem(
                                value: mode,
                                child: Text(mode),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          paymentMode = value;
                        });
                      },
                    ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: submitFees,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text("SAVE", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}