import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_model.dart';
import 'package:razin_commerce_seller_flutter/gen/assets.gen.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class OrderCard extends StatefulWidget {
  final Order order;
  final VoidCallback callback;
  const OrderCard({super.key, required this.callback, required this.order});

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(8.dm),
      color: colors(context).containerColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(8.dm),
        onTap: widget.callback,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.dm),
            color: colors(context).containerColor,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderWidget(context),
              Gap(8.h),
              _buildAddressRow(context),
              Gap(10.h),
              _buildBottomWidget(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.dm),
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 13.sp,
                  color: AppStaticColor.gray,
                ),
                Gap(4.w),
                Flexible(
                  child: Text(
                    GlobalFunction.formatOrderDateTime(widget.order, context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle(
                      context: context,
                    ).text14B400.copyWith(fontSize: 11.sp),
                  ),
                ),
              ],
            ),
          ),
          Gap(6.w),
          Text(
            GlobalFunction.formatPrice(widget.order.amount, context),
            style: AppTextStyle(context: context).text12B700.copyWith(
              color: colors(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressRow(BuildContext context) {
    final cleaned = GlobalFunction.cleanAddress(
      widget.order.user.address,
      ctx: context,
    );
    if (cleaned.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        Icon(Icons.location_on, size: 14.sp, color: const Color(0xffFF2424)),
        Gap(4.w),
        Expanded(
          child: Text(
            cleaned,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle(
              context: context,
            ).text14B400.copyWith(fontSize: 11.sp),
          ),
        ),
        Icon(
          Icons.arrow_forward_ios,
          size: 12.sp,
          color: AppStaticColor.gray,
        ),
      ],
    );
  }

  Widget _buildBottomWidget(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          widget.order.orderCode,
          style: AppTextStyle(
            context: context,
          ).text14B400.copyWith(fontWeight: FontWeight.w700),
        ),
        Container(height: 10.h, width: 2, color: AppStaticColor.secondary),
        Flexible(
          flex: 2,
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: colors(context).accentColor,
                child: SvgPicture.asset(Assets.svg.bike, width: 16.r),
              ),
              Gap(8.w),
              Expanded(
                child: Text(
                  widget.order.user.name,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle(
                    context: context,
                  ).text14B400.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        Flexible(flex: 1, child: _statusCard(context)),
      ],
    );
  }

  Widget _statusCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: GlobalFunction.getOrderStatsusColor(widget.order.orderStatus),
        borderRadius: BorderRadius.circular(6.dm),
      ),
      child: Text(
        GlobalFunction.getLocalizedOrderStatus(
          widget.order.orderStatus,
          context,
        ),
        maxLines: 1,
        style: AppTextStyle(context: context).text12B700.copyWith(
          fontWeight: FontWeight.w500,
          color: AppStaticColor.white,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
