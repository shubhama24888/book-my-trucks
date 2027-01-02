import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/bmt_local_store.dart';

enum BmtRole { customer, driver, transporter, admin }

class BmtBrandTheme {
  static const Color green = Color(0xFF16A34A);
  static const Color greenDark = Color(0xFF15803D);
  static const Color sky = Color(0xFF0EA5E9);
  static const Color bg = Color(0xFFF3F9F6);
  static const Color ink = Color(0xFF0F172A);

  static const String osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String osmUserAgent = 'com.bookmytrucks.app';

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: green,
        brightness: Brightness.light,
        primary: green,
        secondary: sky,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: ink,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
    );
  }
}

class BmtLoadRecord {
  final String id;
  final String pickup;
  final String drop;
  final String stop2;
  final String vehicleType;
  final bool isHeavy;
  final bool isDirectFleet;
  final String material;
  final double weightTon;
  final double distanceKm;
  final int fareInr;
  final int commissionInr;
  final String otp;
  String status;

  BmtLoadRecord({
    required this.id,
    required this.pickup,
    required this.drop,
    this.stop2 = '',
    required this.vehicleType,
    required this.isHeavy,
    this.isDirectFleet = false,
    required this.material,
    required this.weightTon,
    required this.distanceKm,
    required this.fareInr,
    required this.commissionInr,
    required this.otp,
    required this.status,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'pickup': pickup,
        'drop': drop,
        'stop2': stop2,
        'vehicleType': vehicleType,
        'isHeavy': isHeavy,
        'isDirectFleet': isDirectFleet,
        'material': material,
        'weightTon': weightTon,
        'distanceKm': distanceKm,
        'fareInr': fareInr,
        'commissionInr': commissionInr,
        'otp': otp,
        'status': status,
        'updatedAt': fs.FieldValue.serverTimestamp(),
      };

  factory BmtLoadRecord.fromMap(Map<String, dynamic> m) => BmtLoadRecord(
        id: (m['id'] ?? 'BMT-000').toString(),
        pickup: (m['pickup'] ?? '').toString(),
        drop: (m['drop'] ?? '').toString(),
        stop2: (m['stop2'] ?? '').toString(),
        vehicleType: (m['vehicleType'] ?? '').toString(),
        isHeavy: m['isHeavy'] == true,
        isDirectFleet: m['isDirectFleet'] == true,
        material: (m['material'] ?? '').toString(),
        weightTon: (m['weightTon'] as num?)?.toDouble() ?? 1,
        distanceKm: (m['distanceKm'] as num?)?.toDouble() ?? 50,
        fareInr: (m['fareInr'] as num?)?.toInt() ?? 0,
        commissionInr: (m['commissionInr'] as num?)?.toInt() ?? 0,
        otp: (m['otp'] ?? '0000').toString(),
        status: (m['status'] ?? 'Pending').toString(),
      );
}

class BmtStore extends ChangeNotifier {
  static final BmtStore instance = BmtStore._();
  BmtStore._();

  bool firebaseReady = false;
  fs.FirebaseFirestore? _db;

  String lang = 'hi';
  double commissionPct = 8;
  double baseRatePerKm = 35;

  // Future toggle for Transporter Direct Fleet (0% by default)
  bool directFleetCommissionEnabled = false;
  double directFleetCommissionPct = 0;

  Map<String, String> truckLocks = <String, String>{};

  final List<String> materials36 = const [
    'TMT Sariya',
    'Angles',
    'Channels',
    'Girders / Gater',
    'MS Pipes',
    'Sheets',
    'Cement Bags',
    'Bricks',
    'Sand / Bajri',
    'Stone Grit',
    'Tiles & Marble',
    'Paint',
    'FMCG Boxes',
    'Electronics',
    'Furniture',
    'Appliances',
    'Textiles',
    'Garments',
    'Footwear',
    'Pharma',
    'Agro Grain',
    'Fertilizer',
    'Sugar Bags',
    'Edible Oil',
    'Auto Parts',
    'Tyres',
    'Batteries',
    'Machinery',
    'Hardware',
    'Plumbing',
    'Packaging',
    'Paper Rolls',
    'Plastic Granules',
    'Scrap Metal',
    'Solar Panels',
    'General Cargo',
  ];

  final List<BmtLoadRecord> loads = [
    BmtLoadRecord(
      id: 'BMT-501',
      pickup: 'Neem Ka Thana',
      drop: 'Delhi',
      stop2: 'Behror',
      vehicleType: '17ft Truck',
      isHeavy: true,
      isDirectFleet: false,
      material: 'TMT Sariya',
      weightTon: 12,
      distanceKm: 165,
      fareInr: 10240,
      commissionInr: 819,
      otp: '4829',
      status: 'Pending Bilty Approval',
    ),
  ];

