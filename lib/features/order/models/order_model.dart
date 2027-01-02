class Order {
  Order({
    required this.id,
    required this.orderCode,
    required this.amount,
    required this.orderStatus,
    required this.paymentStatus,
    required this.paymentMethod,
    this.pickupDate,
    this.deliveryDate,
    this.estimatedDeliveryDate,
    required this.orderPlaced,
    this.orderDateTime,
    required this.deliveryCharge,
    required this.user,
    required this.products,
    this.rider,
  });

  late final int id;
  late final String orderCode;
  late final double amount;
  late final String orderStatus;
  late final String paymentStatus;
  late final String paymentMethod;
  late final String? pickupDate;
  late final String? deliveryDate;
  late final String? estimatedDeliveryDate;
  late final String orderPlaced;
  late final DateTime? orderDateTime;
  late final double deliveryCharge;
  late final User user;
  late final List<Products> products;
  late final Rider? rider;

  Order copyWith({String? orderStatus}) {
    return Order(
      id: id,
      orderCode: orderCode,
      amount: amount,
      orderStatus: orderStatus ?? this.orderStatus,
      paymentStatus: paymentStatus,
      paymentMethod: paymentMethod,
      pickupDate: pickupDate,
      deliveryDate: deliveryDate,
      estimatedDeliveryDate: estimatedDeliveryDate,
      orderPlaced: orderPlaced,
      orderDateTime: orderDateTime,
      deliveryCharge: deliveryCharge,
      user: user,
      products: products,
      rider: rider,
    );
  }

  static DateTime? _parseOrderDateTime(Map<String, dynamic> json) {
    final primaryCandidates = [
      json['created_at'],
      json['order_placed_at'],
      json['order_date_time'],
      json['placed_at'],
      json['order_placed'],
    ];
    for (final raw in primaryCandidates) {
      if (raw == null) continue;
      final str = raw.toString().trim();
      if (str.isEmpty || str == 'null') continue;
      final isoParsed = DateTime.tryParse(str);
      if (isoParsed != null) return isoParsed;
    }
    return null;
  }

  Order.fromJson(Map<String, dynamic> json) {
    id = (json['id'] is int)
        ? json['id'] as int
        : int.tryParse('${json['id'] ?? 0}') ?? 0;
    orderCode = (json['order_code'] ?? '').toString();
    amount = (json['amount'] is num)
        ? (json['amount'] as num).toDouble()
        : double.tryParse('${json['amount'] ?? 0}') ?? 0.0;
    orderStatus = (json['order_status'] ?? '').toString();
    paymentStatus = (json['payment_status'] ?? '').toString();
    paymentMethod = (json['payment_method'] ?? '').toString();
    pickupDate = json['pickup_date']?.toString();
    deliveryDate = json['delivery_date']?.toString();
    estimatedDeliveryDate =
        (json['estimated_delivery_date'] ?? json['estimated_delivery_time'])
            ?.toString();
    final placedStr =
        (json['placed_at'] ?? json['order_placed'] ?? '').toString().trim();
    final timeStr =
        (json['order_time'] ?? json['time'] ?? '').toString().trim();
    orderPlaced =
        (timeStr.isNotEmpty && !placedStr.contains(timeStr))
            ? '$placedStr - $timeStr'
            : placedStr;
    orderDateTime = _parseOrderDateTime(json);
    deliveryCharge = (json['delivery_charge'] is num)
        ? (json['delivery_charge'] as num).toDouble()
        : double.tryParse('${json['delivery_charge'] ?? 0}') ?? 0.0;
    user = User.fromJson(
      json['user'] is Map<String, dynamic>
          ? json['user'] as Map<String, dynamic>
          : <String, dynamic>{},
    );
    rider = json['rider'] is Map<String, dynamic>
        ? Rider.fromJson(json['rider'] as Map<String, dynamic>)
        : null;
    products = (json['products'] is List)
        ? List.from(json['products'])
            .whereType<Map<String, dynamic>>()
            .map((e) => Products.fromJson(e))
            .toList()
        : <Products>[];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['order_code'] = orderCode;
    data['amount'] = amount;
    data['order_status'] = orderStatus;
    data['payment_status'] = paymentStatus;
    data['payment_method'] = paymentMethod;
    data['pickup_date'] = pickupDate;
    data['delivery_date'] = deliveryDate;
    data['estimated_delivery_date'] = estimatedDeliveryDate;
    data['order_placed'] = orderPlaced;
    if (orderDateTime != null) {
      data['created_at'] = orderDateTime!.toIso8601String();
    }
    data['delivery_charge'] = deliveryCharge;
    data['user'] = user.toJson();
    data['products'] = products.map((e) => e.toJson()).toList();
    return data;
  }
}

class User {
  User({
    required this.id,
    required this.name,
    required this.phone,
    required this.profilePhoto,
    required this.address,
  });
  late final int id;
  late final String name;
  late final String phone;
  late final String profilePhoto;
  late final Address address;

