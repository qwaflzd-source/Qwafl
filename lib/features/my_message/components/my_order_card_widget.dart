import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/features/my_message/model/order_model.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class MyOrderCard extends StatelessWidget {
  final OrderModel order;
  const MyOrderCard({super.key, required this.order});

  String _formatDateWithTime(BuildContext context, String raw) {
    final locale = GlobalFunction.currentLocaleCode(context);
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) {
      final dt = parsed.toLocal();
      final d = DateFormat('yyyy/MM/dd', 'en').format(dt);
      final t = DateFormat('hh:mm a', locale == 'ar' ? 'ar' : 'en').format(dt);
      return '$d - $t';
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 3.h),
      child: Material(
        color: GlobalFunction.getContainerColor(),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 20.h),
          margin: EdgeInsets.only(top: 3.h),
          width: double.infinity,
          child: Column(
            children: [
              _buildRowWidget(
                context: context,
                key: S.of(context).orderId,
                value: order.orderCode,
              ),
              Gap(14.h),
              _buildRowWidget(
                context: context,
                key: S.of(context).date,
                value: _formatDateWithTime(context, order.createdAt),
              ),
              Gap(14.h),
              _buildRowWidget(
                context: context,
                key: S.of(context).amount,
                value: order.amount,
                isAmount: true,
              ),
              Gap(14.h),
              _buildRowWidget(
                context: context,
                key: S.of(context).status,
                value: order.orderStatus.toLowerCase(),
                isOrderStatus: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRowWidget({
    required BuildContext context,
    required String key,
    required dynamic value,
    bool isAmount = false,
    bool isOrderStatus = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(key, style: AppTextStyle(context: context).text14B400),
        if (isOrderStatus) ...[
          GlobalFunction.getStatusWidget(
            context: context,
            status: value.toString(),
          ),
        ] else ...[
          Consumer(
            builder: (context, ref, _) {
              return Text(
                isAmount
                    ? GlobalFunction.price(ref: ref, price: value.toString())
                    : value.toString(),
                style: AppTextStyle(context: context).text14B400,
              );
            },
          ),
        ],
      ],
    );
  }
}
