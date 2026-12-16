import 'package:flutter/material.dart';

class BmtColors {
  static const Color primaryPlum = Color(0xFF46173E);
  static const Color darkPlum = Color(0xFF2D0D27);
  static const Color softPlum = Color(0xFFFBF5FA);
  static const Color white = Colors.white;
}

ThemeData bmtTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: BmtColors.primaryPlum,
      primary: BmtColors.primaryPlum,
      surface: BmtColors.white,
    ),
    scaffoldBackgroundColor: BmtColors.softPlum,
    appBarTheme: const AppBarTheme(
      backgroundColor: BmtColors.white,
      foregroundColor: BmtColors.primaryPlum,
      elevation: 1,
    ),
  );
}

class BmtBooking {
  final String id;
  final String pickup;
  final List<String> drops;
  final double approxKm;
  final String category;
  final String vehicleName;
  final String bodyType;
  final String material;
  final String weight;
  final String gstNo;
  final String tollRule;
  final int fare;
  final String otp;
  String status;
  String driverName;
  String invoiceNo;
  String transporterName;

  BmtBooking({
    required this.id,
    required this.pickup,
    required this.drops,
    required this.approxKm,
    required this.category,
    required this.vehicleName,
    required this.bodyType,
    required this.material,
    required this.weight,
    required this.gstNo,
    required this.tollRule,
    required this.fare,
    required this.otp,
    this.status = 'Pending',
    this.driverName = '',
    this.invoiceNo = '',
    this.transporterName = '',
  });
}

class BmtStore extends ChangeNotifier {
  static final BmtStore instance = BmtStore._();
  BmtStore._();

  final List<BmtBooking> bookings = [
    BmtBooking(
      id: 'BMT-1042',
      pickup: 'शाहपुरा रोड, नीम का थाना',
      drops: ['विश्वकर्मा इंडस्ट्रियल एरिया, जयपुर'],
      approxKm: 112,
      category: 'Heavy',
      vehicleName: 'Eicher / Canter (19 feet)',
      bodyType: 'Open Body',
      material: 'Iron Sheets or Bars or Scraps',
      weight: '7 Tons',
      gstNo: '08AABCM1234F1Z5',
      tollRule: 'Toll Paid by Driver (Heavy Vehicle)',
      fare: 8400,
      otp: '4829',
    ),
  ];

  void addBooking(BmtBooking b) {
    bookings.insert(0, b);
    notifyListeners();
  }

  void updateBooking(String id, {String? status, String? driverName, String? invoiceNo, String? transporterName, int? fare}) {
    final idx = bookings.indexWhere((e) => e.id == id);
    if (idx != -1) {
      final old = bookings[idx];
      bookings[idx] = BmtBooking(
        id: old.id,
        pickup: old.pickup,
        drops: old.drops,
        approxKm: old.approxKm,
        category: old.category,
        vehicleName: old.vehicleName,
        bodyType: old.bodyType,
        material: old.material,
        weight: old.weight,
        gstNo: old.gstNo,
        tollRule: old.tollRule,
        fare: fare ?? old.fare,
        otp: old.otp,
        status: status ?? old.status,
        driverName: driverName ?? old.driverName,
        invoiceNo: invoiceNo ?? old.invoiceNo,
        transporterName: transporterName ?? old.transporterName,
      );
      notifyListeners();
    }
  }
}
