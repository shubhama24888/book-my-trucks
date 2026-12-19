import 'dart:async';
import 'package:flutter/material.dart';
import 'core/bmt_onboarding_flow.dart';

void main() {
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(const BookMyTrucksDriverApp());
  }, (_, __) {});
}

class BookMyTrucksDriverApp extends StatelessWidget {
  const BookMyTrucksDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book My Trucks Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: Colors.white),
      home: const BmtEntryGate(
        roleLabel: 'Driver',
        homeScreen: BmtDriverHomeScreen(),
      ),
    );
  }
}

class BmtDriverHomeScreen extends StatelessWidget {
  const BmtDriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        title: const Text('Book My Trucks Driver'),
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
              errorBuilder: (_, __, ___) => const Icon(
                Icons.local_shipping,
                size: 64,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Driver Duty Console',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text('Light vehicle direct loads & heavy vehicle trips'),
          ],
        ),
      ),
    );
  }
}
