import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_constants.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/routes.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/common/providers/common_provider.dart';
import 'package:razin_commerce_seller_flutter/features/product/providers/product_notifers_provider.dart';
import 'package:razin_commerce_seller_flutter/utils/api_client.dart';
import 'package:razin_commerce_seller_flutter/utils/push_notification_service.dart';
import 'package:razin_commerce_seller_flutter/features/profile/models/profile_details.dart';
import 'package:razin_commerce_seller_flutter/features/profile/providers/profile_provider.dart';
import 'package:razin_commerce_seller_flutter/gen/assets.gen.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      backgroundColor: colors(context).containerColor,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Consumer(
      builder: (context, ref, _) {
        return ref
            .watch(profileDetailsServiceProvider)
            .when(
              data: (profileDetails) => SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 24.h),
                child: Column(
                  children: [
                    _buildLocaleRow(),
                    _buildUserInfoCard(
                      context: context,
                      ref: ref,
                      profileDetails: profileDetails,
                    ),
                    _buildShopInfoCard(
                      context: context,
                      ref: ref,
                      profileDetails: profileDetails,
                    ),
                    _buildShopSettingsCard(
                      context: context,
                      ref: ref,
                      profileDetails: profileDetails,
                    ),
                    _buildOwnerSettingsCard(context: context, ref: ref),
                    _buildPoliciesSection(context),
                    _buildSupportSection(context),
                    _buildUrgentWhatsAppSection(context),
                  ],
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline, size: 48.r, color: Colors.red),
                        Gap(8.h),
                        Text(
                          S.of(context).failedToLoadProfile,
                          style: AppTextStyle(context: context).text14B400,
                          textAlign: TextAlign.center,
                        ),
                        Gap(12.h),
                        ElevatedButton(
                          onPressed: () => ref
                              .read(profileDetailsServiceProvider.notifier)
                              .getProfileDetails(),
                          child: Text(S.of(context).retry),
                        ),
                      ],
                    ),
                  ),
            );
      },
    );
  }

  Widget _buildLocaleRow() {
    return Consumer(
      builder: (context, ref, _) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w).copyWith(top: 10.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [_buildLocaleWidget(context, ref)],
        ),
      ),
    );
  }

  Widget _buildLocaleWidget(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: colors(context).accentColor!),
      ),
      child: ValueListenableBuilder(
        valueListenable: Hive.box(AppConstants.appSettingsBox).listenable(),
        builder: (context, box, _) {
          final rawLocale = box.get(AppConstants.appLocal, defaultValue: 'ar');
          final String appLocale =
              (rawLocale is String &&
                      (rawLocale == 'ar' || rawLocale == 'en'))
                  ? rawLocale
                  : 'ar';
          return DropdownButton<String>(
            padding: EdgeInsets.zero,
            isDense: true,
            underline: const SizedBox(),
            style: AppTextStyle(context: context).text14B400,
            value: appLocale,
            items: appLocales
                .map(
                  (locale) => DropdownMenuItem<String>(
                    value: locale['value'],
                    child: Text(locale['key'] ?? ''),
                  ),
                )
                .toList(),
            onChanged: (value) async {
              if (value == null) return;
              ref.read(hiveServiceProvider).setAppLocale(appLocale: value);
              final deviceKey = await PushNotificationService.getToken();
              if (deviceKey != null && deviceKey.isNotEmpty) {
                try {
                  await ref.read(apiClientProvider).post(
                    AppConstants.updateLocale,
                    data: {
                      'device_key': deviceKey,
                      'locale': value,
                    },
                  );
                } catch (_) {}
              }
            },
          );
        },
      ),
    );
  }

  PreferredSize _buildAppBar() {
    return PreferredSize(
      preferredSize: Size(double.infinity, 60.h),
      child: Consumer(
        builder: (context, ref, _) {
          return ref
              .watch(profileDetailsServiceProvider)
              .maybeWhen(
                orElse: () => Container(
                  height: 60.h,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  color: colors(context).containerColor,
                ),
                data: (profileDetails) => Container(
                  height: 60.h,
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: const Alignment(-0.99, -0.12),
                      end: const Alignment(0.99, 0.12),
                      colors: [
                        AppStaticColor.black,
                        colors(context).primaryColor!,
                      ],
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          profileDetails.shop.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle(context: context).text16B700
                              .copyWith(color: AppStaticColor.white),
                        ),
                      ),
                      Gap(12.w),
                      InkWell(
                        borderRadius: BorderRadius.circular(8.r),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(
                                S.of(ctx).logout,
                                style: AppTextStyle(context: ctx).text16B700
                                    .copyWith(
                                      color: AppStaticColor.black,
                                      fontSize: 18.sp,
                                    ),
                              ),
                              content: Text(
                                S.of(ctx).areYouSureWantToLogout,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text(S.of(ctx).cancel),
                                ),
                                TextButton(
                                  onPressed: () {
                                    ref.read(hiveServiceProvider).clearToken();
                                    ref.invalidate(getProductsNotifierProvider);
                                    ref.invalidate(
                                      profileDetailsServiceProvider,
                                    );
                                    GoRouter.of(ctx).go(Routes.login);
                                  },
                                  child: Text(S.of(ctx).confirm),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.all(6.w),
                          child: SvgPicture.asset(
                            Assets.svg.logout,
                            height: 24.h,
                            width: 24.w,
                            colorFilter: const ColorFilter.mode(
                              AppStaticColor.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
        },
      ),
    );
  }

  Widget _buildUserInfoCard({
    required BuildContext context,
    required WidgetRef ref,
    required UserAccountDetails profileDetails,
  }) {
    final fullName =
        '${profileDetails.firstName} ${profileDetails.lastName ?? ''}'.trim();
    final pinState = ref.watch(ownerPinServiceProvider);
    final isUnlocked = pinState.value?.isUnlocked ?? false;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: colors(context).accentColor!,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          Assets.svg.activeProfile,
                          colorFilter: ColorFilter.mode(
                            AppStaticColor.primary,
                            BlendMode.srcIn,
                          ),
                        ),
                        Gap(6.w),
                        Text(
                          S.of(context).userInfo,
                          style: AppTextStyle(context: context).text14B700,
                        ),
                      ],
                    ),
                    if (isUnlocked)
                      GestureDetector(
                        onTap: () => GoRouter.of(context).push(
                          Routes.userInfo,
                          extra: profileDetails,
                        ),
                        child: _buildEditButton(),
                      ),
                  ],
                ),
                Gap(12.h),
                Row(
                  children: [
                    Flexible(
                      fit: FlexFit.tight,
                      flex: 1,
                      child: _buildInfoColumn(
                        context: context,
                        key: S.of(context).fullName,
                        value: fullName,
                      ),
                    ),
                    Flexible(
                      fit: FlexFit.tight,
                      flex: 1,
                      child: _buildInfoColumn(
                        context: context,
                        key: S.of(context).phoneNumber,
                        value: GlobalFunction.formatSaudiDisplayPhone(
                          profileDetails.phone,
                        ),
                        forceLtr: true,
                      ),
                    ),
                  ],
                ),
                Gap(16.h),
                _buildInfoColumn(
                  context: context,
                  key: S.of(context).email,
                  value: profileDetails.email,
                ),
              ],
            ),
          ),
          PositionedDirectional(
            end: -45,
            top: -55,
            child: GestureDetector(
              onTap: isUnlocked
                  ? () => GoRouter.of(context).push(
                      Routes.userInfo,
                      extra: profileDetails,
                    )
                  : null,
              child: _buildCorner(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopInfoCard({
    required BuildContext context,
    required WidgetRef ref,
    required UserAccountDetails profileDetails,
  }) {
    final pinState = ref.watch(ownerPinServiceProvider);
    final isUnlocked = pinState.value?.isUnlocked ?? false;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: colors(context).accentColor!,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          Assets.svg.shop,
                          width: 24.w,
                          colorFilter: ColorFilter.mode(
                            AppStaticColor.primary,
                            BlendMode.srcIn,
                          ),
                        ),
                        Gap(6.w),
                        Text(
                          S.of(context).shopInfo,
                          style: AppTextStyle(context: context).text14B700,
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: isUnlocked
                          ? () => GoRouter.of(context).push(
                              Routes.shopInfo,
                              extra: profileDetails,
                            )
                          : null,
                      child: isUnlocked ? _buildEditButton() : const SizedBox.shrink(),
                    ),
                  ],
                ),
                Gap(12.h),
                Row(
                  children: [
                    Flexible(
                      fit: FlexFit.tight,
                      flex: 1,
                      child: _buildInfoColumn(
                        context: context,
                        key: S.of(context).shopName,
                        value: profileDetails.shop.name,
                      ),
                    ),
                    Flexible(
                      fit: FlexFit.tight,
                      flex: 1,
                      child: _buildInfoColumn(
                        context: context,
                        key: S.of(context).shopPhoneNumber,
                        value: GlobalFunction.formatSaudiDisplayPhone(
                          profileDetails.phone,
                        ),
                        forceLtr: true,
                      ),
                    ),
                  ],
                ),
                Gap(16.h),
                _buildInfoColumn(
                  context: context,
                  key: S.of(context).address,
                  value: profileDetails.shop.address ?? '',
                ),
              ],
            ),
          ),
          PositionedDirectional(
            end: -45,
            top: -55,
            child: GestureDetector(
              onTap: isUnlocked
                  ? () => GoRouter.of(context).push(
                      Routes.shopInfo,
                      extra: profileDetails,
                    )
                  : null,
              child: _buildCorner(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopSettingsCard({
    required BuildContext context,
    required WidgetRef ref,
    required UserAccountDetails profileDetails,
  }) {
    return Consumer(
      builder: (context, ref, _) {
        return ValueListenableBuilder(
          valueListenable: Hive.box(AppConstants.appSettingsBox).listenable(),
          builder: (context, _, __) {
            final hive = ref.read(hiveServiceProvider);
            final (minMins, maxMins) = hive.getDeliveryMinutesRange(
              serverEstimatedText: profileDetails.shop.estimatedDeliveryTime,
            );
            final deliveryTimeText = '$minMins-$maxMins';
            final deliveryCharge = hive.getDeliveryCharge(
              fallback: profileDetails.shop.deliveryCharge ?? 0.0,
            );
            final pinState = ref.watch(ownerPinServiceProvider);
            final isUnlocked = pinState.value?.isUnlocked ?? false;

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: colors(context).accentColor!,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SvgPicture.asset(
                                  Assets.svg.shopSettings,
                                  width: 24.w,
                                  colorFilter: ColorFilter.mode(
                                    AppStaticColor.primary,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                Gap(6.w),
                                Text(
                                  S.of(context).shopSettings,
                                  style:
                                      AppTextStyle(context: context).text14B700,
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: isUnlocked
                                  ? () => GoRouter.of(context).push(
                                      Routes.shopSettings,
                                      extra: profileDetails,
                                    )
                                  : null,
                              child: isUnlocked ? _buildEditButton() : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                        Gap(12.h),
                        Row(
                          children: [
                            Flexible(
                              fit: FlexFit.tight,
                              flex: 1,
                              child: _buildInfoColumn(
                                context: context,
                                key: S.of(context).EstimatedDeliveryTime,
                                value:
                                    '$deliveryTimeText ${S.of(context).minutesUnit}',
                              ),
                            ),
                            Flexible(
                              fit: FlexFit.tight,
                              flex: 1,
                              child: _buildInfoColumn(
                                context: context,
                                key: S.of(context).deliveryCharge,
                                value: GlobalFunction.formatPrice(
                                  deliveryCharge,
                                  context,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Gap(16.h),
                        Row(
                          children: [
                            Flexible(
                              fit: FlexFit.tight,
                              flex: 1,
                              child: _buildInfoColumn(
                                context: context,
                                key: S.of(context).openingTime,
                                value: profileDetails.shop.openTime,
                                forceLtr: true,
                              ),
                            ),
                            Flexible(
                              fit: FlexFit.tight,
                              flex: 1,
                              child: _buildInfoColumn(
                                context: context,
                                key: S.of(context).closingTime,
                                value: profileDetails.shop.closeTime,
                                forceLtr: true,
                              ),
                            ),
                          ],
                        ),
                        Gap(16.h),
                        _buildInfoColumn(
                          context: context,
                          key: S.of(context).minOrderAmount,
                          value: GlobalFunction.formatPrice(
                            profileDetails.shop.minOrderAmount,
                            context,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PositionedDirectional(
                    end: -45,
                    top: -55,
                    child: GestureDetector(
                      onTap: isUnlocked
                          ? () => GoRouter.of(context).push(
                              Routes.shopSettings,
                              extra: profileDetails,
                            )
                          : null,
                      child: _buildCorner(context),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOwnerSettingsCard({
    required BuildContext context,
    required WidgetRef ref,
  }) {
    final pinState = ref.watch(ownerPinServiceProvider);
    final hasPin = pinState.value?.hasPin ?? false;
    final isUnlocked = pinState.value?.isUnlocked ?? false;
    final statusLoaded = pinState.value?.statusLoaded ?? false;

    return GestureDetector(
      onTap: () {
        if (hasPin && isUnlocked) {
          ref.read(ownerPinServiceProvider.notifier).lock();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(S.of(context).editLocked),
              backgroundColor: const Color(0xFFE74C3C),
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (hasPin || !statusLoaded) {
          _showVerifyPinDialog(context, ref);
        } else {
          _showSetPinDialog(context, ref);
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          border: Border.all(
            color: isUnlocked
                ? const Color(0xFF2ECC71)
                : colors(context).accentColor!,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            Icon(
              isUnlocked ? Icons.lock_open : Icons.lock,
              color: isUnlocked
                  ? const Color(0xFF2ECC71)
                  : AppStaticColor.primary,
              size: 24.r,
            ),
            Gap(6.w),
            Text(
              isUnlocked ? S.of(context).lockEdit : S.of(context).ownerSettings,
              style: AppTextStyle(context: context).text14B700,
            ),
            const Spacer(),
            if (hasPin && isUnlocked)
              Icon(
                Icons.check_circle,
                color: const Color(0xFF2ECC71),
                size: 20.r,
              )
            else
              SvgPicture.asset(Assets.svg.arrowRight),
          ],
        ),
      ),
    );
  }

  void _showVerifyPinDialog(BuildContext context, WidgetRef ref) {
    final pinController = TextEditingController();
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            S.of(ctx).enterPin,
            style: AppTextStyle(context: ctx).text16B700,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(S.of(ctx).enterPinDescription),
              Gap(16.h),
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 8),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••',
                  errorText: errorMsg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onChanged: (_) => setDialogState(() => errorMsg = null),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(ctx).cancel),
            ),
            TextButton(
              onPressed: () async {
                if (pinController.text.length != 4) {
                  setDialogState(() => errorMsg = S.of(ctx).pinMustBe4Digits);
                  return;
                }
                final result = await ref
                    .read(ownerPinServiceProvider.notifier)
                    .verifyPin(pinController.text);
                if (!ctx.mounted) return;
                if (result.status) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(S.of(context).editUnlocked),
                      backgroundColor: const Color(0xFF2ECC71),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } else {
                  setDialogState(() => errorMsg = result.message);
                }
              },
              child: Text(S.of(ctx).confirmPin),
            ),
          ],
        ),
      ),
    );
  }

  void _showSetPinDialog(BuildContext context, WidgetRef ref) {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            S.of(ctx).setPinFirstTime,
            style: AppTextStyle(context: ctx).text16B700,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(S.of(ctx).setPinFirstTimeDescription),
              Gap(16.h),
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 8),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
              Gap(12.h),
              TextField(
                controller: confirmController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 8),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••',
                  errorText: errorMsg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onChanged: (_) => setDialogState(() => errorMsg = null),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(ctx).cancel),
            ),
            TextButton(
              onPressed: () async {
                if (pinController.text.length != 4) {
                  setDialogState(() => errorMsg = S.of(ctx).pinMustBe4Digits);
                  return;
                }
                if (pinController.text != confirmController.text) {
                  setDialogState(() => errorMsg = S.of(ctx).pinMustBe4Digits);
                  return;
                }
                final result = await ref
                    .read(ownerPinServiceProvider.notifier)
                    .setPin(pin: pinController.text);
                if (!ctx.mounted) return;
                if (result.status) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(S.of(context).pinSetSuccess),
                      backgroundColor: const Color(0xFF2ECC71),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } else {
                  setDialogState(() => errorMsg = result.message);
                }
              },
              child: Text(S.of(ctx).confirmPin),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoliciesSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: colors(context).accentColor!, width: 2),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              child: Row(
                children: [
                  Icon(Icons.policy, color: AppStaticColor.primary, size: 24.r),
                  Gap(6.w),
                  Text(
                    S.of(context).policies,
                    style: AppTextStyle(context: context).text14B700,
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors(context).accentColor!),
            _buildPolicyLink(
              context,
              label: S.of(context).privacyPolicy,
              url: 'https://qwafily.com/privacy-policy',
            ),
            Divider(height: 1, color: colors(context).accentColor!.withValues(alpha: 0.3)),
            _buildPolicyLink(
              context,
              label: S.of(context).termsAndConditions,
              url: 'https://qwafily.com/terms-and-conditions',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicyLink(BuildContext context, {required String label, required String url}) {
    return InkWell(
      onTap: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTextStyle(context: context).text14B400)),
            Icon(Icons.open_in_new, size: 18.r, color: AppStaticColor.gray),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportSection(BuildContext context) {
    return GestureDetector(
      onTap: () => GoRouter.of(context).push(Routes.supportTicket),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          border: Border.all(color: colors(context).accentColor!, width: 2),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            Icon(Icons.confirmation_number, color: AppStaticColor.primary, size: 24.r),
            Gap(6.w),
            Text(S.of(context).supportTicket, style: AppTextStyle(context: context).text14B700),
            const Spacer(),
            SvgPicture.asset(Assets.svg.arrowRight),
          ],
        ),
      ),
    );
  }

  Widget _buildUrgentWhatsAppSection(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final uri = Uri.parse('https://wa.me/966535884908');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFF25D366).withValues(alpha: 0.08),
          border: Border.all(color: const Color(0xFF25D366), width: 2),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            Icon(Icons.chat_bubble, color: const Color(0xFF25D366), size: 24.r),
            Gap(6.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.of(context).urgentIssues,
                    style: AppTextStyle(context: context).text14B700.copyWith(
                      color: const Color(0xFF25D366),
                    ),
                  ),
                  Gap(2.h),
                  Text(
                    S.of(context).urgentIssuesDesc,
                    style: AppTextStyle(context: context).text14B400.copyWith(
                      color: AppStaticColor.gray,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.open_in_new, color: const Color(0xFF25D366), size: 20.r),
          ],
        ),
      ),
    );
  }

  Widget _buildCorner(BuildContext context) {
    return Container(
      width: 100.w,
      height: 100.h,
      decoration: BoxDecoration(
        border: Border.all(color: colors(context).accentColor!, width: 2),
        borderRadius: BorderRadius.circular(100),
      ),
    );
  }

  Widget _buildEditButton() {
    return SvgPicture.asset(
      Assets.svg.infoEdit,
      colorFilter: ColorFilter.mode(AppStaticColor.primary, BlendMode.srcIn),
    );
  }

  Widget _buildInfoColumn({
    required BuildContext context,
    required String key,
    required String value,
    bool forceLtr = false,
  }) {
    final textWidget = Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyle(context: context).text14B400,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          key,
          style: AppTextStyle(
            context: context,
          ).text14B400.copyWith(color: AppStaticColor.gray),
        ),
        Gap(6.h),
        forceLtr
            ? Directionality(
                textDirection: TextDirection.ltr,
                child: textWidget,
              )
            : textWidget,
      ],
    );
  }

  static final List<Map<String, String>> appLocales = [
    {'key': '🇸🇦 العربية', 'value': 'ar'},
    {'key': '🇺🇸 English', 'value': 'en'},
  ];
}
