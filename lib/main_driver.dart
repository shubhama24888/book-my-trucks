import 'package:flutter/material.dart';
import 'core/bmt_theme.dart';
import 'apps/driver_app.dart';

void main() {
  runApp(MaterialApp(
    title: 'Book my Trucks - Driver',
    debugShowCheckedModeBanner: false,
    theme: bmtTheme(),
    home: const DriverAppScreen(),
  ));
}
