class UserAccountDetails {
  UserAccountDetails({
    required this.id,
    required this.firstName,
    this.lastName,
    required this.phone,
    required this.email,
    required this.profilePhoto,
    required this.gender,
    this.dateOfBirth,
    required this.isActive,
    required this.shopStatus,
    required this.shop,
    required this.banners,
  });

  late final int id;
  late final String firstName;
  late final String? lastName;
  late final String phone;
  late final String email;
  late final String profilePhoto;
  late final String gender;
  late final String? dateOfBirth;
  late final bool isActive;
  late final String shopStatus;
  late final Shop shop;
  late final List<Banner> banners;

  UserAccountDetails.fromJson(Map<String, dynamic> json) {
    id = _parseInt(json['id']);
    firstName = _parseString(json['first_name']);
    lastName = json['last_name']?.toString();
    phone = _parseString(json['phone']);
    email = _parseString(json['email']);
    profilePhoto = _parseString(json['profile_photo']);
    gender = _parseString(json['gender']);
    dateOfBirth = json['date_of_birth']?.toString();
    isActive = _parseBool(json['is_active']);
    shopStatus = _parseString(json['shop_status']);

    final rawShop = json['shop'];
    shop =
        rawShop is Map<String, dynamic>
            ? Shop.fromJson(rawShop)
            : Shop.fromJson({});

    final rawBanners = json['banners'];
    if (rawBanners is List) {
      banners =
          rawBanners
              .whereType<Map<String, dynamic>>()
              .map((e) => Banner.fromJson(e))
              .toList();
    } else {
      banners = [];
    }
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['phone'] = phone;
    data['email'] = email;
    data['profile_photo'] = profilePhoto;
    data['gender'] = gender;
    data['date_of_birth'] = dateOfBirth;
    data['is_active'] = isActive;
    data['shop_status'] = shopStatus;
    data['shop'] = shop.toJson();
    data['banners'] = banners.map((e) => e.toJson()).toList();
    return data;
  }
}

class Shop {
  Shop({
    required this.id,
    required this.name,
    required this.logo,
    required this.banner,
    this.address,
    required this.openTime,
    required this.closeTime,
    this.offDay,
    required this.prefix,
    required this.estimatedDeliveryTime,
    this.deliveryCharge,
    required this.minOrderAmount,
    required this.shopStatus,
    required this.totalProducts,
    required this.totalCategories,
    required this.rating,
    required this.totalReviews,
    this.description,
  });

  late final int id;
  late final String name;
  late final String logo;
  late final String banner;
  late final String? address;
  late final String openTime;
  late final String closeTime;
  late final List<String>? offDay;
  late final String prefix;
  late final String estimatedDeliveryTime;
  late final double? deliveryCharge;
  late final double minOrderAmount;
  late final String shopStatus;
  late final int totalProducts;
  late final int totalCategories;
  late final double rating;
  late final int totalReviews;
  late final String? description;

  Shop.fromJson(Map<String, dynamic> json) {
    id = _parseInt(json['id']);
    name = _parseString(json['name']);
    logo = _parseString(json['logo']);
    banner = _parseString(json['banner']);
    address = json['address']?.toString();
    openTime = _parseString(json['open_time'], fallback: '08:00');
    closeTime = _parseString(json['close_time'], fallback: '22:00');

    final rawOffDay = json['off_day'];
    if (rawOffDay is List) {
      offDay = rawOffDay.map((e) => e.toString()).toList();
    } else {
      offDay = [];
    }

    prefix = _parseString(json['prefix'], fallback: 'QP');
    estimatedDeliveryTime = _parseString(
      json['estimated_delivery_time'],
      fallback: '15-30',
    );
    deliveryCharge =
        json.containsKey('delivery_charge') && json['delivery_charge'] != null
            ? _parseDouble(json['delivery_charge'])
            : null;
    minOrderAmount = _parseDouble(json['min_order_amount']);
    shopStatus = _parseString(json['shop_status']);
    totalProducts = _parseInt(json['total_products']);
    totalCategories = _parseInt(json['total_categories']);
    rating = _parseDouble(json['rating']);
    totalReviews = _parseInt(json['total_reviews']);
    description = json['description']?.toString();
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['logo'] = logo;
    data['banner'] = banner;
    data['address'] = address;
    data['open_time'] = openTime;
    data['close_time'] = closeTime;
    data['off_day'] = offDay;
    data['prefix'] = prefix;
    data['estimated_delivery_time'] = estimatedDeliveryTime;
    if (deliveryCharge != null) {
      data['delivery_charge'] = deliveryCharge;
    }
    data['min_order_amount'] = minOrderAmount;
    data['shop_status'] = shopStatus;
    data['total_products'] = totalProducts;
    data['total_categories'] = totalCategories;
    data['rating'] = rating;
    data['total_reviews'] = totalReviews;
    data['description'] = description;
    return data;
  }
}

class Banner {
  Banner({required this.id, required this.title, required this.thumbnail});

  late final int id;
  late final String title;
  late final String thumbnail;

  Banner.fromJson(Map<String, dynamic> json) {
    id = _parseInt(json['id']);
    title = _parseString(json['title']);
    thumbnail = _parseString(json['thumbnail']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['thumbnail'] = thumbnail;
    return data;
  }
}

String _parseString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final str = value.toString().trim();
  return str.isEmpty ? fallback : str;
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0.0;
}

bool _parseBool(dynamic value) {
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) {
    final lower = value.toLowerCase().trim();
    return lower == 'true' || lower == '1';
  }
  return false;
}
