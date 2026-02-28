import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OTPVerificationPage extends StatefulWidget {
  const OTPVerificationPage({super.key});

  @override
  State<OTPVerificationPage> createState() =>
      _OTPVerificationPageState();
}

class _OTPVerificationPageState extends State<OTPVerificationPage> {

  final List<TextEditingController> controllers =
      List.generate(4, (_) => TextEditingController());

  int secondsRemaining = 150; 
  Timer? timer;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (secondsRemaining == 0) {
        timer?.cancel();
      } else {
        setState(() => secondsRemaining--);
      }
    });
  }

  String get timeText {
    int m = secondsRemaining ~/ 60;
    int s = secondsRemaining % 60;
    return "$m:${s.toString().padLeft(2, '0')}";
  }

  void verifyOtp() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Success"),
        content: const Text("OTP Verified Successfully"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, true);
            },
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  void resendOtp(){}

  Widget otpBox(int index) {
    return SizedBox(
      width: 55,
      child: TextField(
        controller: controllers[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly
        ],
        maxLength: 1,
        decoration: const InputDecoration(counterText: ""),
        onChanged: (value) {
          if (value.isNotEmpty && index < 3) {
            FocusScope.of(context).nextFocus();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF6A00);

    return Scaffold(
      backgroundColor: Colors.white,
     body: SafeArea(
  child: Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: orange.withOpacity(.1),
            ),
            child: const Icon(Icons.lock_clock,
                size: 50, color: orange),
          ),

          const SizedBox(height: 20),

          const Text(
            "Verify OTP",
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),
          const Text(
            "Enter the 4-digit code sent to your mobile",
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 30),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
            children: List.generate(4, otpBox),
          ),

          const SizedBox(height: 25),

          Text(
            "Resend in $timeText",
            style: const TextStyle(
                fontWeight: FontWeight.w600),
          ),

          TextButton(
            onPressed:
                secondsRemaining == 0 ? resendOtp : null,
            child: const Text("Resend OTP"),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: verifyOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(14),
                ),
              ),
              child: const Text("VERIFY OTP"),
            ),
          )
        ],
      ),
    ),
  ),
)
    );
  }
}