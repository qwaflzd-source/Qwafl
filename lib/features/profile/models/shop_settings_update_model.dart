class ShopSettingsUpdateModel {
  final dynamic estimatedDeliveryTime;
  final double? deliveryCharge;
  final String openingTime;
  final String closingTime;
  final List<String> offDays;
  final String orderPrefix;
  final String minimumOrderAmount;

  ShopSettingsUpdateModel({
    required this.estimatedDeliveryTime,
    this.deliveryCharge,
    required this.openingTime,
    required this.closingTime,
    this.offDays = const [],
    required this.orderPrefix,
    required this.minimumOrderAmount,
  });

  ShopSettingsUpdateModel copyWith({dynamic estimatedDeliveryTime}) {
    return ShopSettingsUpdateModel(
      estimatedDeliveryTime:
          estimatedDeliveryTime ?? this.estimatedDeliveryTime,
      deliveryCharge: deliveryCharge,
      openingTime: openingTime,
      closingTime: closingTime,
      offDays: offDays,
      orderPrefix: orderPrefix,
      minimumOrderAmount: minimumOrderAmount,
    );
  }

  /// Extracts a safe integer (1..120) if the backend requires an integer fallback
  /// for flexible range inputs such as "5-10" or "10-20".
  int get fallbackEstimatedMinutesInt {
    final raw = estimatedDeliveryTime.toString().trim();
    final matches = RegExp(r'\d+').allMatches(raw).toList();
    if (matches.isNotEmpty) {
      final parsed = int.tryParse(matches.last.group(0)!) ?? 30;
      return parsed.clamp(1, 120);
    }
    return 30;
  }

  Map<String, dynamic> toJson() {
    final parsedMinOrder = double.tryParse(minimumOrderAmount.trim());
    final dynamic normalizedMinOrderAmount =
        parsedMinOrder == null
            ? 0
            : (parsedMinOrder % 1 == 0
                ? parsedMinOrder.toInt()
                : double.parse(parsedMinOrder.toStringAsFixed(2)));

    return {
      'estimated_delivery_time': estimatedDeliveryTime,
      if (deliveryCharge != null) 'delivery_charge': deliveryCharge,
      'opening_time': openingTime,
      'closing_time': closingTime,
      'off_day': offDays,
      'prefix': orderPrefix,
      'min_order_amount': normalizedMinOrderAmount,
    };
  }
}
