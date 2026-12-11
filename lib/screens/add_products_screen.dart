import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/cloudflare_ai_service.dart';
import 'registration_summary_screen.dart';

class AddProductsScreen extends StatefulWidget {
  final String businessId;
  final String shopName;
  final String category;

  const AddProductsScreen({
    super.key,
    required this.businessId,
    required this.shopName,
    required this.category,
  });

  @override
  State<AddProductsScreen> createState() => _AddProductsScreenState();
}

class _AddProductsScreenState extends State<AddProductsScreen> {
  final ImagePicker _picker = ImagePicker();
  final CloudflareAIService _aiService = CloudflareAIService();

  final List<File> productPhotos = [];
  final List<TextEditingController> nameControllers = [];
  final List<TextEditingController> priceControllers = [];
  final List<TextEditingController> quantityControllers = [];

  final List<String> productTypes = [];
  final List<String> productUnits = [];

  final Set<String> _analyzingPaths = {};
  bool isSaving = false;

  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color darkGreen = Color(0xFF15803D);
  static const Color lightGreenBg = Color(0xFFF0FDF4);
  static const Color borderGreen = Color(0xFFBBF7D0);

  static const List<String> supportedUnits = [
    'piece',
    'kg',
    'gram',
    'litre',
    'ml',
    'packet',
    'plate',
    'serving',
    'service',
    'session',
    'hour',
    'month',
    'set',
    'pair',
  ];

  void _addProductControllers(File photo) {
    productPhotos.add(photo);
    nameControllers.add(TextEditingController());
    priceControllers.add(TextEditingController());
    quantityControllers.add(TextEditingController(text: '1'));

    productTypes.add('product');
    productUnits.add('piece');
  }