  double get effectiveDirectFleetCommissionPct =>
      directFleetCommissionEnabled ? directFleetCommissionPct : 0.0;

  Future<void> initFirebaseAndSync() async {
    try {
      truckLocks = await BmtLocalStore.loadTruckLocks();
    } catch (_) {
      truckLocks = <String, String>{};
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _db = fs.FirebaseFirestore.instance;
      firebaseReady = true;

      _db!.collection('config').doc('app_rules').snapshots().listen((snap) {
        final data = snap.data();
        if (data == null) return;
        commissionPct =
            (data['commissionPct'] as num?)?.toDouble() ?? commissionPct;
        baseRatePerKm =
            (data['baseRatePerKm'] as num?)?.toDouble() ?? baseRatePerKm;
        directFleetCommissionEnabled =
            data['directFleetCommissionEnabled'] == true;
        directFleetCommissionPct =
            (data['directFleetCommissionPct'] as num?)?.toDouble() ??
                directFleetCommissionPct;
        notifyListeners();
      });

      _db!
          .collection('loads')
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .listen((qs) {
        final items =
            qs.docs.map((d) => BmtLoadRecord.fromMap(d.data())).toList();
        if (items.isNotEmpty) {
          loads
            ..clear()
            ..addAll(items);
          notifyListeners();
        }
      });
    } catch (_) {
      firebaseReady = false;
    }
    notifyListeners();
  }

  int calcFare(double km, double weightTon, {bool isDirectFleet = false}) {
    final base = km * baseRatePerKm + weightTon * 180;
    final ratePct =
        isDirectFleet ? effectiveDirectFleetCommissionPct : commissionPct;
    final comm = base * (ratePct / 100);
    return (base + comm).round();
  }

  Future<bool> lockTruck(String truckNo, String transporterName) async {
    final ok = await BmtLocalStore.lockTruckIfAvailable(
      truckNo: truckNo,
      transporterName: transporterName,
    );
    if (ok) {
      truckLocks = await BmtLocalStore.loadTruckLocks();
      notifyListeners();
    }
    return ok;
  }

  Future<void> addLoad({
    required String pickup,
    required String drop,
    String stop2 = '',
    required String vehicleType,
    required bool isHeavy,
    bool isDirectFleet = false,
    required String material,
    required double weightTon,
    required double distanceKm,
  }) async {
    final id = 'BMT-${600 + DateTime.now().millisecondsSinceEpoch % 9000}';
    final otp = '${1000 + (DateTime.now().millisecondsSinceEpoch % 8999)}';
    final fare = calcFare(distanceKm, weightTon, isDirectFleet: isDirectFleet);
    final ratePct =
        isDirectFleet ? effectiveDirectFleetCommissionPct : commissionPct;
    final comm = (fare * (ratePct / 100)).round();

    final rec = BmtLoadRecord(
      id: id,
      pickup: pickup.trim().isEmpty ? 'Neem Ka Thana' : pickup.trim(),
      drop: drop.trim().isEmpty ? 'Jaipur' : drop.trim(),
      stop2: stop2.trim(),
      vehicleType: vehicleType,
      isHeavy: isHeavy,
      isDirectFleet: isDirectFleet,
      material: material,
      weightTon: weightTon,
      distanceKm: distanceKm,
      fareInr: fare,
      commissionInr: comm,
      otp: otp,
      status: isDirectFleet
          ? (directFleetCommissionEnabled
              ? 'Direct Fleet (${effectiveDirectFleetCommissionPct.toStringAsFixed(1)}% Comm.)'
              : 'Direct Fleet (₹0 Comm.)')
          : (isHeavy ? 'Pending Bilty Approval' : 'Assigned to Driver'),
    );
    loads.insert(0, rec);
    notifyListeners();

    if (_db != null) {
      await _db!
          .collection('loads')
          .doc(id)
          .set(rec.toMap(), fs.SetOptions(merge: true));
    }
  }

  Future<void> setStatus(String id, String status) async {
    for (final l in loads) {
      if (l.id == id) {
        l.status = status;
        break;
      }
    }
    notifyListeners();

    if (_db != null) {
      await _db!.collection('loads').doc(id).set({
        'status': status,
        'updatedAt': fs.FieldValue.serverTimestamp(),
      }, fs.SetOptions(merge: true));
    }
  }

