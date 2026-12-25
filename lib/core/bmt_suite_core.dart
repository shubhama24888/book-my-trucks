import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum BmtRole { customer, driver, transporter, admin }

class BmtBrandTheme {
  static const Color green = Color(0xFF16A34A);
  static const Color greenDark = Color(0xFF15803D);
  static const Color sky = Color(0xFF0EA5E9);
  static const Color bg = Color(0xFFF3F9F6);
  static const Color ink = Color(0xFF0F172A);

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
  final String material;
  final double weightTon;
  final double distanceKm;
  final int fareInr;
  final String otp;
  String status;

  BmtLoadRecord({
    required this.id,
    required this.pickup,
    required this.drop,
    this.stop2 = '',
    required this.vehicleType,
    required this.isHeavy,
    required this.material,
    required this.weightTon,
    required this.distanceKm,
    required this.fareInr,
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
        'material': material,
        'weightTon': weightTon,
        'distanceKm': distanceKm,
        'fareInr': fareInr,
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
        material: (m['material'] ?? '').toString(),
        weightTon: (m['weightTon'] as num?)?.toDouble() ?? 1,
        distanceKm: (m['distanceKm'] as num?)?.toDouble() ?? 50,
        fareInr: (m['fareInr'] as num?)?.toInt() ?? 0,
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
  double gstPct = 18;
  double baseRatePerKm = 35;

  final List<String> materials36 = const [
    'TMT Sariya', 'Angles', 'Channels', 'Girders / Gater', 'MS Pipes', 'Sheets',
    'Cement Bags', 'Bricks', 'Sand / Bajri', 'Stone Grit', 'Tiles & Marble', 'Paint',
    'FMCG Boxes', 'Electronics', 'Furniture', 'Appliances', 'Textiles', 'Garments',
    'Footwear', 'Pharma', 'Agro Grain', 'Fertilizer', 'Sugar Bags', 'Edible Oil',
    'Auto Parts', 'Tyres', 'Batteries', 'Machinery', 'Hardware', 'Plumbing',
    'Packaging', 'Paper Rolls', 'Plastic Granules', 'Scrap Metal', 'Solar Panels', 'General Cargo',
  ];

  final List<BmtLoadRecord> loads = [
    BmtLoadRecord(
      id: 'BMT-501',
      pickup: 'Neem Ka Thana',
      drop: 'Delhi',
      stop2: 'Behror',
      vehicleType: '17ft Truck',
      isHeavy: true,
      material: 'TMT Sariya',
      weightTon: 12,
      distanceKm: 165,
      fareInr: 10240,
      otp: '4829',
      status: 'Pending Transporter',
    ),
  ];

  Future<void> initFirebaseAndSync() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _db = fs.FirebaseFirestore.instance;
      firebaseReady = true;

      _db!.collection('config').doc('app_rules').snapshots().listen((snap) {
        final data = snap.data();
        if (data == null) return;
        commissionPct = (data['commissionPct'] as num?)?.toDouble() ?? commissionPct;
        gstPct = (data['gstPct'] as num?)?.toDouble() ?? gstPct;
        baseRatePerKm = (data['baseRatePerKm'] as num?)?.toDouble() ?? baseRatePerKm;
        notifyListeners();
      });

      _db!.collection('loads').orderBy('updatedAt', descending: true).snapshots().listen((qs) {
        final items = qs.docs.map((d) => BmtLoadRecord.fromMap(d.data())).toList();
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

  int calcFare(double km, double weightTon) {
    final base = km * baseRatePerKm + weightTon * 180;
    final comm = base * (commissionPct / 100);
    final gst = (base + comm) * (gstPct / 100);
    return (base + comm + gst).round();
  }

  Future<void> addLoad({
    required String pickup,
    required String drop,
    String stop2 = '',
    required String vehicleType,
    required bool isHeavy,
    required String material,
    required double weightTon,
    required double distanceKm,
  }) async {
    final id = 'BMT-${600 + DateTime.now().millisecondsSinceEpoch % 9000}';
    final otp = '${1000 + (DateTime.now().millisecondsSinceEpoch % 8999)}';

    
