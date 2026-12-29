import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:razin_commerce_seller_flutter/config/app_constants.dart';
import 'package:razin_commerce_seller_flutter/features/auth/models/login_response_model/user.dart';

class HiveService {
  final Ref ref;
  HiveService({required this.ref});

  Future<void> saveToken({required String token}) async {
    final box = await Hive.openBox(AppConstants.authBox);
    await box.put(AppConstants.authToken, token);
  }

  Future<void> setPrimaryColor({required String color}) async {
    final box = Hive.box(AppConstants.appSettingsBox);
    await box.put(AppConstants.primaryColor, color);
  }

  Future<void> setAppTheme({required bool isDarkTheme}) async {
    final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
    await appSettingsBox.put(AppConstants.isDarkTheme, isDarkTheme);
  }

  Future<void> setAppLocale({required String appLocale}) async {
    final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
    await appSettingsBox.put(AppConstants.appLocal, appLocale);
  }

  String getAppLocale() {
    final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
    final raw = appSettingsBox.get(AppConstants.appLocal, defaultValue: 'ar');
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
    return 'ar';
  }

  Future<void> saveDeliverySettings({
    required double deliveryCharge,
    required String estimatedDeliveryTime,
    int? minDeliveryMinutes,
    int? maxDeliveryMinutes,
  }) async {
    final box = Hive.box(AppConstants.appSettingsBox);
    await box.put(AppConstants.deliveryChargeKey, deliveryCharge);
    await box.put(
      AppConstants.estimatedDeliveryMinutesKey,
      estimatedDeliveryTime.trim(),
    );
    if (minDeliveryMinutes != null) {
      await box.put(AppConstants.minDeliveryMinutesKey, minDeliveryMinutes);
    }
    if (maxDeliveryMinutes != null) {
      await box.put(AppConstants.maxDeliveryMinutesKey, maxDeliveryMinutes);
    }
  }

  double getDeliveryCharge({double fallback = 0.0}) {
    final box = Hive.box(AppConstants.appSettingsBox);
    final raw = box.get(AppConstants.deliveryChargeKey);
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw) ?? fallback;
    return fallback;
  }

  String? getEstimatedDeliveryTimeText() {
    final box = Hive.box(AppConstants.appSettingsBox);
    final minVal = getMinDeliveryMinutes();
    final maxVal = getMaxDeliveryMinutes();
    if (minVal != null && maxVal != null) {
      return '$minVal-$maxVal';
    }
    final raw = box.get(AppConstants.estimatedDeliveryMinutesKey);
    if (raw == null) return null;
    final text = raw.toString().trim();
    return text.isNotEmpty && text != 'null' && text != '0' ? text : null;
  }

  int? getMinDeliveryMinutes() {
    final box = Hive.box(AppConstants.appSettingsBox);
    final raw = box.get(AppConstants.minDeliveryMinutesKey);
    if (raw is int && raw > 0) return raw;
    if (raw != null) {
      final parsed = int.tryParse(raw.toString().trim());
      if (parsed != null && parsed > 0) return parsed;
    }
    return null;
  }

  int? getMaxDeliveryMinutes() {
    final box = Hive.box(AppConstants.appSettingsBox);
    final raw = box.get(AppConstants.maxDeliveryMinutesKey);
    if (raw is int && raw > 0) return raw;
    if (raw != null) {
      final parsed = int.tryParse(raw.toString().trim());
      if (parsed != null && parsed > 0) return parsed;
    }
    return null;
  }

  (int, int) getDeliveryMinutesRange({String? serverEstimatedText}) {
    final savedMin = getMinDeliveryMinutes();
    final savedMax = getMaxDeliveryMinutes();
    if (savedMin != null && savedMax != null) {
      return savedMax >= savedMin ? (savedMin, savedMax) : (savedMin, savedMin);
    }

    final candidate =
        getEstimatedDeliveryTimeText() ?? serverEstimatedText ?? '';
    final matches = RegExp(r'\d+')
        .allMatches(candidate)
        .map((m) => int.tryParse(m.group(0)!))
        .whereType<int>()
        .where((v) => v > 0)
        .toList();

    if (matches.length >= 2) {
      final first = matches[0];
      final second = matches[1];
      return second >= first ? (first, second) : (second, first);
    } else if (matches.length == 1) {
      final single = matches[0];
      return (single, single);
    }

    return (15, 20);
  }

  Set<int> getCompletedDeliveryOrderIds() {
    final box = Hive.box(AppConstants.appSettingsBox);
    final raw = box.get(AppConstants.completedDeliveryOrderIds);
    if (raw is List) {
      return raw
          .map((e) => e is int ? e : int.tryParse('$e'))
          .whereType<int>()
          .toSet();
    }
    return <int>{};
  }

  Future<void> markOrderCompletedLocally(int orderId) async {
    final box = Hive.box(AppConstants.appSettingsBox);
    final ids = getCompletedDeliveryOrderIds()..add(orderId);
    await box.put(AppConstants.completedDeliveryOrderIds, ids.toList());
    final activeId = getActiveDeliveryOrderId();
    if (activeId == orderId) {
      await clearActiveDeliveryOrderId();
    }
  }

  int? getActiveDeliveryOrderId() {
    final box = Hive.box(AppConstants.appSettingsBox);
    final raw = box.get(AppConstants.activeDeliveryOrderIdKey);
    if (raw is int) return raw;
    if (raw != null) return int.tryParse('$raw');
    return null;
  }

  Future<void> setActiveDeliveryOrderId(int orderId) async {
    final box = Hive.box(AppConstants.appSettingsBox);
    await box.put(AppConstants.activeDeliveryOrderIdKey, orderId);
  }

  Future<void> clearActiveDeliveryOrderId() async {
    final box = Hive.box(AppConstants.appSettingsBox);
    await box.delete(AppConstants.activeDeliveryOrderIdKey);
  }

  Future<String?> getToken() async {
    final box = await Hive.openBox(AppConstants.authBox);
    final value = box.get(AppConstants.authToken);
    return value?.toString();
  }

  Future<void> clearToken() async {
    final box = await Hive.openBox(AppConstants.authBox);
    await box.delete(AppConstants.authToken);
  }

  Future<void> saveUserInfo({required LoginUser userInfo}) async {
    final userBox = await Hive.openBox(AppConstants.userBox);
    await userBox.put(AppConstants.userData, userInfo.toMap());
  }

  Future<LoginUser?> getUserInfo() async {
    final userBox = await Hive.openBox(AppConstants.userBox);
    Map<dynamic, dynamic>? userInfo = userBox.get(AppConstants.userData);
    if (userInfo != null) {
      return LoginUser.fromMap(userInfo);
    }
    return null;
  }
}