  Future<void> removeLoad(String id) async {
    loads.removeWhere((l) => l.id == id);
    notifyListeners();

    if (_db != null) {
      await _db!.collection('loads').doc(id).delete();
    }
  }

  Future<void> updateRules({
    required double comm,
    required double rate,
    bool? directFleetEnabled,
    double? directFleetPct,
  }) async {
    commissionPct = comm;
    baseRatePerKm = rate;
    if (directFleetEnabled != null) {
      directFleetCommissionEnabled = directFleetEnabled;
    }
    if (directFleetPct != null) {
      directFleetCommissionPct = directFleetPct;
    }
    notifyListeners();

    if (_db != null) {
      await _db!.collection('config').doc('app_rules').set({
        'commissionPct': comm,
        'baseRatePerKm': rate,
        'directFleetCommissionEnabled': directFleetCommissionEnabled,
        'directFleetCommissionPct': directFleetCommissionPct,
        'updatedAt': fs.FieldValue.serverTimestamp(),
      }, fs.SetOptions(merge: true));
    }
  }

  void toggleLang() {
    lang = lang == 'hi' ? 'en' : 'hi';
    notifyListeners();
  }
}

class BmtGlossCard extends StatelessWidget {
  final Widget child;
  const BmtGlossCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFF6FCF8)],
        ),
        border: Border.all(color: const Color(0x1A0F172A)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }
}

class BmtRoleShell extends StatefulWidget {
  final BmtRole role;
  final String title;
  const BmtRoleShell({super.key, required this.role, required this.title});

  @override
  State<BmtRoleShell> createState() => _BmtRoleShellState();
}

class _BmtRoleShellState extends State<BmtRoleShell> {
  final _pickup = TextEditingController(text: 'Neem Ka Thana');
  final _drop = TextEditingController(text: 'Jaipur');
  final _stop2 = TextEditingController();
  final _weight = TextEditingController(text: '12');
  final _km = TextEditingController(text: '120');
  final _comm = TextEditingController(text: '8');
  final _rate = TextEditingController(text: '35');
  final _directPct = TextEditingController(text: '0');

  String _vehicle = '17ft Truck (Heavy)';
  String _material = 'TMT Sariya';
  bool _directFleetMode = false;

  @override
  void initState() {
    super.initState();
    BmtStore.instance.initFirebaseAndSync();
  }

