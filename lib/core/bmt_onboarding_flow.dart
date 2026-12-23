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
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F0F8),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accentColor.withOpacity(0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LangChip(
                    label: 'हिंदी',
                    active: currentLang == 'hi',
                    accentColor: accentColor,
                    onTap: () => BmtLanguageController.setLang('hi'),
                  ),
                  _LangChip(
                    label: 'EN',
                    active: currentLang == 'en',
                    accentColor: accentColor,
                    onTap: () => BmtLanguageController.setLang('en'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool active;
  final Color accentColor;
  final VoidCallback onTap;

  const _LangChip({
    required this.label,
    required this.active,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? accentColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : accentColor,
          ),
        ),
      ),
    );
  }
}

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
    await BmtLanguageController.load();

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
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2200), _requestPermissionsAndGo);
  }

  Future<void> _requestPermissionsAndGo() async {
    if (!mounted || _navigated) return;
    _navigated = true;

    try {
      await ph.Permission.locationWhenInUse.request();
    } catch (_) {}
    try {
      await ph.Permission.contacts.request();
    } catch (_) {}
    try {
      await ph.Permission.notification.request();
    } catch (_) {}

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
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _bmtLightStatusOverlay,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: size.width * 0.86,
                height: size.height * 0.42,
                child: Image.asset(
                  'assets/images/bmt_logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.local_shipping,
                    size: 160,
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
  String? _verifiedPhone;
  bool _busy = false;
  bool _autoVerifying = false;
  String? _err;

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  String _digitsOnly(String raw) => raw.replaceAll(RegExp(r'\D'), '');

  bool _isValid10Digit(String raw) {
    final d = _digitsOnly(raw);
    if (d.length == 10) return true;
    if (d.length == 12 && d.startsWith('91')) return true;
    return false;
  }

  String _toE164(String raw) {
    final d = _digitsOnly(raw);
    if (d.length == 10) return '+91$d';
    if (d.length == 12 && d.startsWith('91')) return '+$d';
    return '';
  }

  void _onPhoneChanged(String val) {
    final current = _toE164(val);
    final hasInvalidLength = _digitsOnly(val).isNotEmpty && !_isValid10Digit(val);

    setState(() {
      if (_verId != null && current != _verifiedPhone) {
        _verId = null;
        _otp.clear();
      }
      if (hasInvalidLength) {
        _err = 'Invalid mobile number. Please enter a 10-digit number.';
      } else {
        _err = null;
      }
    });
  }

  Future<void> _sendOtp() async {
    if (!_isValid10Digit(_phone.text)) {
      setState(() {
        _verId = null;
        _err = 'Invalid mobile number. Please enter a 10-digit number.';
      });
      return;
    }

    final phone = _toE164(_phone.text);
    setState(() {
      _busy = true;
      _autoVerifying = false;
      _err = null;
      _verId = null;
      _verifiedPhone = phone;
    });

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
    } catch (_) {}

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (cred) async {
          if (!mounted) return;
          setState(() => _autoVerifying = true);
          if (cred.smsCode != null && cred.smsCode!.isNotEmpty) {
            _otp.text = cred.smsCode!;
          }
          await FirebaseAuth.instance.signInWithCredential(cred);
          await _done();
        },
        verificationFailed: (e) {
          if (!mounted) return;
          setState(() {
            _busy = false;
            _autoVerifying = false;
            _verId = null;
            _err = e.code == 'invalid-phone-number'
                ? 'Invalid mobile number. Please enter a 10-digit number.'
                : (e.message ?? 'Invalid mobile number.');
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
          if (_verifiedPhone == phone) {
            _verId = id;
          }
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _autoVerifying = false;
        _verId = null;
        _err = 'Invalid mobile number.';
      });
    }
  }

  Future<void> _verifyOtp({String? overrideCode}) async {
    final code = (overrideCode ?? _otp.text).trim();
    if (_verId == null || _verifiedPhone != _toE164(_phone.text)) {
      setState(() {
        _verId = null;
        _err = 'Invalid mobile number. Please enter a 10-digit number.';
      });
      return;
    }
    if (code.length < 6) return;

    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final cred = PhoneAuthProvider.credential(
        verificationId: _verId!,
        smsCode: code,
      );
      await FirebaseAuth.instance.signInWithCredential(cred);
      await _done();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _err = 'Invalid OTP.';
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
    final canContinue = _isValid10Digit(_phone.text) && !_busy;
    final showOtpBox = _verId != null && _isValid10Digit(_phone.text);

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
                autofillHints: const [AutofillHints.telephoneNumber],
                onChanged: _onPhoneChanged,
                decoration: const InputDecoration(
                  prefixText: '+91 ',
                  labelText: 'Mobile number',
                ),
              ),
              if (showOtpBox) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _otp,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: _autoVerifying ? 'Auto verifying OTP...' : 'OTP',
                  ),
                  onChanged: (v) {
                    final d = _digitsOnly(v);
                    if (d.length == 6 && !_busy) {
                      _verifyOtp(overrideCode: d);
                    }
                  },
                ),
              ],
              if (_err != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(_err!, style: const TextStyle(color: Colors.red)),
                ),
              ],
              const SizedBox(height: 20),
              if (!showOtpBox)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: canContinue ? _sendOtp : null,
                    child: Text(_busy ? 'Sending...' : 'CONTINUE'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
