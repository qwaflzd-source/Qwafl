import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/routes.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/common/screens/scaffold_with_nav_bar.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_button.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/transparent_button.dart';
import 'package:razin_commerce_seller_flutter/features/delivery/providers/delivery_provider.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_filter_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/providers/order_provider.dart';
import 'package:razin_commerce_seller_flutter/features/order/screens/orders.dart';
import 'package:razin_commerce_seller_flutter/features/order/widgets/item_card.dart';
import 'package:razin_commerce_seller_flutter/features/order/widgets/order_status_widget.dart';
import 'package:razin_commerce_seller_flutter/features/order/widgets/pending_order_card.dart';
import 'package:razin_commerce_seller_flutter/gen/assets.gen.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:razin_commerce_seller_flutter/utils/api_client.dart';
import 'package:razin_commerce_seller_flutter/config/app_constants.dart';
import 'package:dio/dio.dart';


class OrderDetails extends ConsumerStatefulWidget {
  final int orderId;
  const OrderDetails(this.orderId, {super.key});

  @override
  ConsumerState<OrderDetails> createState() => _OrderDetailsState();
}

class _OrderDetailsState extends ConsumerState<OrderDetails> {
  bool _startingDelivery = false;

  static const Set<String> _processingStatuses = {
    'confirm',
    'confirmed',
    'processing',
    'preparing',
  };

