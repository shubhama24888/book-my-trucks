import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _PartnerRecord {
  final String name;
  final String role;
  final String city;
  bool kycVerified;
  bool blocked;

  _PartnerRecord({
    required this.name,
    required this.role,
    required this.city,
    required this.kycVerified,
    required this.blocked,
  });
}

class BmtAdminScreen extends StatefulWidget {
  const BmtAdminScreen({super.key});

  @override
  State<BmtAdminScreen> createState() => _BmtAdminScreenState();
}

class _BmtAdminScreenState extends State<BmtAdminScreen> {
  static const Color _plum = Color(0xFF4A154B);
  static const Color _softPlum = Color(0xFFF5EEF6);

  bool _isHindi = true;
  double _commissionRate = 0.12; // 12% platform margin

  final int _grossFreight = 148500;
  final int _completedLoads = 14;
  final int _pendingKyc = 2;

  final List<_PartnerRecord> _partners = [
    _PartnerRecord(
      name: 'Mangala Steel Trade',
      role: 'Customer',
      city: 'Neem Ka Thana',
      kycVerified: true,
      blocked: false,
    ),
    _PartnerRecord(
      name: 'Ramesh Gurjar',
      role: 'Driver',
      city: 'Jaipur',
      kycVerified: true,
      blocked: false,
    ),
    _PartnerRecord(
      name: 'Shekhawati Fleet Co.',
      role: 'Transporter',
      city: 'Kotputli',
      kycVerified: false,
      blocked: false,
    ),
  ];

  int get _profitAmount => (_grossFreight * _commissionRate).round();
  int get _payoutAmount => _grossFreight - _profitAmount;

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        elevation: 0.5,
        title: Text(
          _isHindi ? 'BMT एडमिन कंट्रोल रूम' : 'BMT Admin Control Tower',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () => setState(() => _isHindi = !_isHindi),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _softPlum,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD5BED8)),
                ),
                child: Text(
                  _isHindi ? 'हि / EN' : 'EN / हि',
                  style: const TextStyle(color: _plum, fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _softPlum,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD5BED8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isHindi ? 'प्रॉफिट मार्जिन व फाइनेंस' : 'Profit Margin & Finance',
                  style: const TextStyle(color: _plum, fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _StatCard(title: _isHindi ? 'कुल भाड़ा' : 'GMV', value: '₹$_grossFreight')),
                    const SizedBox(width: 8),
                    Expanded(child: _StatCard(title: _isHindi ? 'प्रॉफिट' : 'Profit', value: '₹$_profitAmount')),
                    const SizedBox(width: 8),
                    Expanded(child: _StatCard(title: _isHindi ? 'पेआउट' : 'Payout', value: '₹$_payoutAmount')),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _isHindi
                      ? 'कमीशन मार्जिन: ${(_commissionRate * 100).toStringAsFixed(0)}%'
                      : 'Commission Margin: ${(_commissionRate * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Slider(
                  value: _commissionRate,
                  min: 0.05,
                  max: 0.25,
                  divisions: 20,
                  activeColor: _plum,
                  onChanged: (v) => setState(() => _commissionRate = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _StatCard(title: _isHindi ? 'लोड्स' : 'Loads', value: '$_completedLoads')),
              const SizedBox(width: 10),
              Expanded(child: _StatCard(title: _isHindi ? 'पेंडिंग KYC' : 'Pending KYC', value: '$_pendingKyc')),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _isHindi ? 'यूज़र / ड्राइवर / ट्रांसपोर्टर ऑडिट' : 'Partner KYC & Block Control',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
          ),
          const SizedBox(height: 10),
          ...List.generate(_partners.length, (i) {
            final p = _partners[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                      Text(
                        p.blocked ? 'BLOCKED' : (p.kycVerified ? 'KYC OK' : 'PENDING'),
                        style: TextStyle(
                          color: p.blocked ? Colors.red : _plum,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Text('${p.role} · ${p.city}', style: const TextStyle(color: Color(0xFF4B5563), fontSize: 12.5)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: () => setState(() => p.kycVerified = true),
                        style: ElevatedButton.styleFrom(backgroundColor: _plum, foregroundColor: Colors.white),
                        child: Text(_isHindi ? 'KYC मंज़ूर' : 'Approve KYC'),
                      ),
                      OutlinedButton(
                        onPressed: () => setState(() => p.blocked = !p.blocked),
                        child: Text(
                          p.blocked
                              ? (_isHindi ? 'अनलॉक करें' : 'Unblock')
                              : (_isHindi ? 'ब्लॉक करें' : 'Block'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF4A154B))),
        ],
      ),
    );
  }
}
