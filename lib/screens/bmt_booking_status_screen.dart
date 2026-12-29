import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/bmt_local_store.dart';

class BmtBookingStatusScreen extends StatefulWidget {
  static const Color _plum = Color(0xFF4A154B);
  static const Color _softPlum = Color(0xFFF5EEF6);

  final bool isHindi;
  final String bookingId;
  final String otpCode;
  final String pickup;
  final String drop;
  final String multiDrop;
  final String vehicleName;
  final bool isHeavy;
  final bool isPreBook;
  final String routeLabel;
  final String material;
  final String tons;
  final String km;
  final int fare;

  const BmtBookingStatusScreen({
    super.key,
    required this.isHindi,
    required this.bookingId,
    required this.otpCode,
    required this.pickup,
    required this.drop,
    this.multiDrop = '',
    required this.vehicleName,
    this.isHeavy = true,
    this.isPreBook = false,
    required this.routeLabel,
    required this.material,
    required this.tons,
    required this.km,
    required this.fare,
  });

  @override
  State<BmtBookingStatusScreen> createState() => _BmtBookingStatusScreenState();
}

class _BmtBookingStatusScreenState extends State<BmtBookingStatusScreen> {
  @override
  void initState() {
    super.initState();
    BmtLocalStore.saveBooking(
      BmtSharedBooking(
        bookingId: widget.bookingId,
        otpCode: widget.otpCode,
        pickup: widget.pickup,
        drop: widget.drop,
        multiDrop: widget.multiDrop,
        vehicleName: widget.vehicleName,
        isHeavy: widget.isHeavy,
        material: widget.material,
        weightLabel: widget.tons,
        km: widget.km,
        fare: widget.fare,
        status: widget.isPreBook ? 'Scheduled' : 'New Request',
        isPreBook: widget.isPreBook,
      ),
    );
  }

  String _shareSummary() {
    final route = widget.multiDrop.trim().isEmpty
        ? '${widget.pickup} -> ${widget.drop}'
        : '${widget.pickup} -> ${widget.drop} (Via: ${widget.multiDrop.trim()})';
    return 'BookMyTrucks Booking ${widget.bookingId}\n'
        'Route: $route (${widget.km} KM)\n'
        'Vehicle: ${widget.vehicleName} (${widget.routeLabel})\n'
        'Material: ${widget.material} · ${widget.tons}\n'
        'Fare: Rs.${widget.fare}\n'
        'OTP: ${widget.otpCode}';
  }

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
        foregroundColor: BmtBookingStatusScreen._plum,
        elevation: 0.5,
        title: Text(
          widget.isHindi ? 'बुकिंग कन्फ़र्मेशन' : 'Booking Confirmation',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: BmtBookingStatusScreen._softPlum,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD5BED8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: BmtBookingStatusScreen._plum,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.isHindi
                              ? 'लोड बुकिंग कन्फ़र्म हो गई है'
                              : 'Your Load Booking is Confirmed',
                          style: const TextStyle(
                            color: BmtBookingStatusScreen._plum,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.isHindi
                        ? 'रिक्वेस्ट सेव हो गई है। अनलोडिंग के समय OTP साझा करें।'
                        : 'Booking saved. Share OTP at unloading.',
                    style: const TextStyle(
                      color: Color(0xFF374151),
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ID: ${widget.bookingId}',
                              style: const TextStyle(
                                color: Color(0xFF6B7280),
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.isHindi ? 'डिलीवरी OTP' : 'Delivery OTP',
                              style: const TextStyle(
                                color: BmtBookingStatusScreen._plum,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          widget.otpCode,
                          style: const TextStyle(
                            color: BmtBookingStatusScreen._plum,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatusDetailRow(
                    label: widget.isHindi ? 'रूट' : 'Route',
                    value: widget.multiDrop.trim().isEmpty
                        ? '${widget.pickup} → ${widget.drop}'
                        : '${widget.pickup} → ${widget.drop} (${widget.multiDrop.trim()})',
                  ),
                  _StatusDetailRow(
                    label: widget.isHindi ? 'वाहन' : 'Vehicle',
                    value: '${widget.vehicleName} · ${widget.routeLabel}',
                  ),
                  _StatusDetailRow(
                    label: widget.isHindi ? 'मटेरियल' : 'Material',
                    value: '${widget.material} · ${widget.tons} · ${widget.km} KM',
                  ),
                  _StatusDetailRow(
                    label: widget.isHindi ? 'अनुमानित भाड़ा' : 'Estimated Fare',
                    value: '₹${widget.fare}',
                    highlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _shareSummary()));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      widget.isHindi
                          ? 'बुकिंग डिटेल और OTP कॉपी हो गए।'
                          : 'Booking details and OTP copied.',
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons.copy_rounded,
                color: BmtBookingStatusScreen._plum,
              ),
              label: Text(
                widget.isHindi
                    ? 'डिटेल कॉपी करें (WhatsApp के लिए)'
                    : 'Copy Details (for WhatsApp)',
                style: const TextStyle(
                  color: BmtBookingStatusScreen._plum,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BmtBookingStatusScreen._plum),
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: BmtBookingStatusScreen._plum,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                widget.isHindi
                    ? 'मैप डैशबोर्ड पर वापस जाएँ'
                    : 'Back to Map Dashboard',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StatusDetailRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13.5),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: highlight
                    ? const Color(0xFF4A154B)
                    : const Color(0xFF111827),
                fontWeight: highlight ? FontWeight.w900 : FontWeight.w700,
                fontSize: highlight ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
