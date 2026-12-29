import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_model.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';

class ItemCard extends StatelessWidget {
  final Products product;
  const ItemCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Row(
        children: [
          Flexible(
            flex: 1,
            child: SizedBox(
              height: 48.h,
              width: 48.w,
              child: CachedNetworkImage(
                imageUrl: product.thumbnail,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Gap(12.w),
          Flexible(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle(
                    context: context,
                  ).text12B700.copyWith(fontWeight: FontWeight.w400),
                ),
                Gap(8.h),
                Row(
                  children: [
                    _buildPcsWidget(context),
                    if (product.color != null && product.color!.isNotEmpty) ...[
                      Gap(4.w),
                      _buildAttributeWidget(
                        context: context,
                        attribute:
                            product.color![0].toUpperCase() +
                            product.color!.substring(1),
                      ),
                    ],
                    if (product.size != null && product.size!.isNotEmpty) ...[
                      Gap(4.w),
                      _buildAttributeWidget(
                        context: context,
                        attribute: product.size?.toUpperCase(),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPcsWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4.dm),
        color: colors(context).dark,
      ),
      child: Text(
        '${product.quantity} ${S.of(context).pcs}',
        style: AppTextStyle(context: context).text12B700.copyWith(
          fontSize: 10.sp,
          color: colors(context).light,
        ),
      ),
    );
  }

  Widget _buildAttributeWidget({
    required BuildContext context,
    required String? attribute,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        border: Border.all(color: colors(context).dark!),
        borderRadius: BorderRadius.circular(4.dm),
      ),
      child: Text(
        attribute ?? '',
        style: AppTextStyle(
          context: context,
        ).text12B700.copyWith(fontSize: 10.sp),
      ),
    );
  }
}
