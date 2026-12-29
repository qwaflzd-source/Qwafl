import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/gen/assets.gen.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';

class UnderReview extends StatelessWidget {
  const UnderReview({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors(context).light,
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                S.of(context).registrationDone,
                style: AppTextStyle(
                  context: context,
                ).text16B700.copyWith(color: AppStaticColor.green),
              ),
              Gap(8.h),
              Text(
                S.of(context).profileUnderReview,
                textAlign: TextAlign.center,
                style: AppTextStyle(context: context).text24B700,
              ),
              Gap(16.h),
              Assets.png.underReview.image(width: 240.w),
              Gap(16.h),
              Text(
                S.of(context).profileUnderReviewDesc,
                textAlign: TextAlign.center,
                style: AppTextStyle(
                  context: context,
                ).text14B400.copyWith(color: AppStaticColor.gray),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
