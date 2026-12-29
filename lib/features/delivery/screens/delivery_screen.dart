import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_constants.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/routes.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/common/providers/common_provider.dart';
import 'package:razin_commerce_seller_flutter/features/delivery/providers/delivery_provider.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_filter_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/providers/order_provider.dart';
import 'package:razin_commerce_seller_flutter/features/order/screens/orders.dart';
import 'package:razin_commerce_seller_flutter/features/order/widgets/item_card.dart';
import 'package:razin_commerce_seller_flutter/features/order/widgets/order_status_widget.dart';
import 'package:razin_commerce_seller_flutter/features/profile/providers/profile_provider.dart';
import 'package:razin_commerce_seller_flutter/gen/assets.gen.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';
import 'package:url_launcher/url_launcher.dart';

class DeliveryScreen extends ConsumerStatefulWidget {
  const DeliveryScreen({super.key});

  @override
  ConsumerState<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends ConsumerState<DeliveryScreen> {
  final MapController _mapController = MapController();
  bool _isCompleting = false;

  static const LatLng _defaultSaudiCenter = LatLng(24.7136, 46.6753);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(deliveryOrdersProvider.notifier).fetchDeliveryOrders(
            showLoading: false,
          );
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  String _resolveCustomerPhone(Order order) {
    final userPhone = order.user.phone.trim();
    if (userPhone.isNotEmpty && userPhone != 'null') return userPhone;
    final addrPhone = (order.user.address.phone ?? '').trim();
    if (addrPhone.isNotEmpty && addrPhone != 'null') return addrPhone;
    return '';
  }

  LatLng? _extractExactCoordinates(Address address) {
    final rawLat = (address.latitude ?? '').trim();
    final rawLng = (address.longitude ?? '').trim();
    if (rawLat.isEmpty ||
        rawLng.isEmpty ||
        rawLat == 'null' ||
        rawLng == 'null') {
      return null;
    }

    final lat = double.tryParse(rawLat);
    final lng = double.tryParse(rawLng);
    if (lat == null || lng == null) return null;
    if (lat.abs() < 0.0001 && lng.abs() < 0.0001) return null;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;

    return LatLng(lat, lng);
  }

  Future<void> _callCustomer(String rawPhone) async {
    if (rawPhone.isEmpty) {
      GlobalFunction.showCustomSnackbar(
        message: S.of(context).phoneNotAvailable,
        isSuccess: false,
      );
      return;
    }
    final formatted = GlobalFunction.formatSaudiDisplayPhone(rawPhone);
    final uri = Uri(scheme: 'tel', path: formatted);
    try {
      final launched = await launchUrl(uri);
      if (!launched && mounted) {
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).couldNotLaunchAction,
          isSuccess: false,
        );
      }
    } catch (_) {
      if (mounted) {
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).couldNotLaunchAction,
          isSuccess: false,
        );
      }
    }
  }

  Future<void> _openWhatsApp(String rawPhone) async {
    final waPhone = GlobalFunction.normalizeSaudiPhoneForWhatsApp(rawPhone);
    if (waPhone.isEmpty) {
      GlobalFunction.showCustomSnackbar(
        message: S.of(context).phoneNotAvailable,
        isSuccess: false,
      );
      return;
    }
    final uri = Uri.parse('https://wa.me/$waPhone');
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).couldNotLaunchAction,
          isSuccess: false,
        );
      }
    } catch (_) {
      if (mounted) {
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).couldNotLaunchAction,
          isSuccess: false,
        );
      }
    }
  }

  Future<void> _openNavigationInMaps(Address address) async {
    final coords = _extractExactCoordinates(address);
    Uri? targetUri;

    if (coords != null) {
      final latStr = coords.latitude.toStringAsFixed(7);
      final lngStr = coords.longitude.toStringAsFixed(7);
      targetUri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$latStr,$lngStr',
      );
    } else {
      final textAddress = GlobalFunction.cleanAddress(address, ctx: context);
      if (textAddress.isNotEmpty) {
        targetUri = Uri.parse(
          'https://www.google.com/maps/dir/?api=1&destination=${Uri.encodeComponent(textAddress)}',
        );
      }
    }

    if (targetUri == null) {
      GlobalFunction.showCustomSnackbar(
        message: S.of(context).locationNotAvailable,
        isSuccess: false,
      );
      return;
    }

    try {
      final launched = await launchUrl(
        targetUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).locationNotAvailable,
          isSuccess: false,
        );
      }
    } catch (_) {
      if (mounted) {
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).locationNotAvailable,
          isSuccess: false,
        );
      }
    }
  }

  Future<void> _markAsDelivered(Order order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          S.of(ctx).markAsDelivered,
          style: AppTextStyle(context: ctx).text16B700,
        ),
        content: Text(S.of(ctx).confirmMarkDelivered),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(S.of(ctx).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(S.of(ctx).confirm),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isCompleting = true;
    });

    final response = await ref
        .read(orderStatusProvider.notifier)
        .updateOrderStatus(orderId: order.id, status: 'delivered');

    if (!mounted) return;

    setState(() {
      _isCompleting = false;
    });

    GlobalFunction.showCustomSnackbar(
      message:
          response.status
              ? S.of(context).orderDeliveredSuccess
              : response.message,
      isSuccess: response.status,
    );

    if (response.status) {
      await ref.read(deliveryOrdersProvider.notifier).clearActiveDelivery();
      ref.read(orderServiceProvider.notifier).getOrders(
            filter: OrderFilterModel(
              page: 1,
              perPage: 20,
              status: ref.read(selectedOrderStatusProvider),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeOrderState = ref.watch(deliveryOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(S.of(context).delivery),
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(deliveryOrdersProvider.notifier).fetchDeliveryOrders(),
            icon: const Icon(Icons.refresh),
          ),
          Gap(8.w),
        ],
      ),
      body: activeOrderState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Text(err.toString(), textAlign: TextAlign.center),
          ),
        ),
        data: (order) {
          if (order == null) {
            return RefreshIndicator(
              onRefresh: () => ref
                  .read(deliveryOrdersProvider.notifier)
                  .fetchDeliveryOrders(showLoading: false),
              child: ListView(
                children: [
                  SizedBox(height: 220.h),
                  Icon(
                    Icons.delivery_dining_outlined,
                    size: 64.sp,
                    color: AppStaticColor.gray.withValues(alpha: 0.5),
                  ),
                  Gap(12.h),
                  Center(
                    child: Text(
                      S.of(context).noDeliveryOrders,
                      style: AppTextStyle(
                        context: context,
                      ).text16B400.copyWith(color: AppStaticColor.gray),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref
                .read(deliveryOrdersProvider.notifier)
                .fetchDeliveryOrders(showLoading: false),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: _buildSingleOrderDeliveryContent(context, order),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSingleOrderDeliveryContent(BuildContext context, Order order) {
    final customerPhone = _resolveCustomerPhone(order);
    final hasPhone = customerPhone.isNotEmpty;
    final customerName = order.user.name.trim().isNotEmpty
        ? order.user.name.trim()
        : (order.user.address.name ?? '').trim();
    final cleanedAddress = GlobalFunction.cleanAddress(
      order.user.address,
      ctx: context,
    );
    final exactPoint = _extractExactCoordinates(order.user.address);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Embedded OpenStreetMap Card
        _buildOpenStreetMapCard(context, order, exactPoint),
        Gap(12.h),

        // 2. Customer & Order Details Card
        Material(
          color: colors(context).containerColor,
          borderRadius: BorderRadius.circular(14.r),
          elevation: 1,
          child: Padding(
            padding: EdgeInsets.all(14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order Header + Status + View Details
                InkWell(
                  borderRadius: BorderRadius.circular(8.r),
                  onTap: () => GoRouter.of(context).push(
                    Routes.orderDetails,
                    extra: order.id,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.orderCode,
                              style: AppTextStyle(context: context).text16B700
                                  .copyWith(color: colors(context).primaryColor),
                            ),
                            Gap(2.h),
                            Text(
                              GlobalFunction.formatOrderDateTime(
                                order,
                                context,
                              ),
                              style: AppTextStyle(context: context).text12B700
                                  .copyWith(
                                    fontWeight: FontWeight.w400,
                                    color: AppStaticColor.gray,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      OrderStatusWidget(orderStatus: order.orderStatus),
                    ],
                  ),
                ),
                Gap(12.h),
                Divider(height: 1, color: colors(context).accentColor),
                Gap(12.h),

                // Customer Name & Phone
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18.r,
                      backgroundColor: colors(context).accentColor,
                      child: Icon(
                        Icons.person_outline,
                        size: 20.sp,
                        color: colors(context).primaryColor,
                      ),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customerName,
                            style: AppTextStyle(context: context).text14B700,
                          ),
                          if (hasPhone) ...[
                            Gap(2.h),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                GlobalFunction.formatSaudiDisplayPhone(
                                  customerPhone,
                                ),
                                style: AppTextStyle(context: context).text12B700
                                    .copyWith(
                                      color: colors(context).primaryColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),

                if (cleanedAddress.isNotEmpty) ...[
                  Gap(10.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SvgPicture.asset(
                        Assets.svg.location,
                        width: 18.w,
                        height: 18.h,
                      ),
                      Gap(8.w),
                      Expanded(
                        child: Text(
                          cleanedAddress,
                          style: AppTextStyle(context: context).text14B400,
                        ),
                      ),
                    ],
                  ),
                ],

                Gap(12.h),
                // Expected Delivery Clock Range Card
                ValueListenableBuilder(
                  valueListenable:
                      Hive.box(AppConstants.appSettingsBox).listenable(),
                  builder: (context, _, __) {
                    final profileDetails =
                        ref.watch(profileDetailsServiceProvider).valueOrNull;
                    final serverEstimated =
                        profileDetails?.shop.estimatedDeliveryTime ??
                        order.estimatedDeliveryDate;
                    final (minMins, maxMins) = ref
                        .read(hiveServiceProvider)
                        .getDeliveryMinutesRange(
                          serverEstimatedText: serverEstimated,
                        );
                    final expectedRangeStr =
                        GlobalFunction.formatExpectedDeliveryClockRange(
                          order: order,
                          minMinutes: minMins,
                          maxMinutes: maxMins,
                          ctx: context,
                        );

                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: colors(
                          context,
                        ).primaryColor!.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: colors(
                            context,
                          ).primaryColor!.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time_filled_rounded,
                            size: 22.sp,
                            color: colors(context).primaryColor,
                          ),
                          Gap(10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  S.of(context).expectedDeliveryClockLabel,
                                  style: AppTextStyle(
                                    context: context,
                                  ).text12B700.copyWith(
                                    color: AppStaticColor.gray,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Gap(3.h),
                                Text(
                                  expectedRangeStr,
                                  style: AppTextStyle(
                                    context: context,
                                  ).text14B700.copyWith(
                                    color: colors(context).primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                Gap(12.h),
                // Total Amount & Payment Method Summary
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: colors(context).accentColor,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.of(context).totalAmount,
                            style: AppTextStyle(context: context).text12B700
                                .copyWith(
                                  color: AppStaticColor.gray,
                                  fontWeight: FontWeight.w400,
                                ),
                          ),
                          Gap(2.h),
                          Text(
                            GlobalFunction.formatPrice(order.amount, context),
                            style: AppTextStyle(context: context).text16B700
                                .copyWith(color: colors(context).primaryColor),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            S.of(context).paymentMethod,
                            style: AppTextStyle(context: context).text12B700
                                .copyWith(
                                  color: AppStaticColor.gray,
                                  fontWeight: FontWeight.w400,
                                ),
                          ),
                          Gap(2.h),
                          Text(
                            GlobalFunction.getLocalizedPaymentMethod(
                              order.paymentMethod,
                              context,
                            ),
                            style: AppTextStyle(context: context).text14B700,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Basic Order Items List
                if (order.products.isNotEmpty) ...[
                  Gap(12.h),
                  Text(
                    '${S.of(context).orderItems} (${order.products.length})',
                    style: AppTextStyle(context: context).text14B700,
                  ),
                  Gap(6.h),
                  Container(
                    decoration: BoxDecoration(
                      color: colors(context).accentColor,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: order.products.length,
                      itemBuilder:
                          (context, idx) =>
                              ItemCard(product: order.products[idx]),
                      separatorBuilder:
                          (context, idx) => Divider(
                            height: 1,
                            color: colors(context).containerColor,
                          ),
                    ),
                  ),
                ],

                Gap(14.h),
                // Phone Call & WhatsApp Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: _buildActionChip(
                        context: context,
                        icon: Icons.phone_in_talk_outlined,
                        label: S.of(context).callCustomer,
                        color: AppStaticColor.blue,
                        onTap: () => _callCustomer(customerPhone),
                      ),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: _buildActionChip(
                        context: context,
                        icon: Icons.chat_outlined,
                        label: S.of(context).whatsappCustomer,
                        color: const Color(0xFF25D366),
                        onTap: () => _openWhatsApp(customerPhone),
                      ),
                    ),
                  ],
                ),

                Gap(10.h),
                // Navigate in Maps Button (Exact Coordinates Priority)
                SizedBox(
                  width: double.infinity,
                  height: 44.h,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppStaticColor.carrotOrange,
                      side: const BorderSide(
                        color: AppStaticColor.carrotOrange,
                        width: 1.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    onPressed: () => _openNavigationInMaps(order.user.address),
                    icon: Icon(Icons.directions_outlined, size: 20.sp),
                    label: Text(
                      S.of(context).navigateInMaps,
                      style: AppTextStyle(context: context).text14B700.copyWith(
                        color: AppStaticColor.carrotOrange,
                      ),
                    ),
                  ),
                ),

                Gap(10.h),
                // Complete / Deliver Order Button
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppStaticColor.green,
                      foregroundColor: AppStaticColor.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    onPressed:
                        _isCompleting ? null : () => _markAsDelivered(order),
                    icon: _isCompleting
                        ? SizedBox(
                            width: 18.w,
                            height: 18.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(Icons.check_circle_outline, size: 20.sp),
                    label: Text(
                      S.of(context).markAsDelivered,
                      style: AppTextStyle(context: context).text14B700.copyWith(
                        color: AppStaticColor.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Gap(16.h),
      ],
    );
  }

  Widget _buildOpenStreetMapCard(
    BuildContext context,
    Order order,
    LatLng? exactPoint,
  ) {
    final centerPoint = exactPoint ?? _defaultSaudiCenter;
    final initialZoom = exactPoint != null ? 17.0 : 6.0;

    return Material(
      color: colors(context).containerColor,
      borderRadius: BorderRadius.circular(14.r),
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.map_outlined,
                        size: 18.sp,
                        color: colors(context).primaryColor,
                      ),
                      Gap(6.w),
                      Flexible(
                        child: Text(
                          S.of(context).customerLocationMap,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle(context: context).text14B700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (exactPoint != null)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${exactPoint.latitude.toStringAsFixed(5)}, ${exactPoint.longitude.toStringAsFixed(5)}',
                      style: AppTextStyle(context: context).text12B700.copyWith(
                        color: AppStaticColor.gray,
                        fontWeight: FontWeight.w500,
                        fontSize: 11.sp,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 235.h,
            child: Stack(
              children: [
                FlutterMap(
                  key: ValueKey(
                    'osm_${order.id}_${centerPoint.latitude}_${centerPoint.longitude}',
                  ),
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: centerPoint,
                    initialZoom: initialZoom,
                    minZoom: 3,
                    maxZoom: 19,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.qawafil.partner.seller_flutter',
                      maxNativeZoom: 19,
                    ),
                    if (exactPoint != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: exactPoint,
                            width: 48.w,
                            height: 48.w,
                            alignment: Alignment.topCenter,
                            child: Icon(
                              Icons.location_on,
                              color: AppStaticColor.red,
                              size: 44.sp,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                if (exactPoint != null)
                  PositionedDirectional(
                    end: 10.w,
                    bottom: 10.h,
                    child: Material(
                      color: colors(context).containerColor,
                      shape: const CircleBorder(),
                      elevation: 3,
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: S.of(context).customerLocationMap,
                        icon: Icon(
                          Icons.my_location,
                          color: colors(context).primaryColor,
                          size: 20.sp,
                        ),
                        onPressed: () {
                          _mapController.move(exactPoint, 17.0);
                        },
                      ),
                    ),
                  )
                else
                  Positioned(
                    left: 12.w,
                    right: 12.w,
                    bottom: 10.h,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppStaticColor.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        S.of(context).exactCoordinatesUnavailable,
                        textAlign: TextAlign.center,
                        style: AppTextStyle(context: context).text12B700
                            .copyWith(
                              color: AppStaticColor.white,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionChip({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18.sp, color: color),
            Gap(6.w),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle(context: context).text14B700.copyWith(
                  color: color,
                  fontSize: 13.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
