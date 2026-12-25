import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bmt_suite_core.dart';

class BmtOnboardingPrefs {
  static const String _kycDoneKey = 'bmt_kyc_completed_v1';
  static const String _profileKey = 'bmt_profile_label_v1';
  static const String _phoneKey = 'bmt_phone_v1';
  static const String _googleNameKey = 'bmt_google_name_v1';
  static const String _googleEmailKey = 'bmt_google_email_v1';
  static const String _langHindiKey = 'bmt_lang_hindi_v1';

  static Future<bool> isKycCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kycDoneKey) ?? false;
  }

  static Future<void> setKycCompleted(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kycDoneKey, value);
  }

  static Future<void> savePhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_phoneKey, phone.trim());
  }

  static Future<String> getPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_phoneKey) ?? '';
  }

  static Future<void> saveGoogleProfile({
    required String name,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_googleNameKey, name.trim());
    await prefs.setString(_googleEmailKey, email.trim());
  }

  static Future<String> getProfile(String roleLabel) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_profileKey);
    if (saved != null && saved.trim().isNotEmpty) {
      return saved;
    }
    final name = prefs.getString(_googleNameKey) ?? '';
    final phone = prefs.getString(_phoneKey) ?? '';
    if (name.isNotEmpty && phone.isNotEmpty) {
      return '$roleLabel · $name ($phone)';
    }
    if (name.isNotEmpty) {
      return '$roleLabel · $name';
    }
    if (phone.isNotEmpty) {
      return '$roleLabel · +91 $phone';
    }
    return roleLabel;
  }

  static Future<void> saveProfile(String label) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, label.trim());
  }

  static Future<bool> isHindi() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_langHindiKey) ?? false;
  }

  static Future<void> setHindi(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_langHindiKey, value);
  }
}

class BmtEntryGate extends StatefulWidget {
  final BmtRole role;
  final String title;
  final String? roleLabel;
  final Color? accentColor;
  final Widget? homeScreen;

  const BmtEntryGate({
    super.key,
    this.role = BmtRole.customer,
    this.title = 'BookMyTrucks',
    this.roleLabel,
    this.accentColor,
    this.homeScreen,
  });

  BmtRole get effectiveRole {
    final r = (roleLabel ?? '').toLowerCase();
    if (r.contains('admin')) return BmtRole.admin;
    if (r.contains('transporter')) return BmtRole.transporter;
    if (r.contains('driver')) return BmtRole.driver;
    return role;
  }

  String get effectiveLabel {
    final r = roleLabel?.trim();
    if (r != null && r.isNotEmpty) return r;
    return title;
  }

  Color get effectiveAccent => accentColor ?? const Color(0xFF4A154B);

  @override
  State<BmtEntryGate> createState() => _BmtEntryGateState();
}

enum _GateStage {
  splash,
  phoneOtp,
  googleAuth,
  done,
}

class _BmtEntryGateState extends State<BmtEntryGate> {
  static const Color _plum = Color(0xFF4A154B);

  // Project: book-my-trucks (fallback options if values.xml is missing)
  static const String _fbProjectId = 'book-my-trucks';
  static const String _fbSenderId = '911972950997';
  static const String _fbBucket = 'book-my-trucks.firebasestorage.app';
  static const String _fbApiKey = 'AIzaSyAwC6827U5zLco9XrH6RyRN5D8BdJ4mjh8';
  static const String _webClientId =
      '911972950997-ecl2li4pfnsp8dnsuhsmff3k2o3t4u1k.apps.googleusercontent.com';

  _GateStage _stage = _GateStage.splash;
  bool _isHindi = false;
  bool _firebaseReady = false;
  String? _firebaseError;
  String _profileLabel = '';

  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _sendingOtp = false;
  bool _verifyingOtp = false;
  bool _otpSent = false;
  String? _verificationId;
  int? _resendToken;
  String? _otpError;
  bool _phoneVerified = false;

  bool _signingGoogle = false;
  bool _googlePermissionAccepted = false;
  String? _googleError;
  String? _googleName;
  String? _googleEmail;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  String _roleAppId() {
    switch (widget.effectiveRole) {
      case BmtRole.admin:
        return '1:911972950997:android:3f72f3ef6c6145608d535c';
      case BmtRole.driver:
        return '1:911972950997:android:268dfa4c32c1203e8d535c';
      case BmtRole.transporter:
        return '1:911972950997:android:85387dbb9aedc9898d535c';
      case BmtRole.customer:
        return '1:911972950997:android:f2dd90ac61efabd18d535c';
    }
  }

