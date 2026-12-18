import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
    };
    runApp(const BmtTestApp());
  }, (error, stack) {});
}

class BmtTestApp extends StatelessWidget {
  const BmtTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book My Trucks User',
      theme: ThemeData(scaffoldBackgroundColor: Colors.white),
      home: const BmtSafeHome(),
    );
  }
}

class BmtSafeHome extends StatelessWidget {
  const BmtSafeHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/bmt_logo.png',
                height: 140,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.local_shipping,
                  size: 80,
                  color: Color(0xFF2D1B4E),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Book My Trucks User',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Startup OK'),
            ],
          ),
        ),
      ),
    );
  }
}
