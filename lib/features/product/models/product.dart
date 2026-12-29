class Product {
  final int id;
  final String? name;
  final String? thumbnail;
  final double? price;
  final double? discountPrice;
  final int? quantity;
  final String? brand;
  final bool isActive;

  Product({
    required this.id,
    this.name,
    this.thumbnail,
    this.price,
    this.discountPrice,
    this.quantity,
    this.brand,
    required this.isActive,
  });

  static int _toInt(dynamic v, [int fallback = 0]) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  factory Product.fromMap(Map<String, dynamic> json) => Product(
    id: _toInt(json['id']),
    name: json['name']?.toString(),
    thumbnail: json['thumbnail']?.toString() ?? '',
    price: _toDouble(json['price']) ?? 0.0,
    discountPrice: _toDouble(json['discount_price']),
    quantity: json['quantity'] != null ? _toInt(json['quantity']) : null,
    brand: json['brand']?.toString(),
    isActive: json['is_active'] == true || json['is_active'] == 1,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'thumbnail': thumbnail,
    'price': price,
    'discount_price': discountPrice,
    'quantity': quantity,
    'brand': brand,
    'is_active': isActive,
  };
}