  @override
  void dispose() {
    _pickup.dispose();
    _drop.dispose();
    _stop2.dispose();
    _weight.dispose();
    _km.dispose();
    _comm.dispose();
    _rate.dispose();
    _directPct.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = BmtStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final filtered = switch (widget.role) {
          BmtRole.customer => store.loads,
          BmtRole.transporter => store.loads.where((l) => l.isHeavy).toList(),
          BmtRole.driver => store.loads,
          BmtRole.admin => store.loads,
        };

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                Text(
                  store.firebaseReady ? 'Firestore Live Sync ON' : 'Local Mode',
                  style: TextStyle(
                    fontSize: 11,
                    color: store.firebaseReady
                        ? BmtBrandTheme.greenDark
                        : Colors.grey,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: store.toggleLang,
                child: Text(store.lang == 'hi' ? 'EN' : 'हिंदी'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.role == BmtRole.customer) ...[
                BmtGlossCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        store.lang == 'hi'
                            ? 'नया लोड बुक करें (3W → Heavy)'
                            : 'Book New Load (3W → Heavy)',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _pickup,
                        decoration: const InputDecoration(
                          labelText: 'Pickup',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _drop,
                        decoration: const InputDecoration(
                          labelText: 'Drop',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _stop2,
                        decoration: const InputDecoration(
                          labelText: 'Multi-drop (optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _vehicle,
                        decoration: const InputDecoration(
                          labelText: 'Vehicle',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: '3W Tempo (Light)',
                            child: Text('3W Tempo (Light → Direct Driver)'),
                          ),
                          DropdownMenuItem(
                            value: 'Pickup 8ft (Light)',
                            child: Text('Pickup 8ft (Light → Direct Driver)'),
                          ),
                          DropdownMenuItem(
                            value: '17ft Truck (Heavy)',
                            child: Text('17ft Truck (Heavy → Transporter)'),
                          ),
                          DropdownMenuItem(
                            value: 'Trailer 32ft (Heavy)',
                            child: Text('Trailer 32ft (Heavy → Transporter)'),
                          ),
                        ],
                        onChanged: (v) =>
                            setState(() => _vehicle = v ?? _vehicle),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _material,
                        decoration: const InputDecoration(
                          labelText: 'Material',
                          border: OutlineInputBorder(),
                        ),
                        items: store.materials36
                            .map(
                              (m) => DropdownMenuItem(value: m, child: Text(m)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _material = v ?? _material),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _weight,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Ton',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _km,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'KM',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          store.addLoad(
                            pickup: _pickup.text,
                            drop: _drop.text,
                            stop2: _stop2.text,
                            vehicleType: _vehicle,
                            isHeavy: _vehicle.contains('Heavy'),
                            isDirectFleet: false,
                            material: _material,
                            weightTon: double.tryParse(_weight.text) ?? 1,
                            distanceKm: double.tryParse(_km.text) ?? 50,
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: BmtBrandTheme.green,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('BOOK LOAD'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (widget.role == BmtRole.transporter) ...[
                BmtGlossCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        store.directFleetCommissionEnabled
                            ? 'Transporter Direct Fleet Booking (${store.directFleetCommissionPct.toStringAsFixed(1)}% Comm.)'
                            : 'Transporter Direct Fleet Booking (₹0 Commission)',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _directFleetMode,
                        title: const Text('Phone / Offline Client Load'),
                        onChanged: (v) => setState(() => _directFleetMode = v),
                      ),
                      TextField(
                        controller: _pickup,
                        decoration: const InputDecoration(
                          labelText: 'Pickup',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _drop,
                        decoration: const InputDecoration(
                          labelText: 'Drop',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _weight,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Ton',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _km,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'KM',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: () {
                          store.addLoad(
                            pickup: _pickup.text,
                            drop: _drop.text,
                            vehicleType: '17ft Truck (Heavy)',
                            isHeavy: true,
                            isDirectFleet: _directFleetMode,
                            material: _material,
                            weightTon: double.tryParse(_weight.text) ?? 10,
                            distanceKm: double.tryParse(_km.text) ?? 120,
                          );
                        },
                        child: const Text('CREATE BILTY LOAD'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (widget.role == BmtRole.admin) ...[
                BmtGlossCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Admin Master Control (Commission & Direct Fleet)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _comm,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Comm %',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _rate,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: '₹/KM',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: store.directFleetCommissionEnabled,
                        title: const Text('Enable Direct Fleet Commission'),
                        subtitle: const Text('OFF = 0% (₹0 कमीशन)'),
                        onChanged: (v) => store.updateRules(
                          comm: double.tryParse(_comm.text) ?? store.commissionPct,
                          rate: double.tryParse(_rate.text) ?? store.baseRatePerKm,
                          directFleetEnabled: v,
                          directFleetPct: double.tryParse(_directPct.text) ??
                              store.directFleetCommissionPct,
                        ),
                      ),
                      if (store.directFleetCommissionEnabled) ...[
                        TextField(
                          controller: _directPct,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Direct Fleet Comm % (Future)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      FilledButton(
                        onPressed: () => store.updateRules(
                          comm: double.tryParse(_comm.text) ?? 8,
                          rate: double.tryParse(_rate.text) ?? 35,
                          directFleetEnabled: store.directFleetCommissionEnabled,
                          directFleetPct: double.tryParse(_directPct.text) ?? 0,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: BmtBrandTheme.sky,
                        ),
                        child: const Text('SAVE & SYNC RULES'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              ...filtered.map(
                (l) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: BmtGlossCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${l.id} · ${l.pickup} → ${l.drop}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Chip(label: Text(l.status)),
                          ],
                        ),
                        Text(
                          '${l.vehicleType} · ${l.material} · ${l.weightTon}T · ₹${l.fareInr} · Comm ₹${l.commissionInr} · OTP ${l.otp}',
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (widget.role == BmtRole.transporter)
                              FilledButton(
                                onPressed: () => store.setStatus(
                                  l.id,
                                  'Bilty Approved & Assigned',
                                ),
                                child: const Text('Approve Bilty & Assign'),
                              ),
                            if (widget.role == BmtRole.driver) ...[
                              FilledButton(
                                onPressed: () =>
                                    store.setStatus(l.id, 'In Transit'),
                                child: const Text('Start Trip'),
                              ),
                              OutlinedButton(
                                onPressed: () =>
                                    store.setStatus(l.id, 'Delivered'),
                                child: const Text('Delivered'),
                              ),
                            ],
                            if (widget.role == BmtRole.admin)
                              TextButton(
                                onPressed: () => store.removeLoad(l.id),
                                child: const Text(
                                  'Cancel Load',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
