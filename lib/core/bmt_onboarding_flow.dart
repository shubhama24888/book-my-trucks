import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:shared_preferences/shared_preferences.dart' as sp;

const SystemUiOverlayStyle _bmtLightStatusOverlay = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  systemNavigationBarColor: Colors.white,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarIconBrightness: Brightness.dark,
);

class BmtEntryGate extends StatefulWidget {
  final String roleLabel;
  final Widget homeScreen;

  const BmtEntryGate({
    super.key,
    required this.roleLabel,
    required this.homeScreen,
  });

  @override
  State<BmtEntryGate> createState() => _BmtEntryGateState();
}

class _BmtEntryGateState extends State<BmtEntryGate> {
  bool _loading = true;
  bool _verified = false;
  bool _firebaseReady = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(_bmtLightStatusOverlay);
    _initAndCheck();
  }

  Future<void> _initAndCheck() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _firebaseReady = Firebase.apps.isNotEmpty;
    } catch (_) {
      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp(
            options: const FirebaseOptions(
              apiKey: 'AIzaSyAwC6827U5zLco9XrH6RyRN5D8BdJ4mjh8',
              appId: '1:911972950997:android:f2dd90ac61efabd18d535c',
              messagingSenderId: '911972950997',
              projectId: 'book-my-trucks',
              storageBucket: 'book-my-trucks.firebasestorage.app',
            ),
          );
        }
        _firebaseReady = Firebase.apps.isNotEmpty;
      } catch (_) {
        _firebaseReady = false;
      }
    }

    final prefs = await sp.SharedPreferences.getInstance();
    final done = prefs.getBool('bmt_otp_verified_${widget.roleLabel}') ?? false;
    User? user;
    if (_firebaseReady) {
      try {
        user = FirebaseAuth.instance.currentUser;
      } catch (_) {
        user = null;
      }
    }

    if (!mounted) return;
    setState(() {
      _verified = done && (_firebaseReady ? user != null : false);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (_loading) {
      child = const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF2D1B4E)),
        ),
      );
    } else if (_verified) {
      child = widget.homeScreen;
    } else {
      child = BmtWhiteWelcomeScreen(
        roleLabel: widget.roleLabel,
        homeScreen: widget.homeScreen,
        firebaseReady: _firebaseReady,
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _bmtLightStatusOverlay,
      child: child,
    );
  }
}

class BmtWhiteWelcomeScreen extends StatefulWidget {
  final String roleLabel;
  final Widget homeScreen;
  final bool firebaseReady;

  const BmtWhiteWelcomeScreen({
    super.key,
    required this.roleLabel,
    required this.homeScreen,
    required this.firebaseReady,
  });

  @override
  State<BmtWhiteWelcomeScreen> createState() => _BmtWhiteWelcomeScreenState();
}

