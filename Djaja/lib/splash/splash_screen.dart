import 'package:flutter/material.dart';
import 'package:djaj/views/auth/SignupScreen.dart'; // بدّل الإسم حسب مشروعك

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SignupScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // تقدر تبدل اللون
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/logo.png',
            width: 100,
  height: 100,
  ), // لوجو
            // const SizedBox(height: 20),
            // const CircularProgressIndicator(), // دائرة ديال لودينغ
          ],
        ),
      ),
    );
  }
}