  Future<void> _handleStartDelivery(Order order) async {
    if (_startingDelivery) return;
    setState(() {
      _startingDelivery = true;
    });

    final result = await ref
        .read(deliveryOrdersProvider.notifier)
        .startDeliveryForOrder(order);

    if (!mounted) return;

    setState(() {
      _startingDelivery = false;
    });

    if (result.hasConflict) {
      GlobalFunction.showCustomSnackbar(
        message: S.of(context).activeDeliveryConflictMessage,
        isSuccess: false,
      );
      return;
    }

    if (!result.success) {
      GlobalFunction.showCustomSnackbar(
        message: result.message,
        isSuccess: false,
      );
      return;
    }

    // Refresh orders list in background so it leaves "قيد التجهيز"
    ref.read(orderServiceProvider.notifier).getOrders(
          filter: OrderFilterModel(
            page: 1,
            perPage: 20,
            status: ref.read(selectedOrderStatusProvider),
          ),
        );
    ref.invalidate(orderDetailsServiceProvider(widget.orderId));

    // Switch bottom navigation to Delivery tab and open independent DeliveryScreen directly
    ref.read(selectedTabIndexProvider.notifier).state = 1;
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    }
    router.go(Routes.delivery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).orderDetails),
        actions: [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16.w),
            child: ref
                .watch(orderDetailsServiceProvider(widget.orderId))
                .whenOrNull(
                  data: (data) =>
                      OrderStatusWidget(orderStatus: data.orderStatus),
                  error: (error, stackTrace) => Text(error.toString()),
                ),
          ),
        ],
      ),
      bottomNavigationBar: ref
          .watch(orderDetailsServiceProvider(widget.orderId))
          .whenOrNull(
            data: (data) {
              final normalized = data.orderStatus.toLowerCase().trim();
              if (normalized == 'pending') {
                return _buildBottomNavigationBar();
              }
              if (_processingStatuses.contains(normalized)) {
                return _buildStartDeliveryBottomBar(data);
              }
              return null;
            },
          ),
      body: ref
          .watch(orderDetailsServiceProvider(widget.orderId))
          .when(
            data: (orderDetails) => SingleChildScrollView(
              padding: EdgeInsets.only(top: 12.h, bottom: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildOrderItemsWidget(order: orderDetails),
                  Gap(14.h),
                  _buildOrderSummaryWidget(order: orderDetails),
                  Gap(8.h),
                  _buildShippingInfoWidget(order: orderDetails),
                  Gap(14.h),
                  _buildReportButton(order: orderDetails),
                ],
              ),
            ),
            error: (error, stackTrace) => Center(child: Text(error.toString())),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
    );
  }

  Widget _buildOrderItemsWidget({required Order order}) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.only(top: 12.h),
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        color: colors(context).containerColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        shadows: const [
          BoxShadow(
            color: Color(0x1E000000),
            blurRadius: 4,
            offset: Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Text(
              '${S.of(context).orderItems} (${order.products.length})',
              style: AppTextStyle(
                context: context,
              ).text14B400.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Gap(12.h),
          ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: order.products.length,
            itemBuilder:
                (context, index) => ItemCard(product: order.products[index]),
            separatorBuilder:
                (context, index) => Divider(
                  thickness: 2,
                  indent: 16,
                  endIndent: 16,
                  color: colors(context).accentColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryWidget({required Order order}) {
    return Container(
      width: double.infinity,
      color: colors(context).containerColor,
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          RichText(
            text: TextSpan(
              text: '${S.of(context).orderId} ',
              style: AppTextStyle(context: context).text24B700.copyWith(
                color: colors(context).primaryColor,
                fontWeight: FontWeight.w500,
              ),
              children: [
                TextSpan(
                  text: order.orderCode,
                  style: AppTextStyle(context: context).text24B700.copyWith(
                    color: colors(context).primaryColor,
                  ),
                ),
              ],
            ),
          ),
          Gap(16.h),
          _buildInfo(order: order),
        ],
      ),
    );
  }

  Widget _buildInfo({required Order order}) {
    return Container(
      padding: EdgeInsets.all(12.dm),
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: ShapeDecoration(
        color: colors(context).accentColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.dm),
        ),
      ),
      child: Column(
        children: [
          _buildInfoRowWidget(
            key: S.of(context).orderPlaced,
            value: GlobalFunction.formatOrderDateTime(order, context),
          ),
          Gap(12.h),
          _buildInfoRowWidget(
            key: S.of(context).orderAmount,
            value: GlobalFunction.formatPrice(order.amount, context),
          ),
          if (order.deliveryCharge > 0) ...[
            Gap(12.h),
            _buildInfoRowWidget(
              key: S.of(context).deliveryCharge,
              value: GlobalFunction.formatPrice(order.deliveryCharge, context),
            ),
          ],
          Gap(12.h),
          _buildInfoRowWidget(
            key: S.of(context).paymentMethod,
            value: GlobalFunction.getLocalizedPaymentMethod(
              order.paymentMethod,
              context,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRowWidget({required String key, required String value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          key,
          style: AppTextStyle(
            context: context,
          ).text16B400.copyWith(color: AppStaticColor.gray),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyle(context: context).text16B700,
          ),
        ),
      ],
    );
  }

  Widget _buildShippingInfoWidget({required Order order}) {
    final hasRider = order.rider != null;
    final hasPickup =
        order.pickupDate != null &&
        order.pickupDate!.trim().isNotEmpty &&
        order.pickupDate != 'null';
    final hasDeliveryDate =
        order.deliveryDate != null &&
        order.deliveryDate!.trim().isNotEmpty &&
        order.deliveryDate != 'null';

    return Container(
      width: double.infinity,
      color: colors(context).containerColor,
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${S.of(context).shippingInfo}:',
            style: AppTextStyle(
              context: context,
            ).text14B400.copyWith(fontWeight: FontWeight.w700),
          ),
          Gap(8.h),
          _buildShippingInfoCardWidget(order: order),
          if (hasRider || hasPickup || hasDeliveryDate) ...[
            Gap(12.h),
            _buildActualDeliveryMetaWidget(
              order: order,
              hasPickup: hasPickup,
              hasDeliveryDate: hasDeliveryDate,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildShippingInfoCardWidget({required Order order}) {
    final cleanedAddr = GlobalFunction.cleanAddress(
      order.user.address,
      ctx: context,
    );
    final displayPhone = GlobalFunction.formatSaudiDisplayPhone(
      order.user.phone,
    );

    return Container(
      padding: EdgeInsets.all(10.dm),
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          side: BorderSide(width: 1, color: colors(context).accentColor!),
          borderRadius: BorderRadius.circular(8.dm),
        ),
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              radius: 18.sp,
              backgroundImage:
                  order.user.profilePhoto.isNotEmpty
                      ? CachedNetworkImageProvider(order.user.profilePhoto)
                      : null,
              child:
                  order.user.profilePhoto.isEmpty
                      ? Icon(Icons.person, size: 18.sp)
                      : null,
            ),
            title: Text(
              order.user.name,
              style: AppTextStyle(context: context).text12B700,
            ),
            subtitle: Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  displayPhone,
                  style: AppTextStyle(context: context).text12B700.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors(context).primaryColor,
                  ),
                ),
              ),
            ),
          ),
          if (cleanedAddr.isNotEmpty) ...[
            Divider(
              height: 0,
              color: colors(context).accentColor,
              thickness: 2,
            ),
            Gap(8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset(Assets.svg.location),
                Gap(8.w),
                Expanded(
                  child: Text(
                    cleanedAddr,
                    style: AppTextStyle(context: context).text14B400,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActualDeliveryMetaWidget({
    required Order order,
    required bool hasPickup,
    required bool hasDeliveryDate,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: colors(context).accentColor,
        borderRadius: BorderRadius.circular(8.dm),
        border: Border.all(color: AppStaticColor.gray.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasPickup || hasDeliveryDate)
            Row(
              children: [
                if (hasPickup)
                  Expanded(
                    child: _dateColumn(
                      title: S.of(context).pickedUp,
                      date: order.pickupDate!,
                    ),
                  ),
                if (hasDeliveryDate)
                  Expanded(
                    child: _dateColumn(
                      title: S.of(context).deliveredDateLabel,
                      date: order.deliveryDate!,
                    ),
                  ),
              ],
            ),
          if (order.rider != null) ...[
            if (hasPickup || hasDeliveryDate) ...[
              Gap(8.h),
              _buildDotDividerWidget(),
              Gap(8.h),
            ],
            Row(
              children: [
                SvgPicture.asset(
                  Assets.svg.bike,
                  height: 18.h,
                  width: 18.w,
                  colorFilter: const ColorFilter.mode(
                    AppStaticColor.gray,
                    BlendMode.srcIn,
                  ),
                ),
                Gap(5.w),
                Text(S.of(context).assignForDelivery),
              ],
            ),
            Gap(5.h),
            _buildRiderCard(rider: order.rider!),
          ],
        ],
      ),
    );
  }

  Widget _buildDotDividerWidget() {
    return Row(
      children: List.generate(
        150 ~/ 2,
        (index) => Expanded(
          child: Container(
            color:
                index % 2 == 0
                    ? AppStaticColor.lightGray.withValues(alpha: 0.5)
                    : colors(context).containerColor,
            height: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildRiderCard({required Rider rider}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(
        color: colors(context).containerColor,
        borderRadius: BorderRadius.circular(8.dm),
      ),
      child: ListTile(
        visualDensity: VisualDensity.compact,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.sp),
        ),
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          radius: 18.sp,
          backgroundImage:
              rider.profilePhoto.isNotEmpty
                  ? CachedNetworkImageProvider(rider.profilePhoto)
                  : null,
        ),
        title: Text(
          rider.name,
          style: AppTextStyle(
            context: context,
          ).text14B400.copyWith(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          rider.assignedAt,
          style: AppTextStyle(
            context: context,
          ).text12B700.copyWith(fontWeight: FontWeight.w400, fontSize: 10.sp),
        ),
        trailing: GestureDetector(
          onTap: () {
            if (rider.phone.trim().isNotEmpty) {
              launchUrl(
                Uri(
                  scheme: 'tel',
                  path: GlobalFunction.formatSaudiDisplayPhone(rider.phone),
                ),
              );
            }
          },
          child: CircleAvatar(
            radius: 20.r,
            backgroundColor: colors(context).accentColor,
            child: SvgPicture.asset(
              Assets.svg.call,
              colorFilter: const ColorFilter.mode(
                AppStaticColor.gray,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateColumn({required String title, required String date}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyle(
            context: context,
          ).text12B700.copyWith(fontSize: 12.sp, color: AppStaticColor.gray),
        ),
        Gap(4.h),
        Row(
          children: [
            const Icon(Icons.calendar_month_rounded, size: 16),
            Gap(6.w),
            Flexible(
              child: Text(
                date,
                style: AppTextStyle(context: context).text14B700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return Consumer(
      builder: (context, ref, _) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          color: colors(context).containerColor,
          height: 86.h,
          child:
              ref.watch(orderStatusProvider)
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                      children: [
                        Flexible(
                          flex: 1,
                          child: TransparentButton(
                            textColor: AppStaticColor.red,
                            color: colors(context).containerColor,
                            borderColor: AppStaticColor.red,
                            buttonName: S.of(context).cancel,
                            onTap: () {
                              ref
                                  .read(orderStatusProvider.notifier)
                                  .updateOrderStatus(
                                    orderId: widget.orderId,
                                    status: Status.cancel.name,
                                  )
                                  .then((_) {
                                    ref.invalidate(
                                      orderDetailsServiceProvider(
                                        widget.orderId,
                                      ),
                                    );
                                  });
                            },
                          ),
                        ),
                        Gap(12.w),
                        Flexible(
                          flex: 1,
                          child: CustomButton(
                            buttonName: S.of(context).confirm,
                            onTap: () {
                              ref
                                  .read(orderStatusProvider.notifier)
                                  .updateOrderStatus(
                                    orderId: widget.orderId,
                                    status: Status.confirm.name,
                                  )
                                  .then((_) {
                                    ref.invalidate(
                                      orderDetailsServiceProvider(
                                        widget.orderId,
                                      ),
                                    );
                                    ref
                                        .read(orderServiceProvider.notifier)
                                        .getOrders(
                                          filter: OrderFilterModel(
                                            page: 1,
                                            perPage: 20,
                                            status: ref.read(
                                              selectedOrderStatusProvider,
                                            ),
                                          ),
                                        );
                                  });
                            },
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }

  Widget _buildStartDeliveryBottomBar(Order order) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      color: colors(context).containerColor,
      height: 82.h,
      child: _startingDelivery
          ? const Center(child: CircularProgressIndicator())
          : SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors(context).primaryColor,
                  foregroundColor: AppStaticColor.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                onPressed: () => _handleStartDelivery(order),
                icon: Icon(Icons.delivery_dining, size: 22.sp),
                label: Text(
                  S.of(context).startDeliveryAction,
                  style: AppTextStyle(context: context).text16B700.copyWith(
                    color: AppStaticColor.white,
                  ),
                ),
              ),
            ),
    );
  }
  Widget _buildReportButton({required Order order}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: OutlinedButton.icon(
        onPressed: () => _showReportBottomSheet(order),
        icon: const Icon(Icons.flag_outlined, size: 18),
        label: Text(S.of(context).reportOrder),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
          padding: EdgeInsets.symmetric(vertical: 12.h),
        ),
      ),
    );
  }

  void _showReportBottomSheet(Order order) {
    final reasonController = TextEditingController();
    String selectedReason = '';
    bool isSending = false;

    final reasons = {
      'fake_order': S.of(context).fakeOrder,
      'no_answer': S.of(context).noAnswer,
      'refused_delivery': S.of(context).refusedDelivery,
      'wrong_price': S.of(context).wrongPrice,
      'bad_behavior': S.of(context).badBehavior,
      'other': S.of(context).otherReason,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 16, right: 16, top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(S.of(ctx).reportOrder,
                  style: AppTextStyle(context: ctx).text16B700),
              Gap(16.h),
              DropdownButtonFormField<String>(
                value: selectedReason.isEmpty ? null : selectedReason,
                decoration: InputDecoration(
                  labelText: S.of(ctx).reportReason,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: reasons.entries.map((e) =>
                    DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (v) => setModalState(() => selectedReason = v ?? ''),
              ),
              Gap(12.h),
              TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: S.of(ctx).optionalDetails,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              Gap(16.h),
              Row(children: [
                Expanded(child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(S.of(ctx).cancel),
                )),
                Gap(12.w),
                Expanded(child: ElevatedButton(
                  onPressed: isSending ? null : () async {
                    if (selectedReason.isEmpty) return;
                    setModalState(() => isSending = true);
                    try {
                      final api = ApiClient();
                      await api.post(AppConstants.reports, data: {
                        'order_id': order.id,
                        'reported_type': 'customer',
                        'reported_id': order.user.id,
                        'reason': selectedReason,
                        'details': reasonController.text,
                      });
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      GlobalFunction.showCustomSnackbar(
                        message: S.of(context).reportSent, isSuccess: true);
                    } catch (e) {
                      setModalState(() => isSending = false);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: isSending
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(S.of(ctx).sendReport),
                )),
              ]),
              Gap(16.h),
            ],
          ),
        ),
      ),
    );
  }
}
