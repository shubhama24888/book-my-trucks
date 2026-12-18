import 'package:flutter/material.dart';
import 'core/bmt_theme.dart';
import 'screens/bmt_welcome_screen.dart';
import 'screens/customer_home_sketch_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BookMyTrucksCustomerApp());
}

class BookMyTrucksCustomerApp extends StatelessWidget {
  const BookMyTrucksCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book My Trucks - Customer',
      debugShowCheckedModeBanner: false,
      theme: bmtTheme(),
      home: const BmtWelcomeScreen(
        nextScreen: CustomerHomeSketchScreen(),
        appTagline: 'Book My Trucks - User',
      ),
    );
  }
}