  User.fromJson(Map<String, dynamic> json) {
    id = (json['id'] is int)
        ? json['id'] as int
        : int.tryParse('${json['id'] ?? 0}') ?? 0;
    name = (json['name'] ?? '').toString();
    phone = (json['phone'] ?? '').toString();
    profilePhoto = (json['profile_photo'] ?? '').toString();
    address = Address.fromJson(
      json['address'] is Map<String, dynamic>
          ? json['address'] as Map<String, dynamic>
          : <String, dynamic>{},
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['phone'] = phone;
    data['profile_photo'] = profilePhoto;
    data['address'] = address.toJson();
    return data;
  }
}

class Address {
  Address({
    required this.id,
    required this.name,
    required this.phone,
    required this.area,
    required this.flatNo,
    required this.addressType,
    required this.addressLine,
    required this.addressLine2,
    required this.postCode,
    required this.isDefault,
    this.langitude,
    required this.latitude,
  });
  late final int id;
  late final String? name;
  late final String? phone;
  late final String? area;
  late final String? flatNo;
  late final String? addressType;
  late final String? addressLine;
  late final String? addressLine2;
  late final String? postCode;
  late final bool isDefault;
  late final String? langitude;
  late final String? latitude;

  String? get longitude => langitude;

  Address.fromJson(Map<String, dynamic> json) {
    id = (json['id'] is int)
        ? json['id'] as int
        : int.tryParse('${json['id'] ?? 0}') ?? 0;
    name = (json['name'] ?? '').toString();
    phone = (json['phone'] ?? '').toString();
    area = json['area']?.toString();
    flatNo = (json['flat_no'] ?? '').toString();
    addressType = (json['address_type'] ?? '').toString();
    addressLine = (json['address_line'] ?? '').toString();
    addressLine2 = (json['address_line2'] ?? '').toString();
    postCode = (json['post_code'] ?? '').toString();
    isDefault = json['is_default'] == true || json['is_default'] == 1;
    final rawLng =
        json['longitude'] ?? json['langitude'] ?? json['lng'] ?? json['lon'];
    final rawLat = json['latitude'] ?? json['lat'];
    langitude =
        (rawLng == null || rawLng.toString().trim() == 'null')
            ? ''
            : rawLng.toString().trim();
    latitude =
        (rawLat == null || rawLat.toString().trim() == 'null')
            ? ''
            : rawLat.toString().trim();
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['phone'] = phone;
    data['area'] = area;
    data['flat_no'] = flatNo;
    data['address_type'] = addressType;
    data['address_line'] = addressLine;
    data['address_line2'] = addressLine2;
    data['post_code'] = postCode;
    data['is_default'] = isDefault;
    data['langitude'] = langitude;
    data['longitude'] = langitude;
    data['latitude'] = latitude;
    return data;
  }
}

class Products {
  Products({
    required this.id,
    required this.name,
    required this.brand,
    required this.thumbnail,
    required this.price,
    required this.quantity,
    required this.color,
    required this.size,
    this.unit,
  });
  late final int id;
  late final String name;
  late final String brand;
  late final String thumbnail;
  late final double? price;
  late final int quantity;
  late final String? color;
  late final String? size;
  late final String? unit;

  Products.fromJson(Map<String, dynamic> json) {
    id = (json['id'] is int)
        ? json['id'] as int
        : int.tryParse('${json['id'] ?? 0}') ?? 0;
    name = (json['name'] ?? '').toString();
    brand = (json['brand'] ?? '').toString();
    thumbnail = (json['thumbnail'] ?? '').toString();
    price = (json['price'] is num)
        ? (json['price'] as num).toDouble()
        : double.tryParse('${json['price'] ?? 0}') ?? 0.0;
    quantity = (json['quantity'] is int)
        ? json['quantity'] as int
        : int.tryParse('${json['quantity'] ?? 0}') ?? 0;
    color = json['color']?.toString();
    size = json['size']?.toString();
    unit = (json['unit'] ?? '').toString();
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['brand'] = brand;
    data['thumbnail'] = thumbnail;
    data['price'] = price;
    data['quantity'] = quantity;
    data['color'] = color;
    data['size'] = size;
    data['unit'] = unit;
    return data;
  }
}

class Rider {
  Rider({
    required this.id,
    required this.name,
    required this.phone,
    required this.profilePhoto,
    required this.assignedAt,
  });
  late final int id;
  late final String name;
  late final String phone;
  late final String profilePhoto;
  late final String assignedAt;

  Rider.fromJson(Map<String, dynamic> json) {
    id = (json['id'] is int)
        ? json['id'] as int
        : int.tryParse('${json['id'] ?? 0}') ?? 0;
    name = (json['name'] ?? '').toString();
    phone = (json['phone'] ?? '').toString();
    profilePhoto = (json['profile_photo'] ?? '').toString();
    assignedAt = (json['assigned_at'] ?? '').toString();
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['phone'] = phone;
    data['profile_photo'] = profilePhoto;
    data['assigned_at'] = assignedAt;
    return data;
  }
}
