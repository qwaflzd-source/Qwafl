import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:razin_commerce_seller_flutter/config/app_constants.dart';
import 'package:razin_commerce_seller_flutter/config/routes.dart';
import 'package:razin_commerce_seller_flutter/features/common/providers/common_provider.dart';
import 'package:razin_commerce_seller_flutter/features/common/screens/scaffold_with_nav_bar.dart';
import 'package:razin_commerce_seller_flutter/utils/api_client.dart';

class Splash extends ConsumerStatefulWidget {
  const Splash({super.key});

  @override
  ConsumerState<Splash> createState() => _SplashState();
}

class _SplashState extends ConsumerState<Splash> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) => _init());
    super.initState();
  }

  Future<void> _init() async {
    ref.read(commonServiceProvider.notifier).getMasterData().then((response) {
      if (response?.data.themeColors.primaryColor != null) {
        ref
            .read(hiveServiceProvider)
            .setPrimaryColor(color: response!.data.themeColors.primaryColor);
      }
    });
    final Box settingsBox = await Hive.openBox(AppConstants.appSettingsBox);
    var phone = await settingsBox.get(AppConstants.phone, defaultValue: '');

    if (phone is String && phone.isNotEmpty) {
      var isActive = await ref
          .read(commonServiceProvider.notifier)
          .checkUser(phone: phone);
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) context.go(isActive ? Routes.login : Routes.underReview);
    } else {
      await Future.delayed(const Duration(seconds: 3));
      String? token = await ref.read(hiveServiceProvider).getToken();
      ref.read(apiClientProvider).updateToken(token: token ?? '');
      if (token != null && token.isNotEmpty) {
        ref.read(selectedTabIndexProvider.notifier).state = 0;
        if (mounted) context.go(Routes.orders);
      } else {
        if (mounted) context.go(Routes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/png/splash_partner.png',
          width: 220.w,
          fit: BoxFit.contain,
        ).animate().fadeIn(duration: 400.ms),
      ),
    );
  }
}