  Future<bool> _ensureFirebaseInitialized() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _firebaseReady = true;
        _firebaseError = null;
        return true;
      }
      try {
        await Firebase.initializeApp();
      } catch (_) {
        await Firebase.initializeApp(
          options: FirebaseOptions(
            apiKey: _fbApiKey,
            appId: _roleAppId(),
            messagingSenderId: _fbSenderId,
            projectId: _fbProjectId,
            storageBucket: _fbBucket,
          ),
        );
      }
      _firebaseReady = true;
      _firebaseError = null;
      return true;
    } catch (e) {
      _firebaseReady = false;
      _firebaseError = e.toString();
      return false;
    }
  }

  Future<void> _bootstrap() async {
    final hindi = await BmtOnboardingPrefs.isHindi();
    if (mounted) {
      setState(() => _isHindi = hindi);
    }

    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    await _requestPermissionsInOrder();
    if (!mounted) return;

    final fbOk = await _ensureFirebaseInitialized();
    if (fbOk) {
      try {
        await BmtStore.instance.initFirebaseAndSync();
      } catch (_) {}
    }

    final alreadyDone = await BmtOnboardingPrefs.isKycCompleted();
    final savedPhone = _normalizeDigits(await BmtOnboardingPrefs.getPhone());
    final label = await BmtOnboardingPrefs.getProfile(widget.effectiveLabel);

    if (!mounted) return;
    if (savedPhone.isNotEmpty) {
      _phoneCtrl.text = savedPhone;
    }

    setState(() {
      _profileLabel = label;
      _stage = alreadyDone ? _GateStage.done : _GateStage.phoneOtp;
    });
  }

  Future<void> _requestPermissionsInOrder() async {
    try {
      await Permission.locationWhenInUse.request();
    } catch (_) {}
    try {
      await Permission.notification.request();
    } catch (_) {}
    try {
      await Permission.contacts.request();
    } catch (_) {}
  }

  String _normalizeDigits(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 10) {
      return digits.substring(0, 10);
    }
    return digits;
  }

  bool get _isTenDigits => _normalizeDigits(_phoneCtrl.text).length == 10;

  Future<void> _sendOtp() async {
    final digits = _normalizeDigits(_phoneCtrl.text);
    if (digits.length != 10) {
      setState(() {
        _otpError = _isHindi
            ? 'कृपया पूरे 10 अंकों का मोबाइल नंबर डालें।'
            : 'Please enter a valid 10-digit mobile number.';
      });
      return;
    }

    setState(() {
      _sendingOtp = true;
      _otpError = null;
    });

    final fbOk = await _ensureFirebaseInitialized();
    if (!fbOk) {
      if (!mounted) return;
      setState(() {
        _sendingOtp = false;
        _otpError = _isHindi
            ? 'Firebase शुरू नहीं हो सका: ${_firebaseError ?? "google-services.json जांचें"}'
            : 'Firebase init failed: ${_firebaseError ?? "check google-services.json"}';
      });
      return;
    }

    await BmtOnboardingPrefs.savePhone(digits);

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$digits',
        forceResendingToken: _resendToken,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await FirebaseAuth.instance.signInWithCredential(credential);
          } catch (_) {}
          if (!mounted) return;
          setState(() {
            _sendingOtp = false;
            _otpSent = true;
            _phoneVerified = true;
            _otpError = null;
            _stage = _GateStage.googleAuth;
          });
          await _showGooglePermissionPopup();
        },
        verificationFailed: (FirebaseAuthException e) {
          if (!mounted) return;
          setState(() {
            _sendingOtp = false;
            _otpError = 'OTP error: [${e.code}] ${e.message ?? "Verification failed"}';
          });
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!mounted) return;
          setState(() {
            _sendingOtp = false;
            _otpSent = true;
            _verificationId = verificationId;
            _resendToken = resendToken;
            _otpError = null;
          });
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sendingOtp = false;
        _otpError = 'OTP error: $e';
      });
    }
  }

  Future<void> _verifyOtp() async {
    final code = _otpCtrl.text.trim();
    if (code.length < 4 || _verificationId == null) {
      setState(() {
        _otpError = _isHindi ? 'सही OTP दर्ज करें।' : 'Enter a valid OTP.';
      });
      return;
    }

    setState(() {
      _verifyingOtp = true;
      _otpError = null;
    });

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: code,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (!mounted) return;
      setState(() {
        _verifyingOtp = false;
        _phoneVerified = true;
        _stage = _GateStage.googleAuth;
      });
      await _showGooglePermissionPopup();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _verifyingOtp = false;
        _otpError = 'OTP verify failed: $e';
      });
    }
  }

  Future<void> _showGooglePermissionPopup() async {
    if (!mounted || _stage != _GateStage.googleAuth) return;
    final allowed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(Icons.verified_user_rounded, color: _plum),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _isHindi ? 'Google परमिशन' : 'Google Permission',
                style: const TextStyle(
                  color: _plum,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          _isHindi
              ? 'मोबाइल नंबर वेरिफाई हो गया है। प्रोफ़ाइल सिंक करने के लिए Google अकाउंट एक्सेस की अनुमति दें।'
              : 'Mobile number verified. Allow Google account access to sync your profile.',
          style: const TextStyle(color: Color(0xFF374151), fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              _isHindi ? 'बाद में' : 'Later',
              style: const TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _plum,
              foregroundColor: Colors.white,
            ),
            child: Text(_isHindi ? 'अनुमति दें' : 'Allow'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (allowed == true) {
      setState(() => _googlePermissionAccepted = true);
      await _signInWithGoogle();
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _signingGoogle = true;
      _googleError = null;
    });

    try {
      GoogleSignInAccount? account;
      try {
        final gsi = GoogleSignIn(
          serverClientId: _webClientId,
          scopes: ['email', 'profile'],
        );
        try {
          await gsi.signOut();
        } catch (_) {}
        account = await gsi.signIn();
      } catch (_) {
        final gsiFallback = GoogleSignIn(scopes: ['email', 'profile']);
        account = await gsiFallback.signIn();
      }

      if (account == null) {
        if (!mounted) return;
        setState(() {
          _signingGoogle = false;
          _googleError = _isHindi
              ? 'Google अकाउंट नहीं चुना गया।'
              : 'Google account selection was cancelled.';
        });
        return;
      }

      final auth = await account.authentication;
      if (_firebaseReady && auth.idToken != null) {
        try {
          final oauth = GoogleAuthProvider.credential(
            accessToken: auth.accessToken,
            idToken: auth.idToken,
          );
          await FirebaseAuth.instance.signInWithCredential(oauth);
        } catch (_) {}
      }

      final name = (account.displayName ?? '').trim();
      final email = (account.email).trim();
      final phone = _normalizeDigits(_phoneCtrl.text);

      await BmtOnboardingPrefs.saveGoogleProfile(name: name, email: email);
      final label = phone.isNotEmpty
          ? '${widget.effectiveLabel} · ${name.isNotEmpty ? name : email} (+91 $phone)'
          : '${widget.effectiveLabel} · ${name.isNotEmpty ? name : email}';
      await BmtOnboardingPrefs.saveProfile(label);
      await BmtOnboardingPrefs.setKycCompleted(true);

      if (!mounted) return;
      setState(() {
        _signingGoogle = false;
        _googlePermissionAccepted = true;
        _googleName = name;
        _googleEmail = email;
        _profileLabel = label;
        _stage = _GateStage.done;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _signingGoogle = false;
        _googleError =
            'Google Sign-In error: $e — Firebase में इस APK का SHA-1 व SHA-256 जोड़ें।';
      });
    }
  }

  Future<void> _toggleLanguage() async {
    final next = !_isHindi;
    await BmtOnboardingPrefs.setHindi(next);
    if (!mounted) return;
    setState(() => _isHindi = next);
  }

  Widget _buildHeaderBrandLogo() {
    return Image.asset(
      'assets/images/bmt_logo.png',
      height: 34,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Book',
            style: TextStyle(
              color: _plum,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: _plum,
              borderRadius: BorderRadius.circular(5),
            ),
            child: const Text(
              'my',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 3),
          const Text(
            'Trucks',
            style: TextStyle(
              color: _plum,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageFlashSwitch() {
    return InkWell(
      onTap: _toggleLanguage,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF6EFF7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD7C4D9)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.flash_on_rounded, size: 16, color: _plum),
            const SizedBox(width: 4),
            Text(
              _isHindi ? 'EN' : 'हिंदी',
              style: const TextStyle(
                color: _plum,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.effectiveAccent == const Color(0xFF4A154B)
        ? _plum
        : widget.effectiveAccent;

    if (_stage == _GateStage.splash) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Image.asset(
              'assets/images/bmt_logo.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => _buildHeaderBrandLogo(),
            ),
          ),
        ),
      );
    }

    if (_stage == _GateStage.done) {
      return widget.homeScreen ??
          BmtRoleShell(
            role: widget.effectiveRole,
            title: _profileLabel.isEmpty ? widget.effectiveLabel : _profileLabel,
          );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildHeaderBrandLogo(),
                  _buildLanguageFlashSwitch(),
                ],
              ),
              const SizedBox(height: 28),
              if (_stage == _GateStage.phoneOtp) ...[
                Text(
                  _isHindi ? 'मोबाइल नंबर दर्ज करें' : 'Enter Mobile Number',
                  style: const TextStyle(
                    color: Color(0xFF14171A),
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  onChanged: (val) {
                    final clamped = _normalizeDigits(val);
                    if (clamped != val) {
                      _phoneCtrl.value = TextEditingValue(
                        text: clamped,
                        selection: TextSelection.collapsed(offset: clamped.length),
                      );
                    }
                    if (_otpError != null) {
                      setState(() => _otpError = null);
                    } else {
                      setState(() {});
                    }
                  },
                  decoration: InputDecoration(
                    prefixText: '+91 ',
                    hintText: _isHindi ? '10 अंकों का मोबाइल नंबर' : '10-digit mobile number',
                    counterText: '${_normalizeDigits(_phoneCtrl.text).length}/10',
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF6B7280)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: accent, width: 2),
                    ),
                  ),
                ),
                if (_otpError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _otpError!,
                    style: const TextStyle(
                      color: Color(0xFFC62828),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (!_otpSent && _isTenDigits)
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _sendingOtp ? null : _sendOtp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _plum,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: _sendingOtp
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _isHindi ? 'ओटीपी भेजें' : 'SEND OTP',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                    ),
                  )
                else if (_otpSent) ...[
                  TextField(
                    controller: _otpCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      hintText: _isHindi ? '6 अंकों का OTP दर्ज करें' : 'Enter 6-digit OTP',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _verifyingOtp ? null : _verifyOtp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _plum,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: _verifyingOtp
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _isHindi ? 'ओटीपी सत्यापित करें' : 'VERIFY OTP',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                  TextButton(
                    onPressed: _sendingOtp ? null : _sendOtp,
                    child: Text(
                      _isHindi ? 'ओटीपी दोबारा भेजें' : 'Resend OTP',
                      style: const TextStyle(color: _plum),
                    ),
                  ),
                ],
              ] else ...[
                Text(
                  _isHindi ? 'Google परमिशन / लॉगिन' : 'Google Sign-In & Permission',
                  style: const TextStyle(
                    color: Color(0xFF14171A),
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isHindi
                      ? 'मोबाइल नंबर वेरिफाई हो गया। अब Google परमिशन देकर आगे बढ़ें।'
                      : 'Mobile number verified. Grant Google permission and continue.',
                  style: const TextStyle(color: Color(0xFF4B5563), fontSize: 14),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _signingGoogle
                        ? null
                        : (_googlePermissionAccepted
                            ? _signInWithGoogle
                            : _showGooglePermissionPopup),
                    icon: const Icon(Icons.g_mobiledata, size: 28),
                    label: _signingGoogle
                        ? const Text('Connecting...')
                        : Text(
                            _isHindi ? 'Google से जारी रखें' : 'Continue with Google',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _plum,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                ),
                if (_googleError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _googleError!,
                    style: const TextStyle(
                      color: Color(0xFFC62828),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (_googleName != null || _googleEmail != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    '${_googleName ?? ''} ${_googleEmail ?? ''}'.trim(),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
