import 'dart:convert';

int _safeInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString().trim()) ?? fallback;
}

String _safeString(dynamic v, [String fallback = '']) {
  if (v == null) return fallback;
  return v.toString();
}

class ProductMetadata {
  final List<Category> category;
  final List<Size> size;
  final List<Color> color;
  final List<Brand> brand;
  final List<Unit> unit;

  ProductMetadata({
    required this.category,
    required this.size,
    required this.color,
    required this.brand,
    required this.unit,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'category': category.map((x) => x.toMap()).toList(),
      'size': size.map((x) => x.toMap()).toList(),
      'color': color.map((x) => x.toMap()).toList(),
      'brand': brand.map((x) => x.toMap()).toList(),
      'unit': unit.map((x) => x.toMap()).toList(),
    };
  }

  factory ProductMetadata.fromMap(Map<String, dynamic> map) {
    final rawCategories = map['categories'] ?? map['category'];
    return ProductMetadata(
      category:
          rawCategories is List
              ? rawCategories
                  .whereType<Map<String, dynamic>>()
                  .map(Category.fromMap)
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
      brand:
          map['brands'] is List
              ? (map['brands'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map(Brand.fromMap)
                  .toList()
              : [],
      unit:
          map['units'] is List
              ? (map['units'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map(Unit.fromMap)
                  .toList()
              : [],
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductMetadata.fromJson(String source) =>
      ProductMetadata.fromMap(json.decode(source) as Map<String, dynamic>);

  factory ProductMetadata.empty() =>
      ProductMetadata(category: [], size: [], color: [], brand: [], unit: []);
}

class Category {
  final int id;
  final String name;
  Category({required this.id, required this.name});

  Map<String, dynamic> toMap() => <String, dynamic>{'id': id, 'name': name};

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: _safeInt(map['id']),
      name: _safeString(map['name']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Category.fromJson(String source) =>
      Category.fromMap(json.decode(source) as Map<String, dynamic>);
}

class SubCategory {
  final int id;
  final String name;
  SubCategory({required this.id, required this.name});

  Map<String, dynamic> toMap() => <String, dynamic>{'id': id, 'name': name};

  factory SubCategory.fromMap(Map<String, dynamic> map) {
    return SubCategory(
      id: _safeInt(map['id']),
      name: _safeString(map['name']),
    );
  }

  String toJson() => json.encode(toMap());

  factory SubCategory.fromJson(String source) =>
      SubCategory.fromMap(json.decode(source) as Map<String, dynamic>);
}

class Size {
  final int id;
  final String name;
  Size({required this.id, required this.name});

  Map<String, dynamic> toMap() => <String, dynamic>{'id': id, 'name': name};

  factory Size.fromMap(Map<String, dynamic> map) {
    return Size(
      id: _safeInt(map['id']),
      name: _safeString(map['name']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Size.fromJson(String source) =>
      Size.fromMap(json.decode(source) as Map<String, dynamic>);
}

class Color {
  final int id;
  final String name;
  final String colorCode;
  Color({required this.id, required this.name, required this.colorCode});

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'name': name,
    'colorCode': colorCode,
  };

  factory Color.fromMap(Map<String, dynamic> map) {
    return Color(
      id: _safeInt(map['id']),
      name: _safeString(map['name']),
      colorCode: _safeString(map['color_code']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Color.fromJson(String source) =>
      Color.fromMap(json.decode(source) as Map<String, dynamic>);
}

class Brand {
  final int id;
  final String name;
  Brand({required this.id, required this.name});

  Map<String, dynamic> toMap() => <String, dynamic>{'id': id, 'name': name};

  factory Brand.fromMap(Map<String, dynamic> map) {
    return Brand(
      id: _safeInt(map['id']),
      name: _safeString(map['name']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Brand.fromJson(String source) =>
      Brand.fromMap(json.decode(source) as Map<String, dynamic>);
}

class Unit {
  final int id;
  final String name;
  Unit({required this.id, required this.name});

  Map<String, dynamic> toMap() => <String, dynamic>{'id': id, 'name': name};

  factory Unit.fromMap(Map<String, dynamic> map) {
    return Unit(
      id: _safeInt(map['id']),
      name: _safeString(map['name']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Unit.fromJson(String source) =>
      Unit.fromMap(json.decode(source) as Map<String, dynamic>);
}
