import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/bmt_theme.dart';
import 'screens/bmt_welcome_screen.dart';
import 'screens/bmt_otp_kyc_screen.dart';
import 'screens/customer_home_sketch_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const BookMyTrucksTransporterApp());
}

class BookMyTrucksTransporterApp extends StatelessWidget {
  const BookMyTrucksTransporterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book My Trucks - Transporter',
      debugShowCheckedModeBanner: false,
      theme: bmtTheme(),
      home: const BmtWelcomeScreen(
        nextScreen: BmtOtpKycScreen(
          role: 'transporter',
          nextScreen: CustomerHomeSketchScreen(),
        ),
        appTagline: 'Book My Trucks - Transporter',
      ),
    );
  }
}
