import 'dart:async';
import 'package:flutter/material.dart';
import 'core/bmt_onboarding_flow.dart';

void main() {
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(const BookMyTrucksAdminApp());
  }, (_, __) {});
}

class BookMyTrucksAdminApp extends StatelessWidget {
  const BookMyTrucksAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book My Trucks Admin Panel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: Colors.white),
      home: const BmtEntryGate(
        roleLabel: 'Admin Panel',
        homeScreen: BmtAdminHomeScreen(),
      ),
    );
  }
}

class BmtAdminHomeScreen extends StatelessWidget {
  const BmtAdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFB71C1C),
        foregroundColor: Colors.white,
        title: const Text('Book My Trucks Admin Panel'),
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
                Icons.admin_panel_settings,
                size: 64,
                color: Color(0xFFB71C1C),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Admin Control Panel',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text('Live GPS tracking, rates, areas & blocking'),
          ],
        ),
      ),
    );
  }
}
