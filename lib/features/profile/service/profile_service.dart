
import 'package:flutter/material.dart' hide Banner;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:razin_commerce_seller_flutter/features/common/models/common_model.dart';
import 'package:razin_commerce_seller_flutter/features/profile/models/profile_details.dart';
import 'package:razin_commerce_seller_flutter/features/profile/models/shop_info_update_model.dart';
import 'package:razin_commerce_seller_flutter/features/profile/models/shop_settings_update_model.dart';
import 'package:razin_commerce_seller_flutter/features/profile/models/user_info_update_model.dart';
import 'package:razin_commerce_seller_flutter/features/profile/providers/profile_provider.dart';

class ProfileDetailsService
    extends StateNotifier<AsyncValue<UserAccountDetails>> {
  final Ref ref;

  ProfileDetailsService({required this.ref})
    : super(const AsyncValue.loading()) {
    getProfileDetails();
  }

  Future<void> getProfileDetails() async {
    try {
      state = const AsyncValue.loading();
      final response =
          await ref.read(profileRepositoryProvider).getProfileDetails();
      final rawData = response.data;
      final userJson =
          (rawData is Map && rawData['data'] is Map)
              ? rawData['data']['user']
              : null;

      if (userJson is Map<String, dynamic>) {
        state = AsyncValue.data(UserAccountDetails.fromJson(userJson));
      } else {
        state = AsyncValue.error(
          'Invalid profile response format',
          StackTrace.current,
        );
      }
    } catch (e, stackTrace) {
      state = AsyncValue.error(e.toString(), stackTrace);
    }
  }
}

class UserInfoUpdateService extends StateNotifier<bool> {
  final Ref ref;

  UserInfoUpdateService({required this.ref}) : super(false);

  Future<CommonResponseModel> updateUserInfo({
    required UserInfoUpdateMode model,
    required XFile? image,
  }) async {
    try {
      state = true;
      final response = await ref
          .read(profileRepositoryProvider)
          .updateUserInfo(model: model, image: image);
      final status = response.statusCode == 200;
      final message = (response.data?['message'] ?? '').toString();
      state = false;
      return CommonResponseModel(status: status, message: message);
    } catch (e) {
      state = false;
      return CommonResponseModel(status: false, message: e.toString());
    }
  }
}

class ShopInfoService extends StateNotifier<bool> {
  final Ref ref;

  ShopInfoService({required this.ref}) : super(false);

  Future<CommonResponseModel> updateShopInfo({
    required ShopInfoUpdateModel model,
    required XFile? image,
  }) async {
    try {
      state = true;
      final response = await ref
          .read(profileRepositoryProvider)
          .updateShopInfo(model: model, image: image);
      final status = response.statusCode == 200;
      final message = (response.data?['message'] ?? '').toString();
      state = false;
      return CommonResponseModel(status: status, message: message);
    } catch (e) {
      state = false;
      return CommonResponseModel(status: false, message: e.toString());
    }
  }
}

class ShopSettingsService extends StateNotifier<bool> {
  final Ref ref;

  ShopSettingsService({required this.ref}) : super(false);

  Future<CommonResponseModel> updateShopSettings({
    required ShopSettingsUpdateModel model,
  }) async {
    try {
      state = true;
      var response = await ref
          .read(profileRepositoryProvider)
          .updateShopSettings(model: model);

      // If the server validates estimated_delivery_time strictly as integer (1..120)
      // when given a flexible text range like "5-10", retry automatically with a safe
      // numeric value while keeping the exact text saved locally in Hive.
      if (response.statusCode != 200 &&
          model.estimatedDeliveryTime is! int) {
        final fallbackModel = model.copyWith(
          estimatedDeliveryTime: model.fallbackEstimatedMinutesInt,
        );
        response = await ref
            .read(profileRepositoryProvider)
            .updateShopSettings(model: fallbackModel);
      }

      final status = response.statusCode == 200;
      final message = (response.data?['message'] ?? '').toString();
      state = false;
      return CommonResponseModel(status: status, message: message);
    } catch (e) {
      state = false;
      return CommonResponseModel(status: false, message: e.toString());
    }
  }
}

class ShopBannerService extends StateNotifier<bool> {
  final Ref ref;

  ShopBannerService({required this.ref}) : super(false);

  List<Banner> _banners = [];

  List<Banner> get banners => _banners;

  Future<CommonResponseModel> getShopBanners() async {
    try {
      state = true;
      final response =
          await ref.read(profileRepositoryProvider).getShopBanners();
      final status = response.statusCode == 200;
      final rawBanners = response.data?['data']?['banners'];
      if (rawBanners is List) {
        _banners =
            rawBanners
                .whereType<Map<String, dynamic>>()
                .map((banner) => Banner.fromJson(banner))
                .toList();
      } else {
        _banners = [];
      }

      final message = (response.data?['message'] ?? '').toString();
      state = false;
      return CommonResponseModel(status: status, message: message);
    } catch (e) {
      state = false;
      return CommonResponseModel(status: false, message: e.toString());
    }
  }

