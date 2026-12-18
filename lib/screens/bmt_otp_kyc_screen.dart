import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class BmtOtpKycScreen extends StatefulWidget {
  final String role; // 'customer' | 'driver' | 'transporter' | 'admin'
  final Widget nextScreen;

  const BmtOtpKycScreen({
    super.key,
    required this.role,
    required this.nextScreen,
  });

  @override
  State<BmtOtpKycScreen> createState() => _BmtOtpKycScreenState();
}

class _BmtOtpKycScreenState extends State<BmtOtpKycScreen> {
  static const Color brandPurple = Color(0xFF3B0D3B);

  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _kycDocController = TextEditingController();

  String? _verificationId;
  bool _codeSent = false;
  bool _otpVerified = false;
  bool _loading = false;
  String? _statusMsg;

  String get _kycLabel {
    switch (widget.role) {
      case 'driver':
        return 'Driving Licence (DL) / Aadhaar No.';
      case 'transporter':
        return 'GST / Transport Permit No.';
      case 'admin':
        return 'Admin Employee ID / PAN';
      default:
        return 'Aadhaar / GST No. (Optional)';
    }
  }

  Future<void> _sendOtp() async {
    final raw = _phoneController.text.trim();
    if (raw.length < 10) {
      setState(() => _statusMsg = '10 अंकों का मोबाइल नंबर डालें।');
      return;
    }
    final phone = raw.startsWith('+') ? raw : '+91$raw';

    setState(() {
      _loading = true;
      _statusMsg = null;
    });

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _statusMsg = e.message ?? 'OTP भेजने में समस्या आई।';
        });
      },
      codeSent: (String verificationId, int? resendToken) {
        if (!mounted) return;
        setState(() {
          _verificationId = verificationId;
          _codeSent = true;
          _loading = false;
          _statusMsg = '$phone पर OTP भेज दिया गया है।';
        });
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );
  }

  Future<void> _verifyOtp() async {
    if (_verificationId == null || _otpController.text.trim().length < 6) {
      setState(() => _statusMsg = '6 अंकों का सही OTP डालें।');
      return;
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: _otpController.text.trim(),
    );
    await _signInWithCredential(credential);
  }

  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    setState(() {
      _loading = true;
      _statusMsg = null;
    });
    try {
      final userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final uid = userCred.user?.uid;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        if (doc.exists && (doc.data()?['kycCompleted'] == true)) {
          _goNext();
          return;
        }
      }
      if (!mounted) return;
      setState(() {
        _otpVerified = true;
        _loading = false;
        _statusMsg = 'OTP वेरीफाई हो गया। अब KYC पूरा करें।';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _statusMsg = 'लॉगिन फेल: $e';
      });
    }
  }

  Future<void> _submitKyc() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _statusMsg = 'पहले OTP वेरीफाई करें।');
      return;
    }
    if (_nameController.text.trim().isEmpty ||
        _cityController.text.trim().isEmpty) {
      setState(() => _statusMsg = 'नाम और शहर भरें।');
      return;
    }

    setState(() {
      _loading = true;
      _statusMsg = null;
    });

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'phone': user.phoneNumber,
      'role': widget.role,
      'name': _nameController.text.trim(),
      'city': _cityController.text.trim(),
      'kycNumber': _kycDocController.text.trim(),
      'kycStatus': 'pending',
      'kycCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    _goNext();
  }

  void _goNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => widget.nextScreen),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _nameController.dispose();
    _cityController.dispose();
    _kycDocController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: brandPurple,
        foregroundColor: Colors.white,
        title: Text('Login & KYC (${widget.role.toUpperCase()})'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_otpVerified) ...[
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number (10 digits)',
                  prefixText: '+91 ',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (_codeSent) ...[
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: 'Enter 6-digit OTP',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _loading ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Verify OTP'),
                ),
              ] else
                ElevatedButton(
                  onPressed: _loading ? null : _sendOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Send OTP'),
                ),
            ] else ...[
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'City / District',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _kycDocController,
                decoration: InputDecoration(
                  labelText: _kycLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _submitKyc,
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Submit KYC & Continue'),
              ),
            ],
            if (_loading) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],
            if (_statusMsg != null) ...[
              const SizedBox(height: 14),
              Text(
                _statusMsg!,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
