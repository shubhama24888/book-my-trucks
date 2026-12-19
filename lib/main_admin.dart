import 'dart:async';
import 'package:flutter/material.dart';
import 'core/bmt_onboarding_flow.dart';
import 'screens/admin_home_sketch_screen.dart';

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
        homeScreen: AdminHomeSketchScreen(),
      ),
    );
  }
}
