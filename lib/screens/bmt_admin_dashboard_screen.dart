import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/bmt_suite_core.dart';
import '../services/bmt_local_store.dart';

enum _AudienceGroup { all, customers, drivers, transporters, single }

class _SyncedContactItem {
  final String name;
  final String phone;
  final String relation;

  const _SyncedContactItem({
    required this.name,
    required this.phone,
    required this.relation,
  });
}

class _FleetMemberRecord {
  final String id;
  final String name;
  final String phone;
  final String role; // Customer | Driver | Transporter
  final String linkedAppName;
  final String linkedPackage;
  final String vehicleNo;
  final String firmOrCity;
  final bool locationPerm;
  final bool contactsPerm;
  final bool notificationPerm;
  final String liveStatus; // Active | Moving | Idle | Alert
  final String problemNote;
  final String otpStatus;
  final LatLng coords;
  final List<_SyncedContactItem> syncedContacts;

  const _FleetMemberRecord({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.linkedAppName,
    required this.linkedPackage,
    required this.vehicleNo,
    required this.firmOrCity,
    required this.locationPerm,
    required this.contactsPerm,
    required this.notificationPerm,
    required this.liveStatus,
    required this.problemNote,
    required this.otpStatus,
    required this.coords,
    required this.syncedContacts,
  });
}

class BmtAdminDashboardScreen extends StatefulWidget {
  const BmtAdminDashboardScreen({super.key});

  @override
  State<BmtAdminDashboardScreen> createState() =>
      _BmtAdminDashboardScreenState();
}

