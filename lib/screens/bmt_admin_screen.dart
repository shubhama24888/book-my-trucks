import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bmt_live_tracking_panel.dart';

class _TransitTripRow {
  final String tripId;
  final String vehicle;
  final String driver;
  final String phone;
  final String trackingId;
  final String createdAt;
  final String route;
  final String source; // 'Customer App' | 'Direct Fleet'
  final int fare;
  final int commission;

  const _TransitTripRow({
    required this.tripId,
    required this.vehicle,
    required this.driver,
    required this.phone,
    required this.trackingId,
    required this.createdAt,
    required this.route,
    required this.source,
    required this.fare,
    required this.commission,
  });
}

class _PartnerKycRow {
  final String name;
  final String role;
  final String city;
  final String vehicleNo;
  bool verified;
  bool blocked;

  _PartnerKycRow({
    required this.name,
    required this.role,
    required this.city,
    required this.vehicleNo,
    required this.verified,
    required this.blocked,
  });
}

class _GiftVoucherRow {
  final String code;
  final String title;
  final int amount;
  final String audience;
  bool active;

  _GiftVoucherRow({
    required this.code,
    required this.title,
    required this.amount,
    required this.audience,
    this.active = true,
  });
}

class _QrDepositRow {
  final String refId;
  final String vehicleNo;
  final String partyName;
  final String source;
  final int amount;
  final String status;

  const _QrDepositRow({
    required this.refId,
    required this.vehicleNo,
    required this.partyName,
    required this.source,
    required this.amount,
    required this.status,
  });
}

class BmtAdminScreen extends StatefulWidget {
  const BmtAdminScreen({super.key});

  @override
  State<BmtAdminScreen> createState() => _BmtAdminScreenState();
}

class _BmtAdminScreenState extends State<BmtAdminScreen> {
  static const Color _headerBlue = Color(0xFF437EC6);
  static const Color _cardBlue = Color(0xFF5389CC);
  static const Color _plum = Color(0xFF4A154B);
  static const Color _bgGrey = Color(0xFFF3F5F8);

  bool _isHindi = true;
  int _navIndex = 0;
  double _marginRate = 0.14;
  String _searchQuery = '';
  int _pageIndex = 0;
  static const int _rowsPerPage = 2;

  final TextEditingController _searchCtrl = TextEditingController();

  final List<String> _navItemsEn = const [
    'Dashboard',
    'Manage Drivers',
    'Manage Vehicles',
    'Manage User',
    'KYC',
    'Orders',
    'Tracking',
    'Issues List',
    'Maintenance List',
    'Fuel List',
    'Customers',
    'Activity Logs',
    'Reports',
  ];

  final List<String> _navItemsHi = const [
    'डैशबोर्ड',
    'ड्राइवर प्रबंधन',
    'वाहन प्रबंधन',
    'यूज़र प्रबंधन',
    'KYC सत्यापन',
    'ऑर्डर / लोड',
    'लाइव ट्रैकिंग',
    'समस्या सूची',
    'मेंटेनेंस सूची',
    'ईंधन सूची',
    'ग्राहक',
    'एक्टिविटी लॉग्स',
    'रिपोर्ट्स',
  ];

  final List<IconData> _navIcons = const [
    Icons.dashboard_rounded,
    Icons.badge_rounded,
    Icons.local_shipping_rounded,
    Icons.people_alt_rounded,
    Icons.verified_user_rounded,
    Icons.assignment_rounded,
    Icons.my_location_rounded,
    Icons.build_circle_rounded,
    Icons.settings_rounded,
    Icons.local_gas_station_rounded,
    Icons.support_agent_rounded,
    Icons.receipt_long_rounded,
    Icons.pie_chart_rounded,
  ];

