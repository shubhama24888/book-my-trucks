import 'dart:async';
import 'package:flutter/material.dart';
import 'core/bmt_onboarding_flow.dart';
import 'screens/driver_home_sketch_screen.dart';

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
        homeScreen: DriverHomeSketchScreen(),
      ),
    );
  }
}
