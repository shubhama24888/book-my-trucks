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

Future<void> bmtEnsureFirebaseInitialized() async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp();
  }
}

class BmtLanguageController {
  static final ValueNotifier<String> lang = ValueNotifier<String>('hi');

  static Future<void> load() async {
    final prefs = await sp.SharedPreferences.getInstance();
    lang.value = prefs.getString('bmt_lang') ?? 'hi';
  }

  static Future<void> setLang(String code) async {
    lang.value = code;
    final prefs = await sp.SharedPreferences.getInstance();
    await prefs.setString('bmt_lang', code);
  }
}

class BmtKycStorage {
  static Future<bool> isKycDone(String roleLabel) async {
    final prefs = await sp.SharedPreferences.getInstance();
    final saved = prefs.getBool('bmt_kyc_done_$roleLabel') ?? false;
    if (saved) return true;
    try {
      await bmtEnsureFirebaseInitialized();
      return FirebaseAuth.instance.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  static Future<void> markKycDone(String roleLabel) async {
    final prefs = await sp.SharedPreferences.getInstance();
    await prefs.setBool('bmt_kyc_done_$roleLabel', true);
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
    this.accentColor = const Color(0xFF16A34A),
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
    try {
      await bmtEnsureFirebaseInitialized();
    } catch (_) {}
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
  static bool _running = false;

  static Future<void> requestAllPermissionsInOrder() async {
    if (_running) return;
    _running = true;
    try {
      final locStatus = await ph.Permission.location.status;
      if (!locStatus.isGranted) {
        await ph.Permission.location.request();
        await Future<void>.delayed(const Duration(milliseconds: 350));
      }

      final notifStatus = await ph.Permission.notification.status;
      if (!notifStatus.isGranted) {
        await ph.Permission.notification.request();
        await Future<void>.delayed(const Duration(milliseconds: 350));
      }

      final contactsStatus = await ph.Permission.contacts.status;
      if (!contactsStatus.isGranted) {
        await ph.Permission.contacts.request();
      }
    } finally {
      _running = false;
    }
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
    this.accentColor = const Color(0xFF16A34A),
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BmtPermissionHelper.requestAllPermissionsInOrder();
    });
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

  Future<void> _goAfterOtp() async {
    await BmtKycStorage.markKycDone(widget.roleLabel);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => BmtGoogleAutofillScreen(
          roleLabel: widget.roleLabel,
          nextScreen: widget.nextScreen,
          accentColor: widget.accentColor,
        ),
      ),
    );
  }

