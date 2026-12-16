import 'package:flutter/material.dart';
import 'core/bmt_theme.dart';
import 'apps/customer_app.dart';

void main() {
  runApp(MaterialApp(
    title: 'Book my Trucks - Customer',
    debugShowCheckedModeBanner: false,
    theme: bmtTheme(),
    home: const CustomerAppScreen(),
  ));
}