class _BmtWhiteWelcomeScreenState extends State<BmtWhiteWelcomeScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2200), _goNext);
  }

  Future<void> _goNext() async {
    if (!mounted) return;
    // अलग से Permissions स्क्रीन नहीं — सीधे Location, Contacts और Notifications का पॉप-अप
    try {
      await [
        ph.Permission.locationWhenInUse,
        ph.Permission.contacts,
        ph.Permission.notification,
      ].request();
    } catch (_) {}

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BmtLanguageScreen(
          roleLabel: widget.roleLabel,
          homeScreen: widget.homeScreen,
          firebaseReady: widget.firebaseReady,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _bmtLightStatusOverlay,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 240,
                  maxWidth: 360,
                ),
                child: Image.asset(
                  'assets/images/bmt_logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.local_shipping,
                    size: 120,
                    color: Color(0xFF2D1B4E),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BmtLanguageScreen extends StatefulWidget {
  final String roleLabel;
  final Widget homeScreen;
  final bool firebaseReady;

  const BmtLanguageScreen({
    super.key,
    required this.roleLabel,
    required this.homeScreen,
    required this.firebaseReady,
  });

  @override
  State<BmtLanguageScreen> createState() => _BmtLanguageScreenState();
}

class _BmtLanguageScreenState extends State<BmtLanguageScreen> {
  String _lang = 'hi';

  Future<void> _next() async {
    final prefs = await sp.SharedPreferences.getInstance();
    await prefs.setString('bmt_lang', _lang);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BmtOtpScreen(
          roleLabel: widget.roleLabel,
          homeScreen: widget.homeScreen,
          firebaseReady: widget.firebaseReady,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _bmtLightStatusOverlay,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          systemOverlayStyle: _bmtLightStatusOverlay,
          title: const Text('Choose Language'),
        ),
        body: Column(
          children: [
            RadioListTile<String>(
              value: 'hi',
              groupValue: _lang,
              title: const Text('हिंदी (Hindi)'),
              onChanged: (v) => setState(() => _lang = v ?? 'hi'),
            ),
            RadioListTile<String>(
              value: 'en',
              groupValue: _lang,
              title: const Text('English'),
              onChanged: (v) => setState(() => _lang = v ?? 'en'),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(onPressed: _next, child: const Text('NEXT')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BmtOtpScreen extends StatefulWidget {
  final String roleLabel;
  final Widget homeScreen;
  final bool firebaseReady;

  const BmtOtpScreen({
    super.key,
    required this.roleLabel,
    required this.homeScreen,
    required this.firebaseReady,
  });

  @override
  State<BmtOtpScreen> createState() => _BmtOtpScreenState();
}

class _BmtOtpScreenState extends State<BmtOtpScreen> {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  String? _verId;
  String? _requestedPhone;
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  String _normalizedPhone(String rawInput) {
    final digits = rawInput.trim().replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '+91$digits';
    if (digits.length == 12 && digits.startsWith('91')) return '+$digits';
    return '';
  }

  void _onPhoneChanged(String _) {
    final current = _normalizedPhone(_phone.text);
    if (_verId != null && current != _requestedPhone) {
      setState(() {
        _verId = null;
        _otp.clear();
        _err = null;
      });
    }
  }

  Future<void> _sendOtp() async {
    final phone = _normalizedPhone(_phone.text);
    if (phone.isEmpty) {
      setState(() {
        _verId = null;
        _err = 'Invalid mobile number. Please enter a valid 10-digit number.';
      });
      return;
    }

    setState(() {
      _busy = true;
      _err = null;
      _verId = null;
      _requestedPhone = phone;
    });

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
    } catch (_) {
      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp(
            options: const FirebaseOptions(
              apiKey: 'AIzaSyAwC6827U5zLco9XrH6RyRN5D8BdJ4mjh8',
              appId: '1:911972950997:android:f2dd90ac61efabd18d535c',
              messagingSenderId: '911972950997',
              projectId: 'book-my-trucks',
              storageBucket: 'book-my-trucks.firebasestorage.app',
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _err = 'Firebase init error: $e';
        });
        return;
      }
    }

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        verificationCompleted: (cred) async {
          await FirebaseAuth.instance.signInWithCredential(cred);
          await _done();
        },
        verificationFailed: (e) {
          if (!mounted) return;
          final msg = e.code == 'invalid-phone-number'
              ? 'Invalid mobile number. Please enter a valid 10-digit number.'
              : (e.message ?? 'Unable to verify mobile number (${e.code}).');
          setState(() {
            _busy = false;
            _verId = null;
            _err = msg;
          });
        },
        codeSent: (id, _) {
          if (!mounted) return;
          setState(() {
            _verId = id;
            _busy = false;
          });
        },
        codeAutoRetrievalTimeout: (id) {
          if (_requestedPhone == phone) {
            _verId = id;
          }
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _verId = null;
        _err = 'Invalid mobile number. Please check and try again.';
      });
    }
  }

  Future<void> _verifyOtp() async {
    final phone = _normalizedPhone(_phone.text);
    if (_verId == null || phone.isEmpty || phone != _requestedPhone) {
      setState(() {
        _verId = null;
        _err = 'Mobile number changed. Please verify the number again.';
      });
      return;
    }

    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final cred = PhoneAuthProvider.credential(
        verificationId: _verId!,
        smsCode: _otp.text.trim(),
      );
      await FirebaseAuth.instance.signInWithCredential(cred);
      await _done();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _err = 'Invalid OTP. Please try again.';
      });
    }
  }

  Future<void> _done() async {
    final prefs = await sp.SharedPreferences.getInstance();
    await prefs.setBool('bmt_otp_verified_${widget.roleLabel}', true);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => widget.homeScreen),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _bmtLightStatusOverlay,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          systemOverlayStyle: _bmtLightStatusOverlay,
          title: Text('${widget.roleLabel} Login'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                onChanged: _onPhoneChanged,
                decoration: const InputDecoration(
                  prefixText: '+91 ',
                  labelText: 'Mobile number',
                ),
              ),
              if (_verId != null) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _otp,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Enter OTP'),
                ),
              ],
              if (_err != null) ...[
                const SizedBox(height: 8),
                Text(_err!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _busy ? null : (_verId == null ? _sendOtp : _verifyOtp),
                  child: Text(_verId == null ? 'CONTINUE' : 'VERIFY OTP'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
