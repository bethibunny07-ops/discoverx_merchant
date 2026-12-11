import 'package:flutter/material.dart';

import '../services/location_service.dart';
import '../services/address_ai_service.dart';
import 'basic_details.dart';

class ShopIdentityScreen extends StatefulWidget {
  final String selectedCategory;

  const ShopIdentityScreen({
    super.key,
    required this.selectedCategory,
  });

  @override
  State<ShopIdentityScreen> createState() => _ShopIdentityScreenState();
}

class _ShopIdentityScreenState extends State<ShopIdentityScreen> {
  final TextEditingController shopNameController =
      TextEditingController();

  double? liveLat;
  double? liveLng;

  String aiAddress = '';

  bool isLocationLoading = false;
  bool isAddressLoading = false;

  bool get hasValidCoordinates {
    if (liveLat == null || liveLng == null) return false;

    final lat = liveLat!;
    final lng = liveLng!;

    return lat.isFinite &&
        lng.isFinite &&
        lat >= -90 &&
        lat <= 90 &&
        lng >= -180 &&
        lng <= 180 &&
        !(lat == 0 && lng == 0);
  }

  bool get hasValidAddress {
    final address = aiAddress.trim().toLowerCase();

    return address.isNotEmpty &&
        !address.contains('address fetch failed') &&
        !address.contains('failed to fetch') &&
        !address.contains('unable to fetch');
  }

  bool get isReady {
    return shopNameController.text.trim().isNotEmpty &&
        hasValidCoordinates &&
        hasValidAddress &&
        !isLocationLoading &&
        !isAddressLoading;
  }

  @override
  void dispose() {
    shopNameController.dispose();
    super.dispose();
  }

  Future<void> getShopLocation() async {
    if (isLocationLoading || isAddressLoading) return;

    setState(() {
      isLocationLoading = true;
      liveLat = null;
      liveLng = null;
      aiAddress = '';
    });

    try {
      final position = await LocationService.getLiveLocation();

      if (!mounted) return;

      LocationService.validateCoordinates(
        position.latitude,
        position.longitude,
      );

      if (position.latitude == 0 && position.longitude == 0) {
        throw Exception(
          'GPS returned 0,0. Please retry from your actual shop location.',
        );
      }

      setState(() {
        liveLat = position.latitude;
        liveLng = position.longitude;
        isLocationLoading = false;
      });

      await fetchAIAddress();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLocationLoading = false;
        liveLat = null;
        liveLng = null;
        aiAddress = '';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF15803D),
          content: Text('Could not capture shop location: $e'),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> fetchAIAddress() async {
    if (!hasValidCoordinates) return;

    setState(() {
      isAddressLoading = true;
      aiAddress = '';
    });

    try {
      final result = await AddressAIService.getAIAddress(
        liveLat!,
        liveLng!,
      );

      final address =
          result['fullAddress']?.toString().trim() ?? '';

      if (address.isEmpty ||
          address.toLowerCase().contains('address fetch failed') ||
          address.toLowerCase().contains('failed to fetch') ||
          address.toLowerCase().contains('unable to fetch')) {
        throw Exception(
          'No valid address was returned. Please retry.',
        );
      }

      if (!mounted) return;

      setState(() {
        aiAddress = address;
        isAddressLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        aiAddress = '';
        isAddressLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF15803D),
          content: Text(
            'Address detection failed. Please retry. $e',
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Identity'),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: shopNameController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Shop Name *',
                hintText: 'Ex: Krishna Stores',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF16A34A), width: 1.5)),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed:
                    isLocationLoading || isAddressLoading
                        ? null
                        : getShopLocation,
                icon: Icon(
                  hasValidCoordinates
                      ? Icons.check_circle
                      : Icons.my_location,
                  color: Colors.white,
                ),
                label: Text(
                  hasValidCoordinates
                      ? 'LOCATION CAPTURED'
                      : 'GET LIVE LOCATION',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: hasValidCoordinates
                      ? const Color(0xFF16A34A)
                      : const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            if (isLocationLoading)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: Color(0xFF16A34A)),
                    SizedBox(height: 8),
                    Text('Capturing live GPS location...'),
                  ],
                ),
              ),
            if (hasValidCoordinates) ...[
              const SizedBox(height: 12),
              Text(
                'Lat: $liveLat, Lng: $liveLng',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFBBF7D0),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.home,
                      color: Color(0xFF16A34A),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: isAddressLoading
                          ? const Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF16A34A),
                                  ),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Fetching address...',
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              hasValidAddress
                                  ? aiAddress
                                  : 'Address unavailable. Please retry GPS capture.',
                              style: const TextStyle(fontSize: 13),
                            ),
                    ),
                  ],
                ),
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isReady
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BasicDetailsScreen(
                              shopName:
                                  shopNameController.text.trim(),
                              lat: liveLat!,
                              lng: liveLng!,
                              address: aiAddress.trim(),
                              selectedCategory:
                                  widget.selectedCategory,
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFF0FDF4),
                ),
                child: const Text('NEXT -> BASIC DETAILS'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}