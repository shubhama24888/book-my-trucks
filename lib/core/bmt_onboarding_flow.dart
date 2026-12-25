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
    '911972950997-ecl2i4pfnsp8dnsuhsnff3k2o3t4u1k.apps.googleusercontent.com';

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

  static Future>Map<String, String> getProfile(String roleLabel) async {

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
                width: size.width * 0.88,
                height: size.height * 0.44,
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
  Timer? _sendTimer;
  String? _verId;
  String? _requestedPhone;
  int _requestSeq = 0;
  bool _busy = false;
  bool _autoVerifying = false;
  String? _err;

  @override
  void dispose() {
    _sendTimer?.cancel();
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  String _digitsOnly(String raw) => raw.replaceAll(RegExp(r'\D'), '');

  String _nationalDigits(String raw) {
    final d = _digitsOnly(raw);
    if (d.startsWith('91') && d.length > 10) {
      return d.substring(2);
    }
    return d;
  }

  bool _isValid10Digit(String raw) => _nationalDigits(raw).length == 10;

  bool _isTooLong(String raw) => _nationalDigits(raw).length > 10;

  String _toE164(String raw) {
    final n = _nationalDigits(raw);
    return n.length == 10 ? '+91$n' : '';
  }

  void _onPhoneChanged(String val) {
    final current = _toE164(val);
    final changedAfterRequest =
        (_busy || _verId != null) && current != _requestedPhone;

    setState(() {
      if (changedAfterRequest) {
        _sendTimer?.cancel();
        _requestSeq++;
        _busy = false;
        _autoVerifying = false;
        _verId = null;
        _otp.clear();
      }
      if (_isTooLong(val)) {
        _err = 'Invalid mobile number. Please enter a 10-digit number.';
      } else {
        _err = null;
      }
    });
  }

  Future<void> _sendOtp() async {
    if (!_isValid10Digit(_phone.text)) {
      _sendTimer?.cancel();
      setState(() {
        _verId = null;
        _busy = false;
        _err = 'Invalid mobile number. Please enter a 10-digit number.';
      });
      return;
    }

    final phone = _toE164(_phone.text);
    final seq = ++_requestSeq;
    _sendTimer?.cancel();

    setState(() {
      _busy = true;
      _autoVerifying = false;
      _err = null;
      _verId = null;
      _requestedPhone = phone;
    });

    _sendTimer = Timer(const Duration(seconds: 15), () {
      if (!mounted || seq != _requestSeq || !_busy || _verId != null) return;
      setState(() {
        _busy = false;
        _autoVerifying = false;
        _err = 'OTP request timed out. Change number or tap CONTINUE again.';
      });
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
          if (!mounted || seq != _requestSeq || _toE164(_phone.text) != phone) {
            return;
          }
          _sendTimer?.cancel();
          setState(() => _autoVerifying = true);
          if (cred.smsCode != null && cred.smsCode!.isNotEmpty) {
            _otp.text = cred.smsCode!;
          }
          await FirebaseAuth.instance.signInWithCredential(cred);
          await _afterOtpVerified();
        },
        verificationFailed: (e) {
          if (!mounted || seq != _requestSeq) return;
          _sendTimer?.cancel();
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
          if (!mounted || seq != _requestSeq || _toE164(_phone.text) != phone) {
            return;
          }
          _sendTimer?.cancel();
          setState(() {
            _verId = id;
            _busy = false;
          });
        },
        codeAutoRetrievalTimeout: (id) {
          if (seq == _requestSeq && _requestedPhone == phone) {
            _verId = id;
          }
        },
      );
    } catch (_) {
      if (!mounted || seq != _requestSeq) return;
      _sendTimer?.cancel();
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
    if (_verId == null || _requestedPhone != _toE164(_phone.text)) {
      setState(() {
        _verId = null;
        _busy = false;
        _err = 'Invalid mobile number. Please enter a 10-digit number.';
      });
      return;
    }
    if (code.length < 6) return;

    final seq = _requestSeq;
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
      if (seq == _requestSeq) {
        await _afterOtpVerified();
      }
    } catch (_) {
      if (!mounted || seq != _requestSeq) return;
      setState(() {
        _busy = false;
        _err = 'Invalid OTP.';
      });
    }
  }

  Future<void> _afterOtpVerified() async {
    _sendTimer?.cancel();
    final prefs = await sp.SharedPreferences.getInstance();
    await prefs.setBool('bmt_otp_verified_${widget.roleLabel}', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BmtGoogleProfileConsentScreen(
          roleLabel: widget.roleLabel,
          homeScreen: widget.homeScreen,
        ),
      ),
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

class BmtGoogleProfileConsentScreen extends StatefulWidget {
  final String roleLabel;
  final Widget homeScreen;

  const BmtGoogleProfileConsentScreen({
    super.key,
    required this.roleLabel,
    required this.homeScreen,
  });

  @override
  State<BmtGoogleProfileConsentScreen> createState() =>
      _BmtGoogleProfileConsentScreenState();
}

class _BmtGoogleProfileConsentScreenState
    extends State<BmtGoogleProfileConsentScreen> {
  bool _busy = false;
  String? _err;

  Future<void> _connectGoogle() async {
    setState(() {
      _busy = true;
      _err = null;
    });

    try {
      final googleSignIn = _bmtWebClientId.trim().isNotEmpty
          ? GoogleSignIn(serverClientId: _bmtWebClientId.trim())
          : GoogleSignIn();
      final account = await googleSignIn.signIn();
      if (account == null) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _err = 'Google sign-in cancelled (no account returned).';
        });
        return;
      }

      await BmtProfileStore.saveGoogleProfile(
        widget.roleLabel,
        name: account.displayName,
        email: account.email,
      );

      final auth = await account.authentication;
      if (auth.idToken != null || auth.accessToken != null) {
        final cred = GoogleAuthProvider.credential(
          idToken: auth.idToken,
          accessToken: auth.accessToken,
        );
        final current = FirebaseAuth.instance.currentUser;
        if (current != null) {
          try {
            await current.linkWithCredential(cred);
          } catch (_) {}
        }
      }

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => widget.homeScreen),
        (_) => false,
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _err = 'Google error [${e.code}]: ${e.message ?? 'failed'}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _err = 'Google error: $e';
      });
    }
  }

  void _skip() {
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
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.account_circle_outlined,
                  size: 72,
                  color: Color(0xFF2D1B4E),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Auto-fill Name & Email',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Allow Google permission so your name and email are filled automatically in your profile.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
                if (_err != null) ...[
                  const SizedBox(height: 12),
                  Text(_err!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _connectGoogle,
                    child: Text(_busy ? 'Connecting...' : 'CONTINUE WITH GOOGLE'),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _busy ? null : _skip,
                  child: const Text('Skip for now'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
