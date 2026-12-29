import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_button.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/transparent_button.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';

class ConfirmationDialog extends StatelessWidget {
  final String? title;
  final VoidCallback? onTapConfirm;
  const ConfirmationDialog({super.key, this.title, this.onTapConfirm});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Container(
        padding: EdgeInsets.all(16.dm),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: colors(context).containerColor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title ?? S.of(context).areYouSureWantToDelete,
              textAlign: TextAlign.center,
              style: AppTextStyle(context: context).text16B700,
            ),
            Gap(20.h),
            Row(
              children: [
                Flexible(
                  flex: 1,
                  child: TransparentButton(
                    buttonName: S.of(context).no,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                Gap(12.w),
                Flexible(
                  flex: 1,
                  child: CustomButton(
                    color: AppStaticColor.red,
                    buttonName: S.of(context).yes,
                    onTap: onTapConfirm ?? () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
