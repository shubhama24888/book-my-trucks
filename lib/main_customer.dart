import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/bmt_onboarding_flow.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {
    // अगर Firebase init में दिक्कत आए तो BmtEntryGate अपना fallback/चेक संभालेगा
  }

  runZonedGuarded(() {
    runApp(const BookMyTrucksCustomerApp());
  }, (_, __) {});
}

class BookMyTrucksCustomerApp extends StatelessWidget {
  const BookMyTrucksCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book My Trucks User',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: Colors.white),
      home: const BmtEntryGate(
        roleLabel: 'Customer',
        homeScreen: BmtRoleHomeScreen(
          title: 'Book My Trucks User',
          subtitle: 'Light vehicles to heavy trucks booking ready',
          accentColor: Color(0xFF2D1B4E),
        ),
      ),
    );
  }
}

class BmtRoleHomeScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accentColor;

  const BmtRoleHomeScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              'assets/images/bmt_logo.png',
              height: 90,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(
                Icons.local_shipping,
                size: 64,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(subtitle),
          ],
        ),
      ),
    );
  }
}
