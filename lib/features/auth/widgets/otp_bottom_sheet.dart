import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/auth/providers/auth_provider.dart';
import 'package:razin_commerce_seller_flutter/features/auth/screens/registration.dart';
import 'package:razin_commerce_seller_flutter/features/auth/screens/shop_owner_widget.dart';
import 'package:razin_commerce_seller_flutter/features/auth/widgets/pin_put.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_button.dart';
import 'package:razin_commerce_seller_flutter/gen/assets.gen.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/context_less_navigation.dart';

class ConfirmOTPBottomSheet extends ConsumerStatefulWidget {
  final TabController tabController;
  final String otp;
  const ConfirmOTPBottomSheet({
    super.key,
    required this.tabController,
    required this.otp,
  });

  @override
  ConsumerState<ConfirmOTPBottomSheet> createState() =>
      _ConfirmOTPBottomSheetState();
}

class _ConfirmOTPBottomSheetState extends ConsumerState<ConfirmOTPBottomSheet> {
  late TextEditingController _otpController;

  Timer? timer;
  int start = 60;
  bool isComplete = false;

  @override
  void initState() {
    final trimmedOtp = widget.otp.trim();
    final safeInitialOtp =
        RegExp(r'^\d{4}$').hasMatch(trimmedOtp) ? trimmedOtp : '';
    _otpController = TextEditingController(text: safeInitialOtp);
    startTimer();
    super.initState();
  }

  void startTimer() {
    const oneSec = Duration(seconds: 1);
    timer = Timer.periodic(oneSec, (timer) {
      if (start == 0) {
        timer.cancel();
      } else {
        setState(() {
          start--;
        });
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return Container(
          decoration: BoxDecoration(
            color: colors(context).light,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16.dm),
              topRight: Radius.circular(16.dm),
            ),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 30.h,
          ).copyWith(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  S.of(context).enterOpt,
                  style: AppTextStyle(context: context).text24B700,
                ),
                Gap(16.h),
                Column(
                  children: [
                    Text(
                      S.of(context).weSentOtp,
                      textAlign: TextAlign.center,
                      style: AppTextStyle(context: context).text16B400,
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          ref.read(emailController).text,
                          style: AppTextStyle(context: context).text16B400,
                        ),
                        Gap(5.w),
                        GestureDetector(
                          onTap: () => context.nav.pop(),
                          child: SvgPicture.asset(Assets.svg.edit),
                        ),
                      ],
                    ),
                  ],
                ),
                Gap(20.h),
                PinPutWidget(
                  onChanged: (v) {},
                  onCompleted: (v) {},
                  validator: FormBuilderValidators.required(
                    errorText: S.of(context).pleaseEnterOtp,
                  ),
                  pinCodeController: _otpController,
                ),
                Gap(24.h),
                ref.watch(authServiceProvider)
                    ? const Center(child: CircularProgressIndicator())
                    : CustomButton(
                      buttonName: S.of(context).confirmOtp,
                      onTap: () {
                        ref
                            .read(authServiceProvider.notifier)
                            .verifyOTP(
                              email: ref.read(emailController).text,
                              otp: _otpController.text,
                            )
                            .then((response) {
                              if (response.status) {
                                widget.tabController.animateTo(1);
                                ref.read(isEmailVerified.notifier).state = true;
                                navigationPop();
                              }
                            });
                      },
                    ),
                Gap(20.h),
                Text(
                  "${S.of(context).resendCode} 00:${start.toString().padLeft(2, "0")} ${S.of(context).sec}",
                  style: AppTextStyle(context: context).text16B400,
                ),
                if (start == 0)
                  GestureDetector(
                    onTap: () async {
                      await ref
                          .read(authServiceProvider.notifier)
                          .sendOTP(
                            email: ref.read(emailController).text,
                            isForgotPassword: false,
                          );
                      start = 60;
                      startTimer();
                    },
                    child: Text(
                      S.of(context).resend,
                      style: AppTextStyle(context: context).text14B400.copyWith(
                        color: colors(context).primaryColor,
                      ),
                    ),
                  ),
                Gap(16.h),
              ],
            ),
          ),
        );
      },
    );
  }

  navigationPop() => context.nav.pop();
}
