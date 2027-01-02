import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

typedef BmtStringMap = Map<String, String>;

class BmtSharedBooking {
  final String bookingId;
  final String otpCode;
  final String pickup;
  final String drop;
  final String multiDrop;
  final String vehicleName;
  final bool isHeavy;
  final String material;
  final String weightLabel;
  final String km;
  final int fare;
  final String status;
  final bool isPreBook;

  const BmtSharedBooking({
    required this.bookingId,
    required this.otpCode,
    required this.pickup,
    required this.drop,
    required this.multiDrop,
    required this.vehicleName,
    required this.isHeavy,
    required this.material,
    required this.weightLabel,
    required this.km,
    required this.fare,
    required this.status,
    required this.isPreBook,
  });

  Map<String, dynamic> toJson() => {
        'bookingId': bookingId,
        'otpCode': otpCode,
        'pickup': pickup,
        'drop': drop,
        'multiDrop': multiDrop,
        'vehicleName': vehicleName,
        'isHeavy': isHeavy,
        'material': material,
        'weightLabel': weightLabel,
        'km': km,
        'fare': fare,
        'status': status,
        'isPreBook': isPreBook,
      };

  factory BmtSharedBooking.fromJson(Map<String, dynamic> json) {
    return BmtSharedBooking(
      bookingId: (json['bookingId'] ?? 'BMT-501').toString(),
      otpCode: (json['otpCode'] ?? '4829').toString(),
      pickup: (json['pickup'] ?? 'Neem Ka Thana').toString(),
      drop: (json['drop'] ?? 'Jaipur').toString(),
      multiDrop: (json['multiDrop'] ?? '').toString(),
      vehicleName: (json['vehicleName'] ?? 'Eicher 17ft').toString(),
      isHeavy: json['isHeavy'] == true,
      material: (json['material'] ?? 'TMT Sariya').toString(),
      weightLabel: (json['weightLabel'] ?? '10 Ton').toString(),
      km: (json['km'] ?? '120').toString(),
      fare: (json['fare'] as num?)?.toInt() ?? 10480,
      status: (json['status'] ?? 'New Request').toString(),
      isPreBook: json['isPreBook'] == true,
    );
  }
}

class BmtLocalStore {
  BmtLocalStore._();

  static const String _bookingsKey = 'bmt_shared_bookings_v1';
  static const String _truckLocksKey = 'bmt_truck_locks_v1';
  static const String _driverProfileKey = 'bmt_driver_profile_v1';

  static Future<List<BmtSharedBooking>> loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bookingsKey);
    if (raw == null || raw.isEmpty) {
      return const [
        BmtSharedBooking(
          bookingId: 'BMT-501',
          otpCode: '4829',
          pickup: 'Neem Ka Thana',
          drop: 'Jaipur',
          multiDrop: '',
          vehicleName: 'Eicher 17ft',
          isHeavy: true,
          material: 'Iron Sheets or Bars or Scrap (TMT Sariya)',
          weightLabel: '10 Ton',
          km: '120',
          fare: 10480,
          status: 'Assigned',
          isPreBook: false,
        ),
      ];
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => BmtSharedBooking.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveBooking(BmtSharedBooking booking) async {
    final prefs = await SharedPreferences.getInstance();
    final current = List<BmtSharedBooking>.from(await loadBookings());
    current.removeWhere((b) => b.bookingId == booking.bookingId);
    current.insert(0, booking);
    await prefs.setString(
      _bookingsKey,
      jsonEncode(current.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> updateBookingStatus(
    String bookingId,
    String newStatus,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final current = List<BmtSharedBooking>.from(await loadBookings());
    final updated = current.map((b) {
      if (b.bookingId != bookingId) return b;
      return BmtSharedBooking(
        bookingId: b.bookingId,
        otpCode: b.otpCode,
        pickup: b.pickup,
        drop: b.drop,
        multiDrop: b.multiDrop,
        vehicleName: b.vehicleName,
        isHeavy: b.isHeavy,
        material: b.material,
        weightLabel: b.weightLabel,
        km: b.km,
        fare: b.fare,
        status: newStatus,
        isPreBook: b.isPreBook,
      );
    }).toList();
    await prefs.setString(
      _bookingsKey,
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
  }

  static Future<BmtStringMap> loadTruckLocks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_truckLocksKey);
    if (raw == null || raw.isEmpty) {
      return <String, String>{'RJ14GC8891': 'Other Transporter'};
    }
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k.toUpperCase(), v.toString()));
  }

  static Future<void> saveTruckLocks(BmtStringMap locks) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = locks.map(
      (k, v) => MapEntry(k.trim().toUpperCase(), v.trim()),
    );
    await prefs.setString(_truckLocksKey, jsonEncode(normalized));
  }

  static Future<bool> lockTruckOnce(
    String truckNumber,
    String transporterFirm,
  ) async {
    final key = truckNumber.trim().toUpperCase();
    final firm = transporterFirm.trim();
    if (key.isEmpty || firm.isEmpty) return false;
    final locks = await loadTruckLocks();
    final existing = locks[key];
    if (existing != null && existing != firm) {
      return false;
    }
    locks[key] = firm;
    await saveTruckLocks(locks);
    return true;
  }

  static Future<bool> lockTruckIfAvailable({
    required String truckNo,
    required String transporterName,
  }) {
    return lockTruckOnce(truckNo, transporterName);
  }

  static Future<void> releaseTruckLock(String truckNo) async {
    final key = truckNo.trim().toUpperCase();
    final locks = await loadTruckLocks();
    locks.remove(key);
    await saveTruckLocks(locks);
  }

  static Future<BmtStringMap> loadDriverProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_driverProfileKey);
    if (raw == null || raw.isEmpty) return <String, String>{};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, v.toString()));
  }

  static Future<void> saveDriverProfile({
    required String name,
    required String address,
    required String vehicleNumber,
    required String vehicleName,
    required String capacityTons,
    required String aadhaarNo,
    required String dlNumber,
    required List<String> corridors,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'name': name,
      'address': address,
      'vehicleNumber': vehicleNumber.toUpperCase(),
      'vehicleName': vehicleName,
      'capacityTons': capacityTons,
      'aadhaarNo': aadhaarNo,
      'dlNumber': dlNumber.toUpperCase(),
      'corridors': corridors.join('|'),
    };
    await prefs.setString(_driverProfileKey, jsonEncode(payload));
  }
}