  final List<_TransitTripRow> _trips = const [
    _TransitTripRow(
      tripId: 'TR0138',
      vehicle: 'RJ23GA4412 (Eicher 17ft)',
      driver: 'Ramesh Gurjar',
      phone: '98290XXXXX',
      trackingId: '31892900',
      createdAt: '29/12/2026 09:23:28',
      route: 'Neem Ka Thana -> Jaipur',
      source: 'Customer App',
      fare: 10480,
      commission: 450,
    ),
    _TransitTripRow(
      tripId: 'TR0139',
      vehicle: 'RJ14GC8891 (Truck 10W)',
      driver: 'Suresh Yadav',
      phone: '98281XXXXX',
      trackingId: '31892941',
      createdAt: '29/12/2026 10:05:12',
      route: 'Kotputli -> Delhi',
      source: 'Direct Fleet',
      fare: 18600,
      commission: 0,
    ),
    _TransitTripRow(
      tripId: 'TR0140',
      vehicle: 'RJ23GB1120 (Ape 3W)',
      driver: 'Vikram Jat',
      phone: '97840XXXXX',
      trackingId: '31892988',
      createdAt: '29/12/2026 10:18:45',
      route: 'Neem Ka Thana -> Sikar',
      source: 'Customer App',
      fare: 2150,
      commission: 150,
    ),
    _TransitTripRow(
      tripId: 'TR0141',
      vehicle: 'RJ23GE9021 (Eicher 19ft)',
      driver: 'Mahesh Sharma',
      phone: '98294XXXXX',
      trackingId: '31893012',
      createdAt: '29/12/2026 11:02:19',
      route: 'Jaipur -> Delhi NCR',
      source: 'Customer App',
      fare: 14200,
      commission: 600,
    ),
  ];

  final List<_PartnerKycRow> _partners = [
    _PartnerKycRow(
      name: 'Mangala Steel Trade',
      role: 'Customer',
      city: 'Neem Ka Thana',
      vehicleNo: '-',
      verified: true,
      blocked: false,
    ),
    _PartnerKycRow(
      name: 'Ramesh Gurjar',
      role: 'Driver',
      city: 'Jaipur',
      vehicleNo: 'RJ23GA4412',
      verified: true,
      blocked: false,
    ),
    _PartnerKycRow(
      name: 'Shekhawati Fleet Co.',
      role: 'Transporter',
      city: 'Kotputli',
      vehicleNo: 'RJ23GE9021',
      verified: false,
      blocked: false,
    ),
    _PartnerKycRow(
      name: 'Aravali Cargo Movers',
      role: 'Transporter',
      city: 'Sikar',
      vehicleNo: 'RJ14GC8891',
      verified: false,
      blocked: false,
    ),
  ];

  final List<_QrDepositRow> _qrDeposits = const [
    _QrDepositRow(
      refId: 'BMT-DRV-RJ23GA4412',
      vehicleNo: 'RJ23GA4412',
      partyName: 'Ramesh Gurjar (Driver)',
      source: 'Customer App',
      amount: 450,
      status: 'Auto-Settled',
    ),
    _QrDepositRow(
      refId: 'BMT-TRP-RJ23GE9021',
      vehicleNo: 'RJ23GE9021',
      partyName: 'Shekhawati Fleet Co.',
      source: 'Customer App',
      amount: 600,
      status: 'Auto-Settled',
    ),
    _QrDepositRow(
      refId: 'DIR-TR0139',
      vehicleNo: 'RJ14GC8891',
      partyName: 'Shekhawati Fleet Co.',
      source: 'Direct Fleet',
      amount: 0,
      status: 'No Commission',
    ),
  ];

