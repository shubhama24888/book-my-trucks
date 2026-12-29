import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _TransitTripRow {
  final String tripId;
  final String vehicle;
  final String driver;
  final String phone;
  final String trackingId;
  final String createdAt;
  final String route;
  final int fare;

  const _TransitTripRow({
    required this.tripId,
    required this.vehicle,
    required this.driver,
    required this.phone,
    required this.trackingId,
    required this.createdAt,
    required this.route,
    required this.fare,
  });
}

class _PartnerKycRow {
  final String name;
  final String role;
  final String city;
  bool verified;
  bool blocked;

  _PartnerKycRow({
    required this.name,
    required this.role,
    required this.city,
    required this.verified,
    required this.blocked,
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
  double _marginRate = 0.14; // 14% platform profit margin
  String _searchQuery = '';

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
    'Profit & Margin',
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
    'प्रॉफिट मार्जिन',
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
    Icons.trending_up_rounded,
    Icons.pie_chart_rounded,
  ];

  final List<_TransitTripRow> _trips = const [
    _TransitTripRow(
      tripId: 'TR0138',
      vehicle: 'RJ23GA4412 (17ft)',
      driver: 'Ramesh Gurjar',
      phone: '98290XXXXX',
      trackingId: '31892900',
      createdAt: '29/12/2026 09:23:28',
      route: 'Neem Ka Thana -> Jaipur',
      fare: 10480,
    ),
    _TransitTripRow(
      tripId: 'TR0139',
      vehicle: 'RJ14GC8891 (22ft)',
      driver: 'Suresh Yadav',
      phone: '98281XXXXX',
      trackingId: '31892941',
      createdAt: '29/12/2026 10:05:12',
      route: 'Kotputli -> Delhi',
      fare: 18600,
    ),
    _TransitTripRow(
      tripId: 'TR0140',
      vehicle: 'RJ23GB1120 (3W)',
      driver: 'Vikram Jat',
      phone: '97840XXXXX',
      trackingId: '31892988',
      createdAt: '29/12/2026 10:18:45',
      route: 'Neem Ka Thana -> Sikar',
      fare: 2150,
    ),
  ];

  final List<_PartnerKycRow> _partners = [
    _PartnerKycRow(
      name: 'Mangala Steel Trade',
      role: 'Customer',
      city: 'Neem Ka Thana',
      verified: true,
      blocked: false,
    ),
    _PartnerKycRow(
      name: 'Ramesh Gurjar',
      role: 'Driver',
      city: 'Jaipur',
      verified: true,
      blocked: false,
    ),
    _PartnerKycRow(
      name: 'Shekhawati Fleet Co.',
      role: 'Transporter',
      city: 'Kotputli',
      verified: false,
      blocked: false,
    ),
    _PartnerKycRow(
      name: 'Aravali Cargo Movers',
      role: 'Transporter',
      city: 'Sikar',
      verified: false,
      blocked: false,
    ),
  ];

  int get _grossFreight =>
      _trips.fold<int>(0, (sum, t) => sum + t.fare) + 117270;

  int get _profitAmount => (_grossFreight * _marginRate).round();

  int get _payoutAmount => _grossFreight - _profitAmount;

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
          t.route.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: _bgGrey,
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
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
                          _isHindi ? 'एडमिन कंट्रोल पैनल' : 'Admin Control Panel',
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
                    size: 20,
                  ),
                  title: Text(
                    navLabels[index],
                    style: TextStyle(
                      color: active ? _headerBlue : const Color(0xFF1F2937),
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  onTap: () {
                    setState(() => _navIndex = index);
                    Navigator.of(context).pop();
                  },
                );
              }),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: _headerBlue,
        foregroundColor: Colors.white,
        elevation: 0,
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
            padding: EdgeInsets.only(right: 12),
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          return ListView(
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
                    Expanded(child: _buildRightSummaryStack()),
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
                    SizedBox(width: 320, child: _buildTripDetailsCard()),
                    const SizedBox(width: 12),
                    Expanded(child: _buildInTransitTableCard(filteredTrips)),
                  ],
                )
              else ...[
                _buildTripDetailsCard(),
                const SizedBox(height: 12),
                _buildInTransitTableCard(filteredTrips),
              ],
              const SizedBox(height: 14),
              _buildKycControlCard(),
            ],
          );
        },
      ),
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
            .map((c) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: c,
                  ),
                ))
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
                    ? 'प्रॉफिट मार्जिन व रेवेन्यू ऑडिट'
                    : 'Profit Margin & Revenue Audit',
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
                  label: _isHindi ? 'नेट प्रॉफिट' : 'Net Profit',
                  value: '₹$_profitAmount',
                  color: const Color(0xFF16A34A),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniMoneyBox(
                  label: _isHindi ? 'ड्राइवर/फ़्लीट पेआउट' : 'Fleet Payout',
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
                  ('01', 'Open', Color(0xFFF59E0B)),
                  ('03', 'Resolved', Color(0xFF22C55E)),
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
            ('07', 'PUC', Color(0xFFF59E0B)),
            ('11', 'Insurance', Color(0xFF22C55E)),
            ('06', 'Fitness', Color(0xFFEA580C)),
            ('01', 'Permit', Color(0xFFEF4444)),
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

  Widget _buildInTransitTableCard(List<_TransitTripRow> trips) {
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
                width: 190,
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: _isHindi ? 'खोजें...' : 'Search',
                    isDense: true,
                    prefixIcon: const Icon(Icons.search, size: 18),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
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
              headingRowHeight: 36,
              columns: const [
                DataColumn(label: Text('Trip#')),
                DataColumn(label: Text('Vehicle')),
                DataColumn(label: Text('Driver')),
                DataColumn(label: Text('Tracking#')),
                DataColumn(label: Text('Created At')),
                DataColumn(label: Text('Fare')),
              ],
              rows: trips
                  .map(
                    (t) => DataRow(
                      cells: [
                        DataCell(Text(t.tripId)),
                        DataCell(Text(t.vehicle)),
                        DataCell(Text('${t.driver}\n${t.phone}')),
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
                        DataCell(Text('₹${t.fare}')),
                      ],
                    ),
                  )
                  .toList(),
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
                ? 'पार्टनर KYC और ब्लॉक कंट्रोल'
                : 'Partner KYC & Block Control',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 10),
          ...List.generate(_partners.length, (i) {
            final p = _partners[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _bgGrey,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${p.role} · ${p.city} · ${p.blocked ? "BLOCKED" : (p.verified ? "KYC OK" : "PENDING")}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => p.verified = true),
                    child: Text(_isHindi ? 'मंज़ूर' : 'Approve'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => p.blocked = !p.blocked),
                    child: Text(
                      p.blocked
                          ? (_isHindi ? 'अनलॉक' : 'Unblock')
                          : (_isHindi ? 'ब्लॉक' : 'Block'),
                      style: const TextStyle(color: Colors.red),
                    ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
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
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.5,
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
              fontSize: 14.5,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),
          ...rows.map(
            (r) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: r.color.withValues(alpha: 0.14),
                    child: Icon(r.icon, size: 15, color: r.color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      r.label,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
                    ),
                  ),
                  Text(
                    r.value,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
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

class _StatRow {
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
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items
                .map(
                  (it) => Column(
                    children: [
                      Text(
                        it.$1,
                        style: TextStyle(
                          color: it.$3,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        it.$2,
                        style: const TextStyle(
                          fontSize: 10.5,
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
