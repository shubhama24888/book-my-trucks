import 'package:flutter/material.dart';
import 'core/bmt_theme.dart';
import 'apps/transporter_app.dart';

void main() {
  runApp(MaterialApp(
    title: 'Book my Trucks - Transporter',
    debugShowCheckedModeBanner: false,
    theme: bmtTheme(),
    home: const TransporterAppScreen(),
  ));
}
