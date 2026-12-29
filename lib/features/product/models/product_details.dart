import 'dart:convert';

import 'package:razin_commerce_seller_flutter/features/product/models/product_metadata.dart';

int _parseInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? fallback;
}

double _parseDouble(dynamic v, [double fallback = 0.0]) {
  if (v == null) return fallback;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? fallback;
}

class ProductDetails {
  final int id;
  final String name;
  final double price;
  final double? discountPrice;
  final int quantity;
  final int code;
  final int minOrderQuantity;
  final String thumbnail;
  final List<AdditionalThumbnail> additionalThumbnails;
  final List<Size> size;
  final List<Color> color;
  final Category category;
  final List<SubCategory> subCategory;
  final Brand? brand;
  final Unit? unit;
  final String shortDescription;
  final String description;

  ProductDetails({
    required this.id,
    required this.name,
    required this.price,
    this.discountPrice,
    required this.quantity,
    required this.code,
    required this.minOrderQuantity,
    required this.thumbnail,
    required this.additionalThumbnails,
    required this.size,
    required this.color,
    required this.category,
    required this.subCategory,
    this.brand,
    required this.unit,
    required this.shortDescription,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'price': price,
      'discountPrice': discountPrice,
      'quantity': quantity,
      'code': code,
      'minOrderQuantity': minOrderQuantity,
      'thumbnail': thumbnail,
      'additionalThumbnails':
          additionalThumbnails.map((x) => x.toMap()).toList(),
      'size': size.map((x) => x.toMap()).toList(),
      'color': color.map((x) => x.toMap()).toList(),
      'category': category.toMap(),
      'subCategory': subCategory.map((x) => x.toMap()).toList(),
      'brand': brand?.toMap(),
      'unit': unit?.toMap(),
      'shortDescription': shortDescription,
      'description': description,
    };
  }

  factory ProductDetails.fromMap(Map<String, dynamic> map) {
    return ProductDetails(
      id: _parseInt(map['id']),
      name: (map['name'] ?? '').toString(),
      price: _parseDouble(map['price']),
      discountPrice:
          map['discount_price'] != null
              ? _parseDouble(map['discount_price'])
              : null,
      quantity: _parseInt(map['quantity'], 9999),
      code: _parseInt(map['code']),
      minOrderQuantity: _parseInt(map['min_order_quantity'], 1),
      thumbnail: (map['thumbnail'] ?? '').toString(),
      additionalThumbnails:
          map['additional_thumbnail'] is List
              ? (map['additional_thumbnail'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map(AdditionalThumbnail.fromMap)
                  .toList()
              : [],
      size:
          map['sizes'] is List
              ? (map['sizes'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map(Size.fromMap)
                  .toList()
              : [],
      color:
          map['colors'] is List
              ? (map['colors'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map(Color.fromMap)
                  .toList()
              : [],
      subCategory:
          map['sub_categories'] is List
              ? (map['sub_categories'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map(SubCategory.fromMap)
                  .toList()
              : [],
      category:
          map['category'] is Map<String, dynamic>
              ? Category.fromMap(map['category'] as Map<String, dynamic>)
              : Category(id: 0, name: ''),
      brand:
          map['brand'] is Map<String, dynamic>
              ? Brand.fromMap(map['brand'] as Map<String, dynamic>)
              : null,
      unit:
          map['unit'] is String
              ? Unit(id: 0, name: map['unit'] as String)
              : map['unit'] is Map<String, dynamic>
                  ? Unit.fromMap(map['unit'] as Map<String, dynamic>)
                  : null,
      shortDescription: (map['short_description'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductDetails.fromJson(String source) =>
      ProductDetails.fromMap(json.decode(source) as Map<String, dynamic>);
}

class AdditionalThumbnail {
  final int id;
  final String thumbnail;
  AdditionalThumbnail({required this.id, required this.thumbnail});

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'thumbnail': thumbnail,
  };

  factory AdditionalThumbnail.fromMap(Map<String, dynamic> map) {
    return AdditionalThumbnail(
      id: _parseInt(map['id']),
      thumbnail: (map['thumbnail'] ?? '').toString(),
    );
  }

  String toJson() => json.encode(toMap());

  factory AdditionalThumbnail.fromJson(String source) =>
      AdditionalThumbnail.fromMap(json.decode(source) as Map<String, dynamic>);
}
