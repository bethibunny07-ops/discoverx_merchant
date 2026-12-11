
class AIProductData {
  final String? productName;
  final String? brandName;
  final String? manufacturer;
  final String? category;
  final double? netQuantity;
  final String? quantityUnit;
  final double? mrp;
  final double? sellingPrice;
  final double? pricePerUnit;
  final String? ingredients;
  final String? expiryDate;
  final String? barcode;
  final String? description;

  const AIProductData({
    this.productName,
    this.brandName,
    this.manufacturer,
    this.category,
    this.netQuantity,
    this.quantityUnit,
    this.mrp,
    this.sellingPrice,
    this.pricePerUnit,
    this.ingredients,
    this.expiryDate,
    this.barcode,
    this.description,
  });

  factory AIProductData.fromJson(Map<String, dynamic> json) {
    double? readNumber(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    String? readText(dynamic value) {
      if (value == null) return null;
      final text = value.toString().trim();
      return text.isEmpty ? null : text;
    }

    return AIProductData(
      productName: readText(json['productName']),
      brandName: readText(json['brandName']),
      manufacturer: readText(json['manufacturer']),
      category: readText(json['category']),
      netQuantity: readNumber(json['netQuantity']),
      quantityUnit: readText(json['quantityUnit']),
      mrp: readNumber(json['mrp']),
      sellingPrice: readNumber(json['sellingPrice']),
      pricePerUnit: readNumber(json['pricePerUnit']),
      ingredients: readText(json['ingredients']),
      expiryDate: readText(json['expiryDate']),
      barcode: readText(json['barcode']),
      description: readText(json['description']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productName': productName,
      'brandName': brandName,
      'manufacturer': manufacturer,
      'category': category,
      'netQuantity': netQuantity,
      'quantityUnit': quantityUnit,
      'mrp': mrp,
      'sellingPrice': sellingPrice,
      'pricePerUnit': pricePerUnit,
      'ingredients': ingredients,
      'expiryDate': expiryDate,
      'barcode': barcode,
      'description': description,
    };
  }
}
