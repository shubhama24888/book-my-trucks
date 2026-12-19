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
      _firebaseReady = true;
    } catch (_) {
      _firebaseReady = false;
    }

    final prefs = await sp.SharedPreferences.getInstance();
    final done = prefs.getBool('bmt_otp_verified_${widget.roleLabel}') ?? false;
    final user = _firebaseReady ? FirebaseAuth.instance.currentUser : null;

    if (!mounted) return;
    setState(() {
      _verified = done && (_firebaseReady ? user != null : true);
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

class BmtWhiteWelcomeScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Image.asset(
                'assets/images/bmt_logo.png',
                height: 160,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.local_shipping,
                  size: 96,
                  color: Color(0xFF2D1B4E),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Book My Trucks • $roleLabel',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D1B4E),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BmtPermissionsScreen(
                          roleLabel: roleLabel,
                          homeScreen: homeScreen,
                          firebaseReady: firebaseReady,
                        ),
                      ),
                    );
                  },
                  child: const Text('Continue'),
                ),
              ),
            ],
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
    final raw = _phone.text.trim();
    if (raw.length < 10) {
      setState(() => _err = '10 अंकों का नंबर डालें');
      return;
    }
    if (!widget.firebaseReady) {
      await _done();
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: raw.startsWith('+') ? raw : '+91$raw',
      verificationCompleted: (cred) async {
        await FirebaseAuth.instance.signInWithCredential(cred);
        await _done();
      },
      verificationFailed: (e) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _err = e.message ?? 'OTP भेजने में समस्या';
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
