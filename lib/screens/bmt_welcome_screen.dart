import 'dart:async';
import 'package:flutter/material.dart';

class BmtWelcomeScreen extends StatefulWidget {
  final Widget nextScreen;
  final String appTagline;
  final String logoAssetPath;

  const BmtWelcomeScreen({
    super.key,
    required this.nextScreen,
    this.appTagline = 'Tarakki Ka Naya Tareeka',
    this.logoAssetPath = 'assets/images/bmt_logo.png',
  });

  @override
  State<BmtWelcomeScreen> createState() => _BmtWelcomeScreenState();
}

class _BmtWelcomeScreenState extends State<BmtWelcomeScreen> {
  static const Color brandPurple = Color(0xFF3B0D3B);

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => widget.nextScreen),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brandPurple,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 22,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Image.asset(
                    widget.logoAssetPath,
                    height: 92,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  height: 1.2,
                  width: 200,
                  color: Colors.white.withOpacity(0.65),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.appTagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
