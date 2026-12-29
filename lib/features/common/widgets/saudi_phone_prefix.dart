import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_constants.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';

/// Fixed, non-editable Saudi Arabia (SA / +966) phone prefix badge.
class SaudiPhonePrefixWidget extends StatelessWidget {
  const SaudiPhonePrefixWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: colors(context).accentColor,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(
              color: AppStaticColor.gray.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🇸🇦', style: TextStyle(fontSize: 14.sp)),
              Gap(4.w),
              Text(
                '${AppConstants.defaultCountryCode} ${AppConstants.defaultPhoneCode}',
                style: AppTextStyle(context: context).text12B700.copyWith(
                  color: colors(context).textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Gap(2.w),
              Icon(
                Icons.lock_outline,
                size: 12.sp,
                color: AppStaticColor.gray,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