  final List<_GiftVoucherRow> _vouchers = [
    _GiftVoucherRow(
      code: 'BMT100',
      title: 'First Load Discount',
      amount: 100,
      audience: 'Customer',
    ),
    _GiftVoucherRow(
      code: 'DRIVER50',
      title: 'Zero Cancel Bonus',
      amount: 50,
      audience: 'Driver',
    ),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  int get _grossFreight =>
      _trips.fold<int>(0, (sum, t) => sum + t.fare) + 117270;

  int get _profitAmount => (_grossFreight * _marginRate).round();

  int get _payoutAmount => _grossFreight - _profitAmount;

  int get _customerAppCommissionTotal => _trips
      .where((t) => t.source == 'Customer App')
      .fold<int>(0, (sum, t) => sum + t.commission);

  Future<void> _openCreateVoucherDialog() async {
    final codeCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController(text: '100');
    String audience = 'Customer';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            _isHindi ? 'नया गिफ़्ट वाउचर बनाएँ' : 'Create Gift Voucher',
            style: const TextStyle(color: _plum, fontWeight: FontWeight.w900),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: _isHindi ? 'कोड (उदा. BMT200)' : 'Code',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: _isHindi ? 'विवरण' : 'Title',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _isHindi ? 'राशि (₹)' : 'Amount (₹)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: audience,
                decoration: InputDecoration(
                  labelText: _isHindi ? 'किसके लिए' : 'Audience',
                  border: const OutlineInputBorder(),
                ),
                items: const ['Customer', 'Driver', 'Transporter']
                    .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => audience = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(_isHindi ? 'रद्द करें' : 'Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _headerBlue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (codeCtrl.text.trim().isEmpty) return;
                setState(() {
                  _vouchers.insert(
                    0,
                    _GiftVoucherRow(
                      code: codeCtrl.text.trim().toUpperCase(),
                      title: titleCtrl.text.trim().isEmpty
                          ? 'Promo Voucher'
                          : titleCtrl.text.trim(),
                      amount: int.tryParse(amtCtrl.text.trim()) ?? 100,
                      audience: audience,
                    ),
                  );
                });
                Navigator.of(ctx).pop();
              },
              child: Text(_isHindi ? 'सेव करें' : 'Save'),
            ),
          ],
        ),
      ),
    );

    codeCtrl.dispose();
    titleCtrl.dispose();
    amtCtrl.dispose();
  }

  Widget _buildSidebarContent(
    List<String> navLabels, {
    required bool closeDrawer,
  }) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _plum,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'BMT',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BookMyTrucks',
                    style: TextStyle(
                      color: _headerBlue,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    _isHindi ? 'एडमिन पैनल' : 'Admin Panel',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        ...List.generate(navLabels.length, (index) {
          final active = index == _navIndex;
          return ListTile(
            dense: true,
            selected: active,
            selectedTileColor: const Color(0xFFEAF2FC),
            leading: Icon(
              _navIcons[index],
              color: active ? _headerBlue : const Color(0xFF4B5563),
              size: 19,
            ),
            title: Text(
              navLabels[index],
              style: TextStyle(
                color: active ? _headerBlue : const Color(0xFF1F2937),
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
            trailing: index == 1 ||
                    index == 2 ||
                    index == 3 ||
                    index == 4 ||
                    index == 6 ||
                    index == 12
                ? const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF9CA3AF),
                  )
                : null,
            onTap: () {
              setState(() => _navIndex = index);
              if (closeDrawer) Navigator.of(context).pop();
            },
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: _headerBlue,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    final navLabels = _isHindi ? _navItemsHi : _navItemsEn;
    final filteredTrips = _trips.where((t) {
      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return true;
      return t.tripId.toLowerCase().contains(q) ||
          t.vehicle.toLowerCase().contains(q) ||
          t.driver.toLowerCase().contains(q) ||
          t.trackingId.toLowerCase().contains(q) ||
          t.route.toLowerCase().contains(q) ||
          t.source.toLowerCase().contains(q);
    }).toList();

    final totalPages =
        (filteredTrips.length / _rowsPerPage).ceil().clamp(1, 999);
    final safePage = _pageIndex.clamp(0, totalPages - 1);
    final pageTrips = filteredTrips
        .skip(safePage * _rowsPerPage)
        .take(_rowsPerPage)
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final showPermanentSidebar = constraints.maxWidth >= 1000;
        final isWide = constraints.maxWidth >= 900;

        return Scaffold(
          backgroundColor: _bgGrey,
          drawer: showPermanentSidebar
              ? null
              : Drawer(
                  backgroundColor: Colors.white,
                  child: SafeArea(
                    child: _buildSidebarContent(navLabels, closeDrawer: true),
                  ),
                ),
          appBar: AppBar(
            backgroundColor: _headerBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: !showPermanentSidebar,
            title: Text(
              navLabels[_navIndex],
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
            actions: [
              TextButton(
                onPressed: () => setState(() => _isHindi = !_isHindi),
                child: Text(
                  _isHindi ? 'हि / EN' : 'EN / हि',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 14),
                child: Row(
                  children: [
                    Text(
                      'admin',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(width: 6),
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.person, color: Colors.white, size: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: Row(
            children: [
              if (showPermanentSidebar)
                Container(
                  width: 230,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      right: BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                  ),
                  child: _buildSidebarContent(navLabels, closeDrawer: false),
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    _buildTopKpiGrid(isWide),
                    const SizedBox(height: 14),
                    _buildFinanceMarginCard(),
                    const SizedBox(height: 14),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildVehicleDetailsCard()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildDriversDetailsCard()),
                          const SizedBox(width: 12),
                          Expanded(flex: 2, child: _buildRightSummaryStack()),
                        ],
                      )
                    else ...[
                      _buildVehicleDetailsCard(),
                      const SizedBox(height: 12),
                      _buildDriversDetailsCard(),
                      const SizedBox(height: 12),
                      _buildRightSummaryStack(),
                    ],
                    const SizedBox(height: 14),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 300, child: _buildTripDetailsCard()),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInTransitTableCard(
                              pageTrips,
                              totalCount: filteredTrips.length,
                              safePage: safePage,
                              totalPages: totalPages,
                            ),
                          ),
                        ],
                      )
                    else ...[
                      _buildTripDetailsCard(),
                      const SizedBox(height: 12),
                      _buildInTransitTableCard(
                        pageTrips,
                        totalCount: filteredTrips.length,
                        safePage: safePage,
                        totalPages: totalPages,
                      ),
                    ],
                    const SizedBox(height: 14),
                    BmtLiveTrackingPanel(isHindi: _isHindi),
                    const SizedBox(height: 14),
                    _buildAutoQrFeedCard(),
                    const SizedBox(height: 14),
                    _buildGiftVoucherCard(),
                    const SizedBox(height: 14),
                    _buildKycControlCard(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopKpiGrid(bool isWide) {
    final cards = [
      _TopBlueKpi(
        icon: Icons.person_rounded,
        value: '02',
        label: _isHindi ? 'कुल एडमिन यूज़र' : 'Total admin users',
        color: _cardBlue,
      ),
      _TopBlueKpi(
        icon: Icons.description_rounded,
        value: '01',
        label: _isHindi ? 'पेंडिंग ड्राइवर KYC' : 'Pending driver KYC',
        color: _cardBlue,
      ),
      _TopBlueKpi(
        icon: Icons.group_rounded,
        value: '06',
        label: _isHindi ? 'सक्रिय ड्राइवर' : 'Active drivers',
        color: _cardBlue,
      ),
      _TopBlueKpi(
        icon: Icons.assignment_turned_in_rounded,
        value: '20',
        label: _isHindi ? 'पेंडिंग वाहन KYC' : 'Pending vehicle KYC',
        color: _cardBlue,
      ),
    ];

    if (isWide) {
      return Row(
        children: cards
            .map(
              (c) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: c,
                ),
              ),
            )
            .toList(),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.95,
      children: cards,
    );
  }

  Widget _buildFinanceMarginCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isHindi
                    ? 'प्रॉफिट मार्जिन व कमीशन ऑडिट (केवल बिल्टी मान्य)'
                    : 'Profit Margin & Commission Audit (Bilty Only)',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: Color(0xFF1F2937),
                ),
              ),
              Text(
                '${(_marginRate * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: _plum,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniMoneyBox(
                  label: _isHindi ? 'कुल भाड़ा (GMV)' : 'Gross Freight',
                  value: '₹$_grossFreight',
                  color: _headerBlue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniMoneyBox(
                  label: _isHindi ? 'कमीशन (App Loads)' : 'App Commission',
                  value: '₹$_customerAppCommissionTotal',
                  color: const Color(0xFF16A34A),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniMoneyBox(
                  label: _isHindi ? 'नेट प्रॉफिट' : 'Net Profit',
                  value: '₹$_profitAmount',
                  color: _plum,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniMoneyBox(
                  label: _isHindi ? 'फ़्लीट पेआउट' : 'Fleet Payout',
                  value: '₹$_payoutAmount',
                  color: const Color(0xFFEA580C),
                ),
              ),
            ],
          ),
          Slider(
            value: _marginRate,
            min: 0.05,
            max: 0.30,
            divisions: 25,
            activeColor: _headerBlue,
            onChanged: (v) => setState(() => _marginRate = v),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleDetailsCard() {
    return _SectionCard(
      title: _isHindi ? 'वाहन विवरण' : 'Vehicle Details',
      rows: [
        _StatRow(
          icon: Icons.local_shipping_rounded,
          color: _headerBlue,
          label: _isHindi ? 'कुल वाहन' : 'Total Vehicles',
          value: '27',
        ),
        _StatRow(
          icon: Icons.check_circle_rounded,
          color: const Color(0xFF22C55E),
          label: _isHindi ? 'उपलब्ध वाहन' : 'Available Vehicles',
          value: '24',
        ),
        _StatRow(
          icon: Icons.alt_route_rounded,
          color: const Color(0xFFF59E0B),
          label: _isHindi ? 'रूट पर वाहन' : 'En Route Vehicles',
          value: '02',
        ),
        _StatRow(
          icon: Icons.build_rounded,
          color: const Color(0xFFEF4444),
          label: _isHindi ? 'मेंटेनेंस वाहन' : 'Maintenance Vehicle',
          value: '01',
        ),
      ],
    );
  }

  Widget _buildDriversDetailsCard() {
    return _SectionCard(
      title: _isHindi ? 'ड्राइवर विवरण' : 'Drivers Details',
      rows: [
        _StatRow(
          icon: Icons.person_rounded,
          color: _headerBlue,
          label: _isHindi ? 'कुल ड्राइवर' : 'Total Drivers',
          value: '07',
        ),
        _StatRow(
          icon: Icons.verified_user_rounded,
          color: const Color(0xFF22C55E),
          label: _isHindi ? 'उपलब्ध ड्राइवर' : 'Available Drivers',
          value: '06',
        ),
        _StatRow(
          icon: Icons.event_busy_rounded,
          color: const Color(0xFFF59E0B),
          label: _isHindi ? 'छुट्टी पर' : 'Drivers Onleave',
          value: '01',
        ),
        _StatRow(
          icon: Icons.block_rounded,
          color: const Color(0xFFEF4444),
          label: _isHindi ? 'ब्लॉक ड्राइवर' : 'Blocked drivers',
          value: '00',
        ),
      ],
    );
  }

  Widget _buildRightSummaryStack() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryMiniCard(
                title: _isHindi ? 'वाहन समस्या' : 'Vehicle Issues',
                items: const [
                  ('01', 'Open Issues', Color(0xFFF59E0B)),
                  ('03', 'Resolved Issues', Color(0xFF22C55E)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryMiniCard(
                title: _isHindi ? 'ईंधन अनुरोध' : 'Fuel Requests',
                items: const [
                  ('01', 'Pending', Color(0xFFF59E0B)),
                  ('04', 'Approved', Color(0xFF22C55E)),
                  ('04', 'Closed', Color(0xFF6B7280)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _SummaryMiniCard(
          title: _isHindi ? 'दस्तावेज़ बकाया' : 'Vehicle Document Dues',
          items: const [
            ('07', 'PUC Dues', Color(0xFFF59E0B)),
            ('11', 'Insurance Dues', Color(0xFF22C55E)),
            ('06', 'Fitness Cert. Dues', Color(0xFFEA580C)),
            ('01', 'Permit Cert. Dues', Color(0xFFEF4444)),
          ],
        ),
      ],
    );
  }

  Widget _buildTripDetailsCard() {
    return _SectionCard(
      title: _isHindi ? 'ट्रिप विवरण' : 'Trip Details',
      rows: [
        _StatRow(
          icon: Icons.route_rounded,
          color: _headerBlue,
          label: _isHindi ? 'कुल ट्रिप्स' : 'Total Trips',
          value: '87',
        ),
        _StatRow(
          icon: Icons.schedule_rounded,
          color: const Color(0xFF0EA5E9),
          label: _isHindi ? 'शेड्यूल ट्रिप्स' : 'Scheduled Trips',
          value: '03',
        ),
        _StatRow(
          icon: Icons.local_shipping_rounded,
          color: const Color(0xFFF59E0B),
          label: _isHindi ? 'चालू ट्रिप्स' : 'In-Transit Trips',
          value: '02',
        ),
        _StatRow(
          icon: Icons.task_alt_rounded,
          color: const Color(0xFF22C55E),
          label: _isHindi ? 'पूर्ण ट्रिप्स' : 'Ended Trips',
          value: '76',
        ),
        _StatRow(
          icon: Icons.cancel_rounded,
          color: const Color(0xFFEF4444),
          label: _isHindi ? 'रद्द ट्रिप्स' : 'Cancelled Trips',
          value: '06',
        ),
      ],
    );
  }

  Widget _buildInTransitTableCard(
    List<_TransitTripRow> trips, {
    required int totalCount,
    required int safePage,
    required int totalPages,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _isHindi ? 'चालू ट्रिप्स (In-Transit)' : 'In-Transit Trips',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() {
                    _searchQuery = v;
                    _pageIndex = 0;
                  }),
                  decoration: InputDecoration(
                    hintText: _isHindi ? 'खोजें...' : 'Search...',
                    isDense: true,
                    prefixIcon: const Icon(Icons.search, size: 18),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _searchQuery = '';
                                _pageIndex = 0;
                              });
                            },
                          ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFEAF2FC)),
              columns: [
                DataColumn(label: Text(_isHindi ? 'ट्रिप #' : 'Trip#')),
                DataColumn(label: Text(_isHindi ? 'वाहन' : 'Vehicle')),
                DataColumn(label: Text(_isHindi ? 'ड्राइवर' : 'Driver')),
                DataColumn(label: Text(_isHindi ? 'ट्रैकिंग #' : 'Tracking#')),
                DataColumn(label: Text(_isHindi ? 'समय' : 'Created At')),
                DataColumn(label: Text(_isHindi ? 'स्रोत' : 'Source')),
                DataColumn(label: Text(_isHindi ? 'कमीशन' : 'Comm.')),
              ],
              rows: trips
                  .map(
                    (t) => DataRow(
                      cells: [
                        DataCell(Text(t.tripId)),
                        DataCell(Text(t.vehicle)),
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.driver, style: const TextStyle(fontSize: 12.5)),
                              Text(
                                'Phone: ${t.phone}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                        DataCell(
                          Text(
                            t.trackingId,
                            style: const TextStyle(
                              color: _headerBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        DataCell(Text(t.createdAt)),
                        DataCell(Text(t.source)),
                        DataCell(
                          Text(
                            t.source == 'Direct Fleet' ? '₹0' : '₹${t.commission}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: t.source == 'Direct Fleet'
                                  ? const Color(0xFF16A34A)
                                  : _plum,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Page ${safePage + 1} of $totalPages · Total $totalCount',
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: safePage > 0
                    ? () => setState(() => _pageIndex = safePage - 1)
                    : null,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: safePage < totalPages - 1
                    ? () => setState(() => _pageIndex = safePage + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAutoQrFeedCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isHindi
                ? 'ऑटो-सेटलमेंट QR फ़ीड (वाहन-लिंक्ड)'
                : 'Auto-Settlement QR Feed (Vehicle-Linked)',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 10),
          ..._qrDeposits.map(
            (log) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${log.vehicleNo} · ${log.partyName}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${log.refId} · ${log.source}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${log.amount}',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      Text(
                        log.status,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGiftVoucherCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isHindi ? 'गिफ़्ट वाउचर मैनेजर' : 'Gift Voucher Manager',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: Color(0xFF1F2937),
                ),
              ),
              TextButton.icon(
                onPressed: _openCreateVoucherDialog,
                icon: const Icon(Icons.add_card_rounded, color: _headerBlue),
                label: Text(_isHindi ? 'नया वाउचर' : 'Add Voucher'),
              ),
            ],
          ),
          ..._vouchers.map(
            (v) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${v.code} · ₹${v.amount}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: _plum,
                        ),
                      ),
                      Text(
                        '${v.title} (${v.audience})',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ),
                  Switch(
                    value: v.active,
                    activeColor: _headerBlue,
                    onChanged: (val) => setState(() => v.active = val),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKycControlCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isHindi
                ? 'KYC सत्यापन व ब्लॉक कंट्रोल'
                : 'KYC Verification & Block Control',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 10),
          ..._partners.map(
            (p) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.blocked
                    ? const Color(0xFFFEF2F2)
                    : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${p.name} · ${p.role}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${p.city} · ${p.vehicleNo}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => p.verified = !p.verified),
                    child: Text(
                      p.verified
                          ? (_isHindi ? 'सत्यापित' : 'Verified')
                          : (_isHindi ? 'मंज़ूर करें' : 'Approve'),
                    ),
                  ),
                  const SizedBox(width: 4),
                  OutlinedButton(
                    onPressed: () => setState(() => p.blocked = !p.blocked),
                    child: Text(
                      p.blocked
                          ? (_isHindi ? 'अनलॉक' : 'Unblock')
                          : (_isHindi ? 'ब्लॉक' : 'Block'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBlueKpi extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _TopBlueKpi({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMoneyBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniMoneyBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<_StatRow> rows;

  const _SectionCard({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 10),
          ...rows,
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _StatRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF374151)),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _SummaryMiniCard extends StatelessWidget {
  final String title;
  final List<(String, String, Color)> items;

  const _SummaryMiniCard({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: items
                .map(
                  (e) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.$1,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: e.$3,
                        ),
                      ),
                      Text(
                        e.$2,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
