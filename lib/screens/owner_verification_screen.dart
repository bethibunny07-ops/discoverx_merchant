import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'normal_registration_screen.dart';

class OwnerVerificationScreen extends StatefulWidget {
  final String shopName;
  final double lat;
  final double lng;
  final String address;
  final String ownerName;
  final String mobile;
  final String? bannerPath;
  final String category;
  final String? gst;
  final String? description;

  const OwnerVerificationScreen({
    super.key,
    required this.shopName,
    this.lat = 0.0,
    this.lng = 0.0,
    this.address = '',
    required this.ownerName,
    required this.mobile,
    this.bannerPath,
    required this.category,
    this.gst,
    this.description,
  });

  @override
  State<OwnerVerificationScreen> createState() =>
      _OwnerVerificationScreenState();
}

class _OwnerVerificationScreenState
    extends State<OwnerVerificationScreen> {
  File? ownerPhoto;
  bool isChecking = false;

  // =============================================================
  // Discovery - Complete Green & White Theme - Expanded Palette
  // =============================================================
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color darkGreen = Color(0xFF15803D);
  static const Color darkerGreen = Color(0xFF166534);
  static const Color lightGreenBg = Color(0xFFF0FDF4);
  static const Color lightGreenCard = Color(0xFFDCFCE7);
  static const Color borderGreen = Color(0xFFBBF7D0);
  static const Color mintGreen = Color(0xFF22C55E);
  static const Color emeraldGreen = Color(0xFF10B981);
  static const Color scaffoldWhite = Color(0xFFFFFFFF);
  static const Color textBlack = Color(0xFF111827);

  Future<void> pickOwnerPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );

      if (!mounted || picked == null) {
        return;
      }

      setState(() {
        ownerPhoto = File(picked.path);
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: darkGreen,
          content: Text(
            'Unable to capture owner photo: $e',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  Future<void> verifyOwner() async {
    if (ownerPhoto == null || isChecking) {
      return;
    }

    setState(() {
      isChecking = true;
    });

    try {
      // Placeholder delay: actual AI verification is not implemented.
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) {
        return;
      }

      setState(() {
        isChecking = false;
      });

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NormalRegistrationScreen(
            shopName: widget.shopName,
            lat: widget.lat,
            lng: widget.lng,
            address: widget.address,
            ownerName: widget.ownerName,
            mobile: widget.mobile,
            bannerPath: widget.bannerPath,
            category: widget.category,
            ownerPhoto: ownerPhoto!,
            gst: widget.gst,
            description: widget.description,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        isChecking = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: darkGreen,
          content: Text(
            'Could not continue registration: $e',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldWhite,
      appBar: AppBar(
        title: const Text(
          'Owner Verification',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: textBlack,
            fontSize: 17,
          ),
        ),
        backgroundColor: scaffoldWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(
          color: primaryGreen,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: lightGreenBg,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // Shop Info Card - Green & White
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: lightGreenBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderGreen,
                  width: 1.3,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: lightGreenCard,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.store_rounded,
                      size: 20,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${widget.shopName} - ${widget.category}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: textBlack,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: scaffoldWhite,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: borderGreen,
                      ),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: primaryGreen,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Capture Owner Selfie for Verification',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textBlack,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Make sure face is clearly visible',
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 20),

            // Camera Capture Area - Green & White
            GestureDetector(
              onTap: isChecking ? null : pickOwnerPhoto,
              child: Container(
                height: 360,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: ownerPhoto == null
                        ? borderGreen
                        : primaryGreen,
                    width: ownerPhoto == null ? 1.5 : 2.2,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  color: ownerPhoto == null
                      ? lightGreenBg
                      : Colors.white,
                ),
                child: ownerPhoto == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: scaffoldWhite,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: borderGreen,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 42,
                              color: primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'TAP TO CAPTURE OWNER PHOTO',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: darkGreen,
                              fontSize: 13,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Face should be clearly visible',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          ownerPhoto!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
              ),
            ),

            if (ownerPhoto != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TextButton.icon(
                  onPressed: isChecking ? null : pickOwnerPhoto,
                  icon: const Icon(
                    Icons.replay_rounded,
                    color: primaryGreen,
                    size: 18,
                  ),
                  label: const Text(
                    'Retake Photo',
                    style: TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: lightGreenBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

            const Spacer(),

            if (isChecking) ...[
              const CircularProgressIndicator(
                color: primaryGreen,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: lightGreenBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Preparing registration...',
                  style: TextStyle(
                    color: darkGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],

            if (!isChecking)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed:
                      ownerPhoto == null ? null : verifyOwner,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: lightGreenBg,
                    disabledForegroundColor: borderGreen,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'VERIFY OWNER & CONTINUE',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}