import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:shared_preferences/shared_preferences.dart' as sp;

const SystemUiOverlayStyle _bmtLightStatusOverlay = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  systemNavigationBarColor: Colors.white,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarIconBrightness: Brightness.dark,
);

const String _bmtWebClientId =
    '911972950907-acl2i4pfnsp0dnsuhsnff3k2n3t0uik.apps.googleusercontent.com';

class BmtLanguageController {
  static final ValueNotifier<String> lang = ValueNotifier<String>('en');

  static Future<void> load() async {
    final prefs = await sp.SharedPreferences.getInstance();
    lang.value = prefs.getString('bmt_lang') ?? 'en';
  }

  static Future<void> setLang(String code) async {
    lang.value = code;
    final prefs = await sp.SharedPreferences.getInstance();
    await prefs.setString('bmt_lang', code);
  }
}

class BmtProfileStore {
  static Future<void> saveGoogleProfile(
    String roleLabel, {
    String? name,
    String? email,
  }) async {
    final prefs = await sp.SharedPreferences.getInstance();
    if (name != null && name.trim().isNotEmpty) {
      await prefs.setString('bmt_user_name_$roleLabel', name.trim());
    }
    if (email != null && email.trim().isNotEmpty) {
      await prefs.setString('bmt_user_email_$roleLabel', email.trim());
    }
  }

  static Future> getProfile(String roleLabel) async {
    final prefs = await sp.SharedPreferences.getInstance();
    return {
      'name': prefs.getString('bmt_user_name_$roleLabel') ?? '',
      'email': prefs.getString('bmt_user_email_$roleLabel') ?? '',
    };
  }
}

class BmtLogoLangHeader extends StatelessWidget {
  final Color accentColor;
  final double logoHeight;

  const BmtLogoLangHeader({
    super.key,
    required this.accentColor,
    this.logoHeight = 44,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: BmtLanguageController.lang,
      builder: (_, currentLang, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Image.asset(
                'assets/images/bmt_logo.png',
                height: logoHeight,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.local_shipping,
                  size: logoHeight,
                  color: accentColor,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                BmtLanguageController.setLang(currentLang == 'en' ? 'hi' : 'en');
              },
              child: Text(
                currentLang == 'en' ? 'हिंदी' : 'EN',
                style: TextStyle(
                  color: accentColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class BmtWhiteWelcomeScreen extends StatefulWidget {
  final Widget nextScreen;
  final Color accentColor;

  const BmtWhiteWelcomeScreen({
    super.key,
    required this.nextScreen,
    this.accentColor = const Color(0xFF3E1850),
  });

  @override
  State<BmtWhiteWelcomeScreen> createState() => _BmtWhiteWelcomeScreenState();
}

class _BmtWhiteWelcomeScreenState extends State<BmtWhiteWelcomeScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(_bmtLightStatusOverlay);
    _initAndNavigate();
  }

  Future<void> _initAndNavigate() async {
    await BmtLanguageController.load();
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => widget.nextScreen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _bmtLightStatusOverlay,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Image.asset(
              'assets/images/bmt_logo.png',
              width: double.infinity,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Text(
                'BookMyTrucks',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: widget.accentColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BmtPermissionHelper {
  static Future<void> requestAllPermissions() async {
    await ph.Permission.location.request();
    await ph.Permission.notification.request();
    await ph.Permission.contacts.request();
  }
}

class BmtOtpScreen extends StatefulWidget {
  final String roleLabel;
  final Widget nextScreen;
  final Color accentColor;

  const BmtOtpScreen({
    super.key,
    required this.roleLabel,
    required this.nextScreen,
    this.accentColor = const Color(0xFF3E1850),
  });

  @override
  State<BmtOtpScreen> createState() => _BmtOtpScreenState();
}

class _BmtOtpScreenState extends State<BmtOtpScreen> {
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _otpCtrl = TextEditingController();

  String? _verId;
  int? _resendToken;
  bool _busy = false;
  bool _otpSent = false;
  String? _errorText;
  int _requestSeq = 0;

  @override
  void initState() {
    super.initState();
    BmtPermissionHelper.requestAllPermissions();
  }

  void _resetOtpState({String? error}) {
    _requestSeq++;
    setState(() {
      _verId = null;
      _otpSent = false;
      _busy = false;
      _otpCtrl.clear();
      _errorText = error;
    });
  }

  Future<void> _sendOtp() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      _resetOtpState(error: 'Please enter a valid 10-digit mobile number.');
      return;
    }

    final seq = ++_requestSeq;
    setState(() {