class _BmtAdminDashboardScreenState extends State<BmtAdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  static const Color _navy = Color(0xFF0F172A);
  static const Color _plum = Color(0xFF4A154B);
  static const Color _green = Color(0xFF16A34A);
  static const Color _sky = Color(0xFF0EA5E9);
  static const Color _bg = Color(0xFFF1F5F9);

  late final TabController _tabCtrl;
  final _commCtrl = TextEditingController();
  final _rateCtrl = TextEditingController();
  final _directFleetCommCtrl = TextEditingController();
  final _newTruckCtrl = TextEditingController();
  final _newFirmCtrl = TextEditingController();

  bool _savingRules = false;
  bool _directFleetCommissionEnabled = false;
  double _directFleetCommissionPct = 0;

  String? _selectedMemberId;
  String _contactRoleFilter = 'All';

  final List> _auditTrail = [
    {
      'actor': 'Admin Control',
      'action': 'Direct Fleet Commission set to 0% (OFF)',
      'time': 'आज, 09:30 AM',
    },
  ];

  final List> _notificationLog = [
    {
      'target': 'All Drivers',
      'channel': 'Push + WhatsApp',
      'message': 'NH-48 पर लाइव GPS चालू रखें और OTP के बिना माल न उतारें।',
      'time': 'आज, 10:15 AM',
    },
  ];

  final List<_FleetMemberRecord> _members = const [
    _FleetMemberRecord(
      id: 'USR-101',
      name: 'मंगला स्टील कॉर्पोरेशन',
      phone: '9024780201',
      role: 'Customer',
      linkedAppName: 'BookMyTrucks (Customer)',
      linkedPackage: 'com.bookmytrucks.app.customer',
      vehicleNo: '-',
      firmOrCity: 'नीम का थाना · शाहपुरा रोड',
      locationPerm: true,
      contactsPerm: true,
      notificationPerm: true,
      liveStatus: 'Active',
      problemNote: 'कोई समस्या नहीं',
      otpStatus: 'OTP Verified',
      coords: LatLng(27.7355, 75.7885),
      syncedContacts: [
        _SyncedContactItem(
          name: 'रामसिंह',
          phone: '9829011122',
          relation: 'साइट इंचार्ज',
        ),
        _SyncedContactItem(
          name: 'गोपाल जी',
          phone: '9414022233',
          relation: 'मुनीम',
        ),
      ],
    ),
    _FleetMemberRecord(
      id: 'DRV-204',
      name: 'सुरेश गुर्जर',
      phone: '9828044511',
      role: 'Driver',
      linkedAppName: 'BMT Driver',
      linkedPackage: 'com.bookmytrucks.app.driver',
      vehicleNo: 'RJ23GB4410',
      firmOrCity: 'कोटपूतली → जयपुर',
      locationPerm: true,
      contactsPerm: true,
      notificationPerm: true,
      liveStatus: 'Moving',
      problemNote: 'कोई समस्या नहीं',
      otpStatus: 'OTP Active',
      coords: LatLng(27.3912, 75.9618),
      syncedContacts: [
        _SyncedContactItem(
          name: 'घर नंबर',
          phone: '9782055112',
          relation: 'परिवार',
        ),
        _SyncedContactItem(
          name: 'अजय मैकेनिक',
          phone: '9929011884',
          relation: 'रोड असिस्ट',
        ),
      ],
    ),
    _FleetMemberRecord(
      id: 'DRV-209',
      name: 'विनोद यादव',
      phone: '9636011982',
      role: 'Driver',
      linkedAppName: 'BMT Driver',
      linkedPackage: 'com.bookmytrucks.app.driver',
      vehicleNo: 'RJ14GC8891',
      firmOrCity: 'डाबला → दिल्ली',
      locationPerm: true,
      contactsPerm: false,
      notificationPerm: true,
      liveStatus: 'Alert',
      problemNote: 'GPS 18 मिनट से अपडेट नहीं हुआ · टोल के पास रुका',
      otpStatus: 'Pending Delivery OTP',
      coords: LatLng(27.9520, 76.1850),
      syncedContacts: [
        _SyncedContactItem(
          name: 'कंट्रोल रूम',
          phone: '9024780201',
          relation: 'डिस्पैच',
        ),
      ],
    ),
    _FleetMemberRecord(
      id: 'TRN-302',
      name: 'शेखावाटी लॉजिस्टिक्स',
      phone: '9413377610',
      role: 'Transporter',
      linkedAppName: 'BMT Transporter',
      linkedPackage: 'com.bookmytrucks.app.transporter',
      vehicleNo: 'RJ14GC8891',
      firmOrCity: 'सीकर / नीम का थाना',
      locationPerm: true,
      contactsPerm: true,
      notificationPerm: true,
      liveStatus: 'Idle',
      problemNote: '1 लोड की बिल्टी अप्रूवल पेंडिंग',
      otpStatus: 'Bilty Pending',
      coords: LatLng(27.6094, 75.1399),
      syncedContacts: [
        _SyncedContactItem(
          name: 'डिस्पैच डेस्क',
          phone: '9413377611',
          relation: 'ऑफ़िस',
        ),
        _SyncedContactItem(
          name: 'फ्लैट मैनेजर',
          phone: '9829066554',
          relation: 'ट्रक लॉक इंचार्ज',
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 6, vsync: this);
    final store = BmtStore.instance;
    _commCtrl.text = store.commissionPct.toStringAsFixed(1);
    _rateCtrl.text = store.baseRatePerKm.toStringAsFixed(0);
    _directFleetCommCtrl.text = _directFleetCommissionPct.toStringAsFixed(1);
    store.initFirebaseAndSync();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _commCtrl.dispose();
    _rateCtrl.dispose();
    _directFleetCommCtrl.dispose();
    _newTruckCtrl.dispose();
    _newFirmCtrl.dispose();
    super.dispose();
  }

  double get effectiveDirectFleetPct =>
      _directFleetCommissionEnabled ? _directFleetCommissionPct : 0.0;

  Future<void> _saveMarginRules() async {
    final comm = double.tryParse(_commCtrl.text.trim());
    final rate = double.tryParse(_rateCtrl.text.trim());
    final directPct = double.tryParse(_directFleetCommCtrl.text.trim()) ?? 0;

    if (comm == null || rate == null || comm < 0 || rate <= 0 || directPct < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('कृपया सही Commission %, ₹/KM और Direct Fleet % डालें।'),
        ),
      );
      return;
    }

    setState(() => _savingRules = true);
    _directFleetCommissionPct = directPct;
    await BmtStore.instance.updateRules(comm: comm, rate: rate);

    _auditTrail.insert(0, {
      'actor': 'Admin',
      'action':
          'Standard: $comm% · Rate: ₹$rate/KM · Direct Fleet: ${_directFleetCommissionEnabled ? "ON ($directPct%)" : "OFF (0%)"}',
      'time': 'अभी',
    });

    if (!mounted) return;
    setState(() => _savingRules = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _green,
        content: Text(
          'नियम सिंक हो गए · Direct Fleet: ${effectiveDirectFleetPct.toStringAsFixed(1)}%',
        ),
      ),
    );
  }

  Future<void> _addManualTruckLock() async {
    final truck = _newTruckCtrl.text.trim().toUpperCase();
    final firm = _newFirmCtrl.text.trim();
    if (truck.isEmpty || firm.isEmpty) return;

    final ok = await BmtStore.instance.lockTruck(truck, firm);
    if (!mounted) return;
    if (ok) {
      _newTruckCtrl.clear();
      _newFirmCtrl.clear();
      _auditTrail.insert(0, {
        'actor': 'Admin',
        'action': 'Locked $truck → $firm',
        'time': 'अभी',
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _green,
          content: Text('$truck को $firm के लिए लॉक किया गया।'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('$truck पहले से किसी दूसरे ट्रांसपोर्टर के पास लॉक है।'),
        ),
      );
    }
  }

  Future<void> _releaseLock(String truckNo) async {
    await BmtLocalStore.releaseTruckLock(truckNo);
    final updated = await BmtLocalStore.loadTruckLocks();
    BmtStore.instance.truckLocks = updated;
    _auditTrail.insert(0, {
      'actor': 'Admin',
      'action': 'Unlocked $truckNo',
      'time': 'अभी',
    });
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$truckNo का लॉक खोल दिया गया।')),
    );
  }

  Future<void> _openWhatsApp({
    required String phone,
    required String message,
  }) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final intlPhone =
        cleanPhone.length == 10 ? '91$cleanPhone' : cleanPhone;
    final uri = Uri.parse(
      'https://wa.me/$intlPhone?text=${Uri.encodeComponent(message)}',
    );
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WhatsApp नहीं खुल सका।')),
      );
    }
  }

  Future<void> _openDispatchPopup({
    _FleetMemberRecord? singleMember,
    _AudienceGroup initialGroup = _AudienceGroup.all,
  }) async {
    _AudienceGroup group =
        singleMember != null ? _AudienceGroup.single : initialGroup;
    _FleetMemberRecord targetMember = singleMember ?? _members.first;
    final msgCtrl = TextEditingController(
      text: singleMember != null
          ? 'नमस्ते ${singleMember.name} (${singleMember.linkedAppName}), BookMyTrucks कंट्रोल रूम से अपडेट: '
          : 'BookMyTrucks अपडेट: कृपया अपनी लोकेशन, OTP और स्टेटस अपडेट रखें।',
    );

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          String audienceLabel() {
            switch (group) {
              case _AudienceGroup.all:
                return 'All 3 Apps (Customer + Driver + Transporter)';
              case _AudienceGroup.customers:
                return 'All Customers';
              case _AudienceGroup.drivers:
                return 'All Drivers';
              case _AudienceGroup.transporters:
                return 'All Transporters';
              case _AudienceGroup.single:
                return '${targetMember.name} · ${targetMember.linkedAppName} (${targetMember.phone})';
            }
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Text(
              'Notification & WhatsApp Dispatch',
              style: TextStyle(color: _navy, fontWeight: FontWeight.w900),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<_AudienceGroup>(
                    value: group,
                    decoration: const InputDecoration(
                      labelText: 'भेजने का दायरा (Single / Bulk)',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: _AudienceGroup.single,
                        child: Text('Single (किसी एक को अलग से)'),
                      ),
                      DropdownMenuItem(
                        value: _AudienceGroup.drivers,
                        child: Text('All Drivers (एक साथ)'),
                      ),
                      DropdownMenuItem(
                        value: _AudienceGroup.customers,
                        child: Text('All Customers (एक साथ)'),
                      ),
                      DropdownMenuItem(
                        value: _AudienceGroup.transporters,
                        child: Text('All Transporters (एक साथ)'),
                      ),
                      DropdownMenuItem(
                        value: _AudienceGroup.all,
                        child: Text('Everyone / तीनों ऐप्स (एक साथ)'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => group = v);
                    },
                  ),
                  if (group == _AudienceGroup.single) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: targetMember.id,
                      decoration: const InputDecoration(
                        labelText: 'व्यक्ति / ऐप चुनें',
                        border: OutlineInputBorder(),
                      ),
                      items: _members
                          .map(
                            (m) => DropdownMenuItem(
                              value: m.id,
                              child: Text(
                                '${m.name} · ${m.linkedAppName}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (id) {
                        if (id == null) return;
                        final found = _members.firstWhere((m) => m.id == id);
                        setDialogState(() => targetMember = found);
                      },
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: msgCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'मैसेज / नोटिफिकेशन टेक्स्ट',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('बंद करें'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final text = msgCtrl.text.trim();
                  if (text.isEmpty) return;
                  final phone = group == _AudienceGroup.single
                      ? targetMember.phone
                      : '9024780201';
                  setState(() {
                    _notificationLog.insert(0, {
                      'target': audienceLabel(),
                      'channel': 'WhatsApp',
                      'message': text,
                      'time': 'अभी',
                    });
                  });
                  Navigator.of(ctx).pop();
                  await _openWhatsApp(phone: phone, message: text);
                },
                icon: const Icon(Icons.chat_rounded, color: _green),
                label: const Text('WhatsApp'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: _plum),
                onPressed: () {
                  final text = msgCtrl.text.trim();
                  if (text.isEmpty) return;
                  setState(() {
                    _notificationLog.insert(0, {
                      'target': audienceLabel(),
                      'channel': 'App Notification',
                      'message': text,
                      'time': 'अभी',
                    });
                  });
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: _green,
                      content: Text('नोटिफिकेशन भेजा गया: ${audienceLabel()}'),
                    ),
                  );
                },
                icon: const Icon(Icons.notifications_active_rounded),
                label: const Text('Send Alert'),
              ),
            ],
          );
        },
      ),
    );
    msgCtrl.dispose();
  }

  Widget _statCard({
    required String label,
    required String value,
    required Color color,
    required IconData icon,
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: _navy,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOverviewTab(BmtStore store) {
    final totalLoads = store.loads.length;
    final heavyLoads = store.loads.where((l) => l.isHeavy).length;
    final lightLoads = totalLoads - heavyLoads;
    final directFleetLoads = store.loads.where((l) => l.isDirectFleet).length;
    final totalGrossFare =
        store.loads.fold<int>(0, (sum, l) => sum + l.fareInr);
    final totalProfitComm =
        store.loads.fold<int>(0, (sum, l) => sum + l.commissionInr);
    final alertCount = _members.where((m) => m.liveStatus == 'Alert').length;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.38,
          children: [
            _statCard(
              label: 'कुल प्रॉफिट (Comm.)',
              value: '₹$totalProfitComm',
              color: _green,
              icon: Icons.account_balance_wallet_rounded,
              subtitle: 'Standard: ${store.commissionPct}%',
            ),
            _statCard(
              label: 'कुल भाड़ा (Gross)',
              value: '₹$totalGrossFare',
              color: _plum,
              icon: Icons.currency_rupee_rounded,
              subtitle: '$totalLoads loads',
            ),
            _statCard(
              label: 'Heavy / Light',
              value: '$heavyLoads / $lightLoads',
              color: _sky,
              icon: Icons.local_shipping_rounded,
              subtitle: 'Direct Fleet: $directFleetLoads',
            ),
            _statCard(
              label: 'Live Alerts',
              value: '$alertCount',
              color: Colors.red.shade700,
              icon: Icons.warning_amber_rounded,
              subtitle: 'Locks: ${store.truckLocks.length}',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: _plum),
              onPressed: () =>
                  _openDispatchPopup(initialGroup: _AudienceGroup.all),
              icon: const Icon(Icons.campaign_rounded),
              label: const Text('Bulk Notify (All 3 Apps)'),
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  _openDispatchPopup(initialGroup: _AudienceGroup.drivers),
              icon: const Icon(Icons.local_shipping_rounded),
              label: const Text('All Drivers'),
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  _openDispatchPopup(singleMember: _members.first),
              icon: const Icon(Icons.person_rounded),
              label: const Text('Single Alert'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Profit Margin & Direct Fleet Commission Control',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Standard Comm %',
                        border: OutlineInputBorder(),
                        suffixText: '%',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _rateCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Base Rate',
                        border: OutlineInputBorder(),
                        prefixText: '₹',
                        suffixText: '/KM',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _directFleetCommissionEnabled,
                activeColor: _green,
                title: const Text(
                  'Direct Fleet Commission (Transporter Trucks)',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
                subtitle: Text(
                  _directFleetCommissionEnabled
                      ? 'ON: भविष्य में Direct Fleet पर ${effectiveDirectFleetPct.toStringAsFixed(1)}% कमीशन लागू होगा'
                      : 'OFF: अभी 0% (₹0 कमीशन — जैसा तय था)',
                ),
                onChanged: (v) =>
                    setState(() => _directFleetCommissionEnabled = v),
              ),
              if (_directFleetCommissionEnabled) ...[
                const SizedBox(height: 6),
                TextField(
                  controller: _directFleetCommCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Direct Fleet Commission % (Future)',
                    border: OutlineInputBorder(),
                    suffixText: '%',
                  ),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _savingRules ? null : _saveMarginRules,
                style: FilledButton.styleFrom(
                  backgroundColor: _navy,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: _savingRules
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.sync_rounded),
                label: const Text(
                  'SAVE & SYNC TO ALL 3 APPS',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Admin Audit Trail (बदलाव का रिकॉर्ड)',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
        ),
        const SizedBox(height: 6),
        ..._auditTrail.map(
          (item) => Card(
            margin: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.history_rounded, color: _navy),
              title: Text(item['action'] ?? ''),
              subtitle: Text('By ${item['actor']} · ${item['time']}'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLiveMapTab() {
    final selected = _members.firstWhere(
      (m) => m.id == _selectedMemberId,
      orElse: () => _members[1],
    );

    return Column(
      children: [
        SizedBox(
          height: 290,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: selected.coords,
              initialZoom: 8.2,
            ),
            children: [
              TileLayer(
                urlTemplate: BmtBrandTheme.osmTileUrl,
                userAgentPackageName: BmtBrandTheme.osmUserAgent,
              ),
              MarkerLayer(
                markers: _members
                    .map(
                      (m) => Marker(
                        point: m.coords,
                        width: 118,
                        height: 56,
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedMemberId = m.id),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: m.liveStatus == 'Alert'
                                      ? Colors.red.shade700
                                      : _navy,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  m.vehicleNo == '-' ? m.role : m.vehicleNo,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.local_shipping_rounded,
                                color: m.liveStatus == 'Alert'
                                    ? Colors.red.shade700
                                    : _green,
                                size: 26,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: _members.map((m) {
              final isAlert = m.liveStatus == 'Alert';
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: isAlert ? Colors.red.shade300 : Colors.transparent,
                  ),
                ),
                child: ListTile(
                  onTap: () => setState(() => _selectedMemberId = m.id),
                  leading: CircleAvatar(
                    backgroundColor:
                        isAlert ? Colors.red.shade50 : const Color(0xFFDCFCE7),
                    child: Icon(
                      isAlert
                          ? Icons.warning_amber_rounded
                          : Icons.my_location_rounded,
                      color: isAlert ? Colors.red.shade700 : _green,
                    ),
                  ),
                  title: Text(
                    '${m.name} · ${m.vehicleNo == '-' ? m.role : m.vehicleNo}',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  subtitle: Text(
                    '${m.linkedAppName} · ${m.firmOrCity}\n${m.problemNote} · ${m.otpStatus}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chat_rounded, color: _green),
                        onPressed: () => _openWhatsApp(
                          phone: m.phone,
                          message:
                              'नमस्ते ${m.name}, आपकी लोकेशन/समस्या (${m.problemNote}) पर अपडेट दें।',
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.notifications_active_rounded,
                          color: _plum,
                        ),
                        onPressed: () => _openDispatchPopup(singleMember: m),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildContactsAndLinksTab() {
    final visible = _contactRoleFilter == 'All'
        ? _members
        : _members.where((m) => m.role == _contactRoleFilter).toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Wrap(
          spacing: 8,
          children: ['All', 'Customer', 'Driver', 'Transporter']
              .map(
                (r) => ChoiceChip(
                  label: Text(r),
                  selected: _contactRoleFilter == r,
                  onSelected: (_) => setState(() => _contactRoleFilter = r),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        ...visible.map(
          (m) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${m.name} (${m.role})',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(m.linkedAppName),
                        backgroundColor: const Color(0xFFF3E8FF),
                      ),
                    ],
                  ),
                  Text(
                    'Linked App ID: ${m.linkedPackage} · +91 ${m.phone}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Synced Contacts List:',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  ...m.syncedContacts.map(
                    (c) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.contacts_rounded, color: _plum),
                      title: Text('${c.name} · ${c.phone}'),
                      subtitle: Text(c.relation),
                      trailing: IconButton(
                        icon: const Icon(Icons.chat_rounded, color: _green),
                        onPressed: () => _openWhatsApp(
                          phone: c.phone,
                          message:
                              'नमस्ते ${c.name}, ${m.name} (${m.linkedAppName}) के रेफ़रेंस से BookMyTrucks अपडेट।',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionsAndCommsTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: _plum),
                onPressed: () =>
                    _openDispatchPopup(initialGroup: _AudienceGroup.all),
                icon: const Icon(Icons.send_rounded),
                label: const Text('सबको मैसेज / अलर्ट'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    _openDispatchPopup(initialGroup: _AudienceGroup.single),
                icon: const Icon(Icons.person_search_rounded),
                label: const Text('एक-एक करके चुनें'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._members.map(
          (m) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${m.name} · ${m.linkedAppName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14.5,
                        ),
                      ),
                      Text(
                        '+91 ${m.phone}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _plum,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('गाड़ी: ${m.vehicleNo} · ${m.firmOrCity}'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Chip(
                        label: Text(
                          'Location: ${m.locationPerm ? 'Allowed' : 'Denied'}',
                        ),
                      ),
                      Chip(
                        label: Text(
                          'Contacts: ${m.contactsPerm ? 'Allowed' : 'Denied'}',
                        ),
                      ),
                      Chip(
                        label: Text(
                          'Notify: ${m.notificationPerm ? 'Allowed' : 'Denied'}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _openDispatchPopup(singleMember: m),
                        icon: const Icon(Icons.notifications_rounded, size: 18),
                        label: const Text('Notify'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: _green),
                        onPressed: () => _openWhatsApp(
                          phone: m.phone,
                          message:
                              'नमस्ते ${m.name}, BookMyTrucks से संदेश है।',
                        ),
                        icon: const Icon(Icons.chat_rounded, size: 18),
                        label: const Text('WhatsApp'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'भेजे गए नोटिफिकेशन / मैसेज लॉग',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
        ),
        const SizedBox(height: 6),
        ..._notificationLog.map(
          (log) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text('${log['target']} · ${log['channel']}'),
              subtitle: Text(log['message'] ?? ''),
              trailing: Text(
                log['time'] ?? '',
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadsTab(BmtStore store) {
    if (store.loads.isEmpty) {
      return const Center(child: Text('अभी कोई बुकिंग उपलब्ध नहीं है।'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: store.loads.length,
      itemBuilder: (_, i) {
        final l = store.loads[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${l.id} · ${l.pickup} → ${l.drop}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14.5,
                        color: _navy,
                      ),
                    ),
                  ),
                  Chip(label: Text(l.status)),
                ],
              ),
              Text(
                '${l.vehicleType} · ${l.material} · ${l.weightTon}T · Fare ₹${l.fareInr} · Profit ₹${l.commissionInr} · OTP ${l.otp}',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () =>
                        store.setStatus(l.id, 'Bilty Approved & Assigned'),
                    child: const Text('Approve Bilty'),
                  ),
                  OutlinedButton(
                    onPressed: () => store.setStatus(l.id, 'In Transit'),
                    child: const Text('In Transit'),
                  ),
                  OutlinedButton(
                    onPressed: () => store.setStatus(l.id, 'Delivered'),
                    child: const Text('Delivered'),
                  ),
                  TextButton(
                    onPressed: () => store.removeLoad(l.id),
                    child: const Text(
                      'Delete',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTruckLocksTab(BmtStore store) {
    final entries = store.truckLocks.entries.toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Add / Lock Truck (1 Truck = 1 Transporter)',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newTruckCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Truck No (RJ14...)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _newFirmCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Transporter Firm',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _addManualTruckLock,
                style: FilledButton.styleFrom(backgroundColor: _navy),
                child: const Text('LOCK TRUCK'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...entries.map(
          (e) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.lock_rounded, color: _plum),
              title: Text(
                e.key,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              subtitle: Text('Assigned Firm: ${e.value}'),
              trailing: TextButton(
                onPressed: () => _releaseLock(e.key),
                child: const Text(
                  'Unlock',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = BmtStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: _bg,
          appBar: AppBar(
            backgroundColor: _navy,
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BMT Admin Command Center',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Live Map · Contacts · WhatsApp · Direct Fleet Margin',
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: _green,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              isScrollable: true,
              tabs: const [
                Tab(text: 'Overview & Margin'),
                Tab(text: 'Live Map'),
                Tab(text: 'Contacts & Links'),
                Tab(text: 'Permissions & Comms'),
                Tab(text: 'All Loads'),
                Tab(text: 'Truck Locks'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabCtrl,
            children: [
              _buildOverviewTab(store),
              _buildLiveMapTab(),
              _buildContactsAndLinksTab(),
              _buildPermissionsAndCommsTab(),
              _buildLoadsTab(store),
              _buildTruckLocksTab(store),
            ],
          ),
        );
      },
    );
  }
}
