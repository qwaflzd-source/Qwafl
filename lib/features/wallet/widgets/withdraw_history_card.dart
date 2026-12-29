import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/wallet/models/wallet_history.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class WithdrawHistoryCard extends StatelessWidget {
  final WalletHistory walletHistory;
  const WithdrawHistoryCard({super.key, required this.walletHistory});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        color: colors(context).containerColor,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                walletHistory.createdAt,
                style: AppTextStyle(
                  context: context,
                ).text12B700.copyWith(fontWeight: FontWeight.w500),
              ),
              Text(
                GlobalFunction.formatPrice(walletHistory.amount, context),
                style: AppTextStyle(context: context).text14B700,
              ),
            ],
          ),
          Gap(4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${S.of(context).billId}: ${walletHistory.billNo}',
                style: AppTextStyle(context: context).text12B700.copyWith(
                  fontWeight: FontWeight.w400,
                  color: AppStaticColor.gray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