  Future<void> _sendOtp() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      _resetOtpState(error: 'Please enter a valid 10-digit mobile number.');
      return;
    }

    final seq = ++_requestSeq;
    setState(() {
      _busy = true;
      _errorText = null;
      _verId = null;
      _otpSent = false;
    });

    try {
      await bmtEnsureFirebaseInitialized();
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$digits',
        timeout: const Duration(seconds: 60),
        forceResendingToken: _resendToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          if (!mounted || seq != _requestSeq) return;
          try {
            await FirebaseAuth.instance.signInWithCredential(credential);
            await _goAfterOtp();
          } catch (_) {
            if (!mounted || seq != _requestSeq) return;
            setState(() {
              _busy = false;
              _errorText = 'Auto-verification failed. Please enter OTP manually.';
            });
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          if (!mounted || seq != _requestSeq) return;
          _resetOtpState(error: '[${e.code}] ${e.message ?? "OTP failed"}');
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!mounted || seq != _requestSeq) return;
          setState(() {
            _verId = verificationId;
            _resendToken = resendToken;
            _otpSent = true;
            _busy = false;
            _errorText = null;
          });
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          if (!mounted || seq != _requestSeq) return;
          setState(() {
            _verId = verificationId;
            _busy = false;
          });
        },
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted || seq != _requestSeq) return;
      _resetOtpState(error: '[${e.code}] ${e.message ?? "OTP failed"}');
    } catch (e) {
      if (!mounted || seq != _requestSeq) return;
      _resetOtpState(error: 'OTP error: $e');
    }
  }

  Future<void> _verifyOtp() async {
    final code = _otpCtrl.text.trim();
    if (_verId == null || code.length < 6) {
      setState(() => _errorText = 'Enter the 6-digit OTP received on SMS.');
      return;
    }

    setState(() {
      _busy = true;
      _errorText = null;
    });

    try {
      await bmtEnsureFirebaseInitialized();
      final cred = PhoneAuthProvider.credential(
        verificationId: _verId!,
        smsCode: code,
      );
      await FirebaseAuth.instance.signInWithCredential(cred);
      await _goAfterOtp();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _errorText = '[${e.code}] ${e.message ?? "Invalid OTP"}';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _errorText = 'Verification error. Please resend OTP.';
      });
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BmtLogoLangHeader(accentColor: widget.accentColor),
              const SizedBox(height: 36),
              Text(
                _otpSent ? 'Enter OTP' : 'Enter Mobile Number',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                onChanged: (_) {
                  if (_otpSent || _verId != null || _errorText != null) {
                    _resetOtpState();
                  }
                },
                decoration: const InputDecoration(
                  prefixText: '+91 ',
                  hintText: '10-digit mobile number',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_otpSent) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    hintText: '6-digit OTP',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _busy ? null : (_otpSent ? _verifyOtp : _sendOtp),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_otpSent ? 'VERIFY OTP' : 'SEND OTP'),
              ),
              if (_otpSent)
                TextButton(
                  onPressed: _busy ? null : () => _sendOtp(),
                  child: const Text('Resend OTP'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class BmtGoogleAutofillScreen extends StatefulWidget {
  final String roleLabel;
  final Widget nextScreen;
  final Color accentColor;

  const BmtGoogleAutofillScreen({
    super.key,
    required this.roleLabel,
    required this.nextScreen,
    this.accentColor = const Color(0xFF16A34A),
  });

  @override
  State<BmtGoogleAutofillScreen> createState() => _BmtGoogleAutofillScreenState();
}

class _BmtGoogleAutofillScreenState extends State<BmtGoogleAutofillScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _continueWithGoogle() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await bmtEnsureFirebaseInitialized();
      final googleSignIn = GoogleSignIn(serverClientId: _bmtWebClientId);
      final account = await googleSignIn.signIn();
      if (account == null) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _error = 'Google sign-in cancelled.';
        });
        return;
      }
      await BmtProfileStore.saveGoogleProfile(
        widget.roleLabel,
        name: account.displayName,
        email: account.email,
      );
      await BmtKycStorage.markKycDone(widget.roleLabel);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => widget.nextScreen),
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Google error [${e.code}]: ${e.message ?? "Check SHA-1 in Firebase Console"}';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Google sign-in unavailable right now. You can tap Skip for now.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.account_circle_outlined, size: 72, color: widget.accentColor),
              const SizedBox(height: 16),
              const Text(
                'Auto-fill Name & Email',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Allow Google permission so your name and email are filled automatically in your profile.',
                textAlign: TextAlign.center,
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _busy ? null : _continueWithGoogle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFECFDF5),
                    foregroundColor: widget.accentColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: const StadiumBorder(),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('CONTINUE WITH GOOGLE'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () async {
                  await BmtKycStorage.markKycDone(widget.roleLabel);
                  if (!mounted) return;
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => widget.nextScreen),
                  );
                },
                child: Text('Skip for now', style: TextStyle(color: widget.accentColor)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BmtEntryGate extends StatefulWidget {
  final String roleLabel;
  final Widget homeScreen;
  final Color accentColor;

  const BmtEntryGate({
    super.key,
    this.roleLabel = 'Customer',
    required this.homeScreen,
    this.accentColor = const Color(0xFF16A34A),
  });

  @override
  State<BmtEntryGate> createState() => _BmtEntryGateState();
}

class _BmtEntryGateState extends State<BmtEntryGate> {
  Widget? _targetScreen;

  @override
  void initState() {
    super.initState();
    _resolveTarget();
  }

  Future<void> _resolveTarget() async {
    final done = await BmtKycStorage.isKycDone(widget.roleLabel);
    if (!mounted) return;
    setState(() {
      _targetScreen = done
          ? widget.homeScreen
          : BmtOtpScreen(
              roleLabel: widget.roleLabel,
              nextScreen: widget.homeScreen,
              accentColor: widget.accentColor,
            );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BmtWhiteWelcomeScreen(
      nextScreen: _targetScreen ?? widget.homeScreen,
      accentColor: widget.accentColor,
    );
  }
}
