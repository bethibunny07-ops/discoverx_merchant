import 'package:flutter/material.dart';

class ShopPhotoCaptureScreen extends StatelessWidget {
  final String shopName;
  final double lat;
  final double lng;
  final String address;

  const ShopPhotoCaptureScreen({
    super.key,
    required this.shopName,
    required this.lat,
    required this.lng,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(shopName),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
      ),
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Text(
            "Address: $address \nLat: $lat, Lng: $lng",
            style: const TextStyle(color: Color(0xFF15803D)),
          ),
        ),
      ),
    );
  }
}