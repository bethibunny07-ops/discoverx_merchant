import 'package:flutter/material.dart';

import 'add_products_screen.dart';
import 'package:discoverx_merchant/screens/home_screen.dart';

class RegistrationSummaryScreen extends StatelessWidget {
  final String businessId;
  final String shopName;
  final String category;
  final List<ProductDraft> products;

  const RegistrationSummaryScreen({
    super.key,
    required this.businessId,
    required this.shopName,
    required this.category,
    required this.products,
  });

  // Green and White Theme
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color darkGreen = Color(0xFF15803D);
  static const Color darkerGreen = Color(0xFF166534);
  static const Color lightGreenBg = Color(0xFFF0FDF4);
  static const Color lightGreenCard = Color(0xFFDCFCE7);
  static const Color borderGreen = Color(0xFFBBF7D0);
  static const Color scaffoldWhite = Color(0xFFFFFFFF);
  static const Color textBlack = Color(0xFF111827);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldWhite,

      appBar: AppBar(
        title: const Text(
          'Registration Summary',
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

      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [

                // SHOP DETAILS CARD
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: scaffoldWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: borderGreen,
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryGreen.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: lightGreenBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.storefront_rounded,
                              size: 20,
                              color: darkGreen,
                            ),
                          ),

                          const SizedBox(width: 10),

                          const Text(
                            'Shop Details',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: textBlack,
                            ),
                          ),

                          const Spacer(),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: lightGreenBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: borderGreen,
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 12,
                                  color: primaryGreen,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Verified',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: darkGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Container(
                        height: 1,
                        color: lightGreenBg,
                      ),

                      const SizedBox(height: 14),

                      _buildDetailRow(
                        icon: Icons.store_rounded,
                        label: 'Shop Name',
                        value: shopName,
                      ),

                      const SizedBox(height: 10),

                      _buildDetailRow(
                        icon: Icons.category_rounded,
                        label: 'Category',
                        value: category,
                      ),

                      const SizedBox(height: 10),

                      _buildDetailRow(
                        icon: Icons.inventory_2_rounded,
                        label: 'Products and Services',
                        value: '${products.length} Items',
                        isHighlighted: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Products and Services',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: textBlack,
                  ),
                ),

                const SizedBox(height: 12),

                // PRODUCT AND SERVICE LIST
                ...products.map(
                  (product) {
                    final isService = product.type == 'service';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: scaffoldWhite,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: borderGreen,
                          width: 1.2,
                        ),
                      ),

                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),

                        leading: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: borderGreen,
                              width: 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: Image.file(
                              product.photo,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        title: Text(
                          product.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: textBlack,
                          ),
                        ),

                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: lightGreenBg,
                                  borderRadius: BorderRadius.circular(20),
                                ),

                                child: Text(
                                  '₹ ${product.price.toStringAsFixed(2)} / ${product.unit}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: darkGreen,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                isService
                                    ? 'Service'
                                    : 'Physical Product • Qty: ${product.quantity ?? 0} ${product.unit}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),

                        trailing: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: lightGreenBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: primaryGreen,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // INFORMATION MESSAGE
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: lightGreenBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: borderGreen,
                      width: 1,
                    ),
                  ),

                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: darkGreen,
                      ),

                      SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'Product details have been saved to your shop. Product images are hosted on Cloudinary.',
                          style: TextStyle(
                            color: darkerGreen,
                            fontSize: 11.5,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // BOTTOM BUTTON
          Container(
            decoration: BoxDecoration(
              color: scaffoldWhite,
              border: Border(
                top: BorderSide(
                  color: lightGreenBg,
                  width: 1.5,
                ),
              ),
            ),

            padding: const EdgeInsets.all(18),

            child: SizedBox(
              width: double.infinity,
              height: 56,

              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DiscoverXHomeScreen( businessId: businessId,),
                    ),
                  );
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),

                child: const Text(
                  'CONFIRM SUMMARY',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SHOP DETAIL ROW
  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    bool isHighlighted = false,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isHighlighted ? lightGreenCard : lightGreenBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 14,
            color: darkGreen,
          ),
        ),

        const SizedBox(width: 10),

        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black54,
            fontWeight: FontWeight.w600,
          ),
        ),

        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isHighlighted ? darkGreen : textBlack,
            ),
          ),
        ),
      ],
    );
  }
}