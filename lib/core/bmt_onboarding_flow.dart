import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:shared_preferences/shared_preferences.dart' as sp;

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
    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_verified) {
      return widget.homeScreen;
    }
    return BmtWhiteWelcomeScreen(
      roleLabel: widget.roleLabel,
      homeScreen: widget.homeScreen,
      firebaseReady: _firebaseReady,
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

  void _goNext() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BmtPermissionsScreen(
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

  String _roleSubtitle() {
    final r = widget.roleLabel.trim().toLowerCase();
    if (r == 'user' || r == 'customer') return '';
    if (r == 'driver') return 'Driver';
    if (r == 'transporter') return 'Transporter';
    if (r == 'admin' || r == 'admin panel') return 'Admin';
    return widget.roleLabel;
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = _roleSubtitle();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: 260,
                    maxWidth: 340,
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
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Container(
                    width: 140,
                    height: 1.5,
                    color: const Color(0xFF2D1B4E).withOpacity(0.35),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: Color(0xFF2D1B4E),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BmtPermissionsScreen extends StatefulWidget {
  final String roleLabel;
  final Widget homeScreen;
  final bool firebaseReady;

  const BmtPermissionsScreen({
    super.key,
    required this.roleLabel,
    required this.homeScreen,
    required this.firebaseReady,
  });

  @override
  State<BmtPermissionsScreen> createState() => _BmtPermissionsScreenState();
}

class _BmtPermissionsScreenState extends State<BmtPermissionsScreen> {
  bool _busy = false;

  Future<void> _agree() async {
    setState(() => _busy = true);
    try {
      await [
        ph.Permission.locationWhenInUse,
        ph.Permission.notification,
      ].request();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _busy = false);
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Permissions')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const ListTile(
              leading: Icon(Icons.location_on),
              title: Text('Location'),
              subtitle: Text('Nearby trucks and live tracking'),
            ),
            const ListTile(
              leading: Icon(Icons.notifications),
              title: Text('Notifications'),
              subtitle: Text('Booking and OTP updates'),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _busy ? null : _agree,
                child: Text(_busy ? 'Please wait...' : 'AGREE'),
              ),
            ),
          ],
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Choose Language')),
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
  bool _busy = false;
  String? _err;

  Future<void> _sendOtp() async {
    final raw = _phone.text.trim().replaceAll(RegExp(r'\D'), '');
    if (raw.length < 10) {
      setState(() => _err = '10 अंकों का मोबाइल नंबर डालें');
      return;
    }

    setState(() {
      _busy = true;
      _err = null;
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

    final phone = raw.length == 10 ? '+91$raw' : '+$raw';
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        verificationCompleted: (cred) async {
          await FirebaseAuth.instance.signInWithCredential(cred);
          await _done();
        },
        verificationFailed: (e) {
          if (!mounted) return;
          setState(() {
            _busy = false;
            _err = e.message ?? 'OTP भेजने में समस्या (${e.code})';
          });
        },
        codeSent: (id, _) {
          if (!mounted) return;
          setState(() {
            _verId = id;
            _busy = false;
          });
        },
        codeAutoRetrievalTimeout: (id) => _verId = id,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _err = 'OTP error: $e';
      });
    }
  }

  Future<void> _verifyOtp() async {
    if (_verId == null) return;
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
        _err = 'OTP गलत है';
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text('${widget.roleLabel} Login')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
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
    );
  }
}