  Future<CommonResponseModel> addNewBanner({required XFile? image}) async {
    try {
      state = true;
      final response = await ref
          .read(profileRepositoryProvider)
          .addNewBanner(image: image);
      final status = response.statusCode == 200;
      _banners = _extractUserBanners(response.data);
      final message = (response.data?['message'] ?? '').toString();
      state = false;
      return CommonResponseModel(status: status, message: message);
    } catch (e) {
      state = false;
      return CommonResponseModel(status: false, message: e.toString());
    }
  }

  Future<CommonResponseModel> updateBanner({
    required XFile? image,
    required int id,
  }) async {
    try {
      state = true;
      final response = await ref
          .read(profileRepositoryProvider)
          .updateBanner(image: image, id: id);
      final status = response.statusCode == 200;
      _banners = _extractUserBanners(response.data);
      final message = (response.data?['message'] ?? '').toString();
      state = false;
      return CommonResponseModel(status: status, message: message);
    } catch (e) {
      state = false;
      return CommonResponseModel(status: false, message: e.toString());
    }
  }

  Future<CommonResponseModel> deleteBanner({required int id}) async {
    try {
      state = true;
      final response = await ref
          .read(profileRepositoryProvider)
          .deleteBanner(id: id);
      final status = response.statusCode == 200;
      _banners = _extractUserBanners(response.data);
      final message = (response.data?['message'] ?? '').toString();
      state = false;
      return CommonResponseModel(status: status, message: message);
    } catch (e) {
      state = false;
      return CommonResponseModel(status: false, message: e.toString());
    }
  }

  List<Banner> _extractUserBanners(dynamic responseData) {
    final rawBanners = responseData?['data']?['user']?['banners'];
    if (rawBanners is List) {
      return rawBanners
          .whereType<Map<String, dynamic>>()
          .map((banner) => Banner.fromJson(banner))
          .toList();
    }
    return [];
  }
}

class ShopStatusToggleService extends StateNotifier<bool> {
  final Ref ref;

  ShopStatusToggleService({required this.ref}) : super(false);

  Future<CommonResponseModel> toggle() async {
    try {
      state = true;
      final response = await ref
          .read(profileRepositoryProvider)
          .toggleShopStatus();
      final status = response.statusCode == 200;
      final message = (response.data?['message'] ?? '').toString();
      final newShopStatus = response.data?['status'];
      state = false;
      return CommonResponseModel(
        status: status,
        message: message,
        data: newShopStatus,
      );
    } catch (e) {
      state = false;
      debugPrint('Error in toggleShopStatus: $e');
      return CommonResponseModel(status: false, message: e.toString());
    }
  }
}

class OwnerPinService extends StateNotifier<AsyncValue<OwnerPinState>> {
  final Ref ref;

  OwnerPinService({required this.ref}) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    try {
      state = const AsyncValue.loading();
      final response = await ref
          .read(profileRepositoryProvider)
          .getOwnerPinStatus();
      final hasPin = response.data?['has_pin'] == true;
      state = AsyncValue.data(OwnerPinState(hasPin: hasPin, isUnlocked: false, statusLoaded: true));
    } catch (e, st) {
      state = AsyncValue.data(const OwnerPinState(hasPin: false, isUnlocked: false, statusLoaded: false));
      debugPrint('Error loading PIN status: $e');
    }
  }

  Future<CommonResponseModel> verifyPin(String pin) async {
    try {
      final response = await ref
          .read(profileRepositoryProvider)
          .verifyOwnerPin(pin);
      final status = response.statusCode == 200;
      final message = (response.data?['message'] ?? '').toString();
      if (status) {
        final current = state.value;
        state = AsyncValue.data(OwnerPinState(
          hasPin: current?.hasPin ?? true,
          isUnlocked: true,
          statusLoaded: true,
        ));
      }
      return CommonResponseModel(status: status, message: message);
    } catch (e) {
      return CommonResponseModel(status: false, message: e.toString());
    }
  }

  Future<CommonResponseModel> setPin({required String pin, String? currentPin}) async {
    try {
      final response = await ref
          .read(profileRepositoryProvider)
          .setOwnerPin(pin: pin, currentPin: currentPin);
      final status = response.statusCode == 200;
      final message = (response.data?['message'] ?? '').toString();
      if (status) {
        state = AsyncValue.data(const OwnerPinState(hasPin: true, isUnlocked: true, statusLoaded: true));
      }
      return CommonResponseModel(status: status, message: message);
    } catch (e) {
      return CommonResponseModel(status: false, message: e.toString());
    }
  }

  void lock() {
    final current = state.value;
    state = AsyncValue.data(OwnerPinState(
      hasPin: current?.hasPin ?? false,
      isUnlocked: false,
      statusLoaded: current?.statusLoaded ?? false,
    ));
  }
}

class OwnerPinState {
  final bool hasPin;
  final bool isUnlocked;
  final bool statusLoaded;

  const OwnerPinState({required this.hasPin, required this.isUnlocked, this.statusLoaded = false});
}
