import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bmt_suite_core.dart';

class BmtOnboardingPrefs {
  static const String _kycDoneKey = 'bmt_kyc_completed_v1';
  static const String _profileKey = 'bmt_profile_label_v1';
  static const String _googleNameKey = 'bmt_google_name_v1';
  static const String _googleEmailKey = 'bmt_google_email_v1';

  static Future<bool> isKycCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kycDoneKey) ?? false;
  }

  static Future<void> setKycCompleted(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kycDoneKey, value);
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
    if (name.isNotEmpty) {
      return '$roleLabel · $name';
    }
    return roleLabel;
  }

  static Future<void> saveProfile(String label) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, label.trim());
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

  Color get effectiveAccent => accentColor ?? BmtBrandTheme.green;

  @override
  State<BmtEntryGate> createState() => _BmtEntryGateState();
}

class _BmtEntryGateState extends State<BmtEntryGate> {
  bool _checking = true;
  bool _kycDone = false;
  bool _requestingPerms = false;
  String _profileLabel = '';

  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _otpSent = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    await BmtStore.instance.initFirebaseAndSync();
    await _requestPermissionsInOrder();
    final done = await BmtOnboardingPrefs.isKycCompleted();
    final label = await BmtOnboardingPrefs.getProfile(widget.effectiveLabel);
    if (!mounted) return;
    setState(() {
      _kycDone = done;
      _profileLabel = label;
      _checking = false;
    });
  }

  Future<void> _requestPermissionsInOrder() async {
    if (_requestingPerms) return;
    _requestingPerms = true;
    try {
      await Permission.locationWhenInUse.request();
      await Permission.notification.request();
      await Permission.contacts.request();
    } catch (_) {}
    _requestingPerms = false;
  }

  Future<void> _completeKyc() async {
    final baseLabel = widget.effectiveLabel;
    final name = _nameCtrl.text.trim().isEmpty ? baseLabel : _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final label = phone.isEmpty ? name : '$name ($phone)';
    await BmtOnboardingPrefs.saveGoogleProfile(name: name, email: '');
    await BmtOnboardingPrefs.saveProfile(label);
    await BmtOnboardingPrefs.setKycCompleted(true);
    if (!mounted) return;
    setState(() {
      _profileLabel = label;
      _kycDone = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.effectiveAccent;
    if (_checking) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/bmt_logo.png',
                width: 150,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.local_shipping_rounded,
                  size: 72,
                  color: accent,
                ),
              ),
              const SizedBox(height: 16),
              CircularProgressIndicator(color: accent),
            ],
          ),
        ),
      );
    }

    if (_kycDone) {
      return widget.homeScreen ??
          BmtRoleShell(
            role: widget.effectiveRole,
            title: _profileLabel.isEmpty ? widget.effectiveLabel : _profileLabel,
          );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.effectiveLabel} · KYC'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BmtGlossCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'One-Time KYC & Login',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name / Business Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                if (!_otpSent)
                  OutlinedButton(
                    onPressed: () => setState(() => _otpSent = true),
                    child: const Text('Send OTP'),
                  )
                else ...[
                  TextField(
                    controller: _otpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Enter OTP',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                FilledButton(
                  onPressed: _completeKyc,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('VERIFY & CONTINUE'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