  Future<void> pickOne() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,
      );

      if (!mounted || picked == null) return;

      setState(() {
        _addProductControllers(File(picked.path));
      });
    } catch (e) {
      _showMessage('Could not select image: $e');
    }
  }

  Future<void> pickMultiple() async {
    try {
      final pickedList = await _picker.pickMultiImage(
        imageQuality: 60,
      );

      if (!mounted || pickedList.isEmpty) return;

      setState(() {
        for (final image in pickedList) {
          _addProductControllers(File(image.path));
        }
      });
    } catch (e) {
      _showMessage('Could not select images: $e');
    }
  }

  Future<void> analyzeProduct(int index) async {
    if (index < 0 || index >= productPhotos.length) return;

    final photo = productPhotos[index];
    final path = photo.path;

    if (_analyzingPaths.contains(path)) return;

    setState(() => _analyzingPaths.add(path));

    try {
      final aiProduct = await _aiService.analyzeProductImage(photo);

      if (!mounted) return;

      final currentIndex = productPhotos.indexWhere(
        (file) => file.path == path,
      );

      if (currentIndex == -1) return;

      setState(() {
        if (nameControllers[currentIndex].text.trim().isEmpty &&
            aiProduct.productName != null) {
          nameControllers[currentIndex].text =
              aiProduct.productName!;
        }

        if (priceControllers[currentIndex].text.trim().isEmpty &&
            aiProduct.mrp != null) {
          priceControllers[currentIndex].text =
              aiProduct.mrp!.toStringAsFixed(
            aiProduct.mrp! % 1 == 0 ? 0 : 2,
          );
        }
      });

      _showMessage(
        'AI analysis completed. Please review the details.',
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'AI analysis failed: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    } finally {
      if (mounted) {
        setState(() => _analyzingPaths.remove(path));
      }
    }
  }

  void removePhoto(int index) {
    if (index < 0 || index >= productPhotos.length) return;

    setState(() {
      productPhotos.removeAt(index);

      nameControllers[index].dispose();
      priceControllers[index].dispose();
      quantityControllers[index].dispose();

      nameControllers.removeAt(index);
      priceControllers.removeAt(index);
      quantityControllers.removeAt(index);

      productTypes.removeAt(index);
      productUnits.removeAt(index);
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: darkGreen,
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
  }

  // Upload product images to Cloudinary.
  Future<List<ProductDraft>> _uploadProductPhotos() async {
    final uploadedProducts = <ProductDraft>[];

    for (int i = 0; i < productPhotos.length; i++) {
      final photo = productPhotos[i];

      final productRef = FirebaseFirestore.instance
          .collection('businesses')
          .doc(widget.businessId)
          .collection('products')
          .doc();

      final fileName =
          photo.path.split(Platform.pathSeparator).last;

      final dotIndex = fileName.lastIndexOf('.');
      final extension = dotIndex >= 0
          ? fileName.substring(dotIndex + 1).toLowerCase()
          : 'jpg';

      final mimeType = switch (extension) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        'gif' => 'image/gif',
        _ => 'image/jpeg',
      };

      final uploadUri = Uri.https(
        'api.cloudinary.com',
        '/v1_1/bffiqbgn/image/upload',
      );

      final boundary =
          'DiscoverXBoundary${DateTime.now().microsecondsSinceEpoch}_$i';

      final httpClient = HttpClient();

      try {
        final request = await httpClient.postUrl(uploadUri);

        request.headers.set(
          HttpHeaders.contentTypeHeader,
          'multipart/form-data; boundary=$boundary',
        );

        final body = BytesBuilder();

        void addField(String name, String value) {
          body.add(utf8.encode('--$boundary\r\n'));
          body.add(utf8.encode(
            'Content-Disposition: form-data; name="$name"\r\n\r\n',
          ));
          body.add(utf8.encode('$value\r\n'));
        }

        addField('upload_preset', 'discoverx_upload');

        final imageBytes = await photo.readAsBytes();

        body.add(utf8.encode('--$boundary\r\n'));
        body.add(utf8.encode(
          'Content-Disposition: form-data; name="file"; '
          'filename="$fileName"\r\n',
        ));
        body.add(utf8.encode(
          'Content-Type: $mimeType\r\n\r\n',
        ));
        body.add(imageBytes);
        body.add(utf8.encode('\r\n--$boundary--\r\n'));

        request.add(body.takeBytes());

        final response = await request.close();

        final responseText =
            await response.transform(utf8.decoder).join();

        if (response.statusCode < 200 ||
            response.statusCode >= 300) {
          throw Exception(
            'Cloudinary upload failed for product ${i + 1}: '
            '$responseText',
          );
        }

        final responseData =
            jsonDecode(responseText) as Map<String, dynamic>;

        final secureUrl = responseData['secure_url'] as String?;

        if (secureUrl == null || secureUrl.isEmpty) {
          throw Exception(
            'Cloudinary did not return an image URL.',
          );
        }

        final type = productTypes[i];

        final quantity = type == 'service'
            ? null
            : double.parse(quantityControllers[i].text.trim());

        uploadedProducts.add(
          ProductDraft(
            productId: productRef.id,
            photo: photo,
            name: nameControllers[i].text.trim(),
            price: double.parse(
              priceControllers[i].text.trim(),
            ),
            type: type,
            unit: productUnits[i],
            quantity: quantity,
            imageStoragePaths: [secureUrl],
          ),
        );
      } finally {
        httpClient.close();
      }
    }

    return uploadedProducts;
  }

  // Save product and service details to the existing stock array.
  Future<void> _saveProductsToFirestore(
    List<ProductDraft> products,
  ) async {
    final productMaps = products.map((product) {
      return {
        'productId': product.productId,
        'name': product.name,
        'category': widget.category,
        'type': product.type,
        'price': product.price,
        'unit': product.unit,
        'qty': product.quantity,
        'imageUrl': product.imageStoragePaths.first,
      };
    }).toList();

    await FirebaseFirestore.instance
        .collection('businesses')
        .doc(widget.businessId)
        .update({
      'stock': FieldValue.arrayUnion(productMaps),
    });
  }

  Future<void> saveAllProducts() async {
    if (productPhotos.isEmpty) {
      _showMessage('Add at least 1 product photo.');
      return;
    }

    if (_analyzingPaths.isNotEmpty) {
      _showMessage('Please wait for AI analysis to finish.');
      return;
    }

    // Validate every product or service.
    for (int i = 0; i < productPhotos.length; i++) {
      if (nameControllers[i].text.trim().isEmpty ||
          priceControllers[i].text.trim().isEmpty) {
        _showMessage(
          'Enter the name and price for item ${i + 1}.',
        );
        return;
      }

      final price = double.tryParse(
        priceControllers[i].text.trim(),
      );

      if (price == null || price < 0) {
        _showMessage(
          'Enter a valid price for item ${i + 1}.',
        );
        return;
      }

      if (productTypes[i] == 'product') {
        final quantity = double.tryParse(
          quantityControllers[i].text.trim(),
        );

        if (quantity == null || quantity < 0) {
          _showMessage(
            'Enter a valid quantity for item ${i + 1}.',
          );
          return;
        }
      }
    }

    setState(() => isSaving = true);

    try {
      // First upload images to Cloudinary.
      final products = await _uploadProductPhotos();

      // Then save product details to Firestore.
      await _saveProductsToFirestore(products);

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RegistrationSummaryScreen(
            businessId: widget.businessId,
            shopName: widget.shopName,
            category: widget.category,
            products: products,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        _showMessage('Could not save products: $e');
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    for (final controller in nameControllers) {
      controller.dispose();
    }

    for (final controller in priceControllers) {
      controller.dispose();
    }

    for (final controller in quantityControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  InputDecoration _inputDeco(String hint) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: Colors.black38,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 10,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: borderGreen,
          width: 1.2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: primaryGreen,
          width: 1.6,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: _inputDeco('Select'),
      style: const TextStyle(
        fontSize: 12,
        color: Colors.black87,
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: isSaving ? null : onChanged,
    );
  }

  Widget _buildProductCard(int index) {
    final photo = productPhotos[index];
    final isAnalyzing = _analyzingPaths.contains(photo.path);
    final isService = productTypes[index] == 'service';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderGreen,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Image.file(
                  photo,
                  height: 100,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: GestureDetector(
                  onTap: isSaving ? null : () => removePhoto(index),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: Colors.red,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 32,
                    child: OutlinedButton.icon(
                      onPressed: isAnalyzing || isSaving
                          ? null
                          : () => analyzeProduct(index),
                      icon: isAnalyzing
                          ? const SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: primaryGreen,
                              ),
                            )
                          : const Icon(
                              Icons.auto_awesome,
                              size: 14,
                              color: primaryGreen,
                            ),
                      label: Text(
                        isAnalyzing ? 'Analyzing...' : 'Analyze with AI',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: darkGreen,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: borderGreen,
                        ),
                        backgroundColor: lightGreenBg,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),

                  const SizedBox(height: 7),

                  TextField(
                    controller: nameControllers[index],
                    decoration: _inputDeco('Product / Service Name'),
                    style: const TextStyle(fontSize: 12),
                    cursorColor: primaryGreen,
                  ),

                  const SizedBox(height: 7),

                  TextField(
                    controller: priceControllers[index],
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: _inputDeco('Selling Price (₹)'),
                    style: const TextStyle(fontSize: 12),
                    cursorColor: primaryGreen,
                  ),

                  const SizedBox(height: 7),

                  _buildDropdown(
                    value: productTypes[index],
                    items: const ['product', 'service'],
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        productTypes[index] = value;

                        if (value == 'service') {
                          productUnits[index] = 'service';
                        } else if (productUnits[index] == 'service') {
                          productUnits[index] = 'piece';
                        }
                      });
                    },
                  ),

                  const SizedBox(height: 7),

                  _buildDropdown(
                    value: productUnits[index],
                    items: supportedUnits,
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        productUnits[index] = value;
                      });
                    },
                  ),

                  if (!isService) ...[
                    const SizedBox(height: 7),
                    TextField(
                      controller: quantityControllers[index],
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _inputDeco('Available Quantity'),
                      style: const TextStyle(fontSize: 12),
                      cursorColor: primaryGreen,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(
          color: primaryGreen,
        ),
        title: Text(
          '${widget.category} • ${widget.shopName} • ${productPhotos.length}',
          style: const TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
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
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: lightGreenBg,
              border: Border(
                bottom: BorderSide(
                  color: borderGreen.withOpacity(0.6),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isSaving ? null : pickOne,
                    icon: const Icon(
                      Icons.add_a_photo_rounded,
                      size: 18,
                    ),
                    label: const Text(
                      'ADD 1',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: darkGreen,
                      elevation: 0,
                      side: const BorderSide(
                        color: borderGreen,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isSaving ? null : pickMultiple,
                    icon: const Icon(
                      Icons.photo_library_rounded,
                      size: 18,
                    ),
                    label: const Text(
                      'ADD 100+',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: productPhotos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: lightGreenBg,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: borderGreen,
                            ),
                          ),
                          child: const Icon(
                            Icons.add_photo_alternate_rounded,
                            size: 44,
                            color: primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No products yet',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap ADD 1 or ADD 100+ to add products',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 390,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: productPhotos.length,
                    itemBuilder: (context, index) {
                      return _buildProductCard(index);
                    },
                  ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(
                  color: lightGreenBg,
                  width: 1.5,
                ),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: isSaving
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: primaryGreen,
                      ),
                    )
                  : ElevatedButton(
                      onPressed: saveAllProducts,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'SAVE ALL ${productPhotos.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProductDraft {
  final String productId;
  final File photo;
  final String name;
  final double price;

  final String type;
  final String unit;
  final double? quantity;

  final List<String> imageStoragePaths;

  const ProductDraft({
    required this.productId,
    required this.photo,
    required this.name,
    required this.price,
    required this.type,
    required this.unit,
    required this.quantity,
    required this.imageStoragePaths,
  });
}