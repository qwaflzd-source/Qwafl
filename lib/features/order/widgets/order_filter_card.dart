import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_status_model.dart';

class OrderFilterCard extends StatelessWidget {
  final OrderStatusModel statusModel;
  final bool isActive;
  final VoidCallback callback;

  const OrderFilterCard({
    super.key,
    required this.isActive,
    required this.callback,
    required this.statusModel,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color:
          isActive
              ? colors(context).primaryColor!.withValues(alpha: 0.08)
              : colors(context).containerColor,
      borderRadius: BorderRadius.circular(44.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(44.r),
        onTap: callback,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          constraints: BoxConstraints(minHeight: 38.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(44.r),
            border: Border.all(
              color:
                  isActive
                      ? colors(context).primaryColor!
                      : AppStaticColor.gray.withValues(alpha: 0.25),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '${statusModel.name} (${statusModel.value})',
            maxLines: 1,
            softWrap: false,
            style: AppTextStyle(context: context).text14B400.copyWith(
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color:
                  isActive
                      ? colors(context).primaryColor
                      : AppStaticColor.gray,
            ),
          ),
        ),
      ),
    );
  }
}
