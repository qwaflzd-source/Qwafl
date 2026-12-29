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
import 'package:razin_commerce_seller_flutter/features/common/providers/common_provider.dart';
import 'package:razin_commerce_seller_flutter/features/common/screens/date_picker_screen.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_filter_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_status_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/providers/order_provider.dart';
import 'package:razin_commerce_seller_flutter/features/order/widgets/order_card.dart';
import 'package:razin_commerce_seller_flutter/features/order/widgets/order_details_bottom_sheet.dart';
import 'package:razin_commerce_seller_flutter/features/order/widgets/order_filter_card.dart';
import 'package:razin_commerce_seller_flutter/features/order/widgets/pending_order_card.dart';
import 'package:razin_commerce_seller_flutter/features/profile/providers/profile_provider.dart';
import 'package:razin_commerce_seller_flutter/gen/assets.gen.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class _OrderTabConfig {
  final String keyId;
  final String Function(S) labelBuilder;
  final String apiStatus;
  final List<String> matchKeys;
  final Set<String> orderStatusValues;

  const _OrderTabConfig({
    required this.keyId,
    required this.labelBuilder,
    required this.apiStatus,
    required this.matchKeys,
    required this.orderStatusValues,
  });
}

final List<_OrderTabConfig> _allowedOrderTabs = [
  _OrderTabConfig(
    keyId: 'new',
    labelBuilder: (s) => s.orderTabNew,
    apiStatus: 'pending',
    matchKeys: const ['pending', 'order', 'new'],
    orderStatusValues: const {'pending'},
  ),
  _OrderTabConfig(
    keyId: 'processing',
    labelBuilder: (s) => s.orderTabProcessing,
    apiStatus: 'confirm',
    matchKeys: const ['confirm', 'confirmed', 'processing', 'preparing'],
    orderStatusValues: const {
      'confirm',
      'confirmed',
      'processing',
      'preparing',
    },
  ),
  _OrderTabConfig(
    keyId: 'completed',
    labelBuilder: (s) => s.orderTabCompleted,
    apiStatus: 'delivered',
    matchKeys: const ['delivered', 'completed', 'complete'],
    orderStatusValues: const {'delivered', 'completed', 'complete'},
  ),
  _OrderTabConfig(
    keyId: 'cancelled',
    labelBuilder: (s) => s.orderTabCancelled,
    apiStatus: 'cancelled',
    matchKeys: const ['cancelled', 'canceled', 'cancel'],
    orderStatusValues: const {'cancelled', 'canceled', 'cancel'},
  ),
];

class Orders extends ConsumerStatefulWidget {
  const Orders({super.key});

  @override
  ConsumerState<Orders> createState() => _OrdersState();
}

class _OrdersState extends ConsumerState<Orders> {
  final ScrollController pendingListController = ScrollController();
  final ScrollController listController = ScrollController();

  int page = 1;
  int perPage = 20;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchForSelectedStatus();
      await _initShopStatus();
    });
    pendingListController.addListener(pendingOrderScrollListener);
    listController.addListener(orderScrollListener);
  }

  Future<void> _initShopStatus() async {
    final user = await ref.read(hiveServiceProvider).getUserInfo();
    if (user != null && mounted) {
      final isOpen = user.shopStatus == 'open';
      ref.read(isShopOpenProvider.notifier).state = isOpen;
    }
  }

  _OrderTabConfig _findTab(String selectedStatus) {
    return _allowedOrderTabs.firstWhere(
      (tab) => _isTabSelected(selectedStatus, tab),
      orElse: () => _allowedOrderTabs.first,
    );
  }

  Future<void> _fetchForSelectedStatus({bool resetPage = true}) async {
    if (resetPage) page = 1;
    final status = ref.read(selectedOrderStatusProvider);
    final currentTab = _findTab(status);
    final notifier = ref.read(orderServiceProvider.notifier);
    await notifier.getOrders(
      filter: OrderFilterModel(
        page: page,
        perPage: perPage,
        status: status,
      ),
      allowedOrderStatusValues: currentTab.orderStatusValues,
    );
    if (!mounted || !resetPage) return;
    final resolvedStatus = _resolveApiStatus(
      notifier.orderStatusList,
      currentTab,
    );
    final tabCount = _resolveTabCount(notifier.orderStatusList, currentTab);
    if (notifier.orders.isEmpty &&
        tabCount > 0 &&
        resolvedStatus != status) {
      ref.read(selectedOrderStatusProvider.notifier).state = resolvedStatus;
      await notifier.getOrders(
        filter: OrderFilterModel(
          page: page,
          perPage: perPage,
          status: resolvedStatus,
        ),
        allowedOrderStatusValues: currentTab.orderStatusValues,
      );
    }
  }

  @override
  void dispose() {
    pendingListController.dispose();
    listController.dispose();
    super.dispose();
  }

  void pendingOrderScrollListener() {
    final notifier = ref.read(orderServiceProvider.notifier);
    if (pendingListController.offset >=
            pendingListController.position.maxScrollExtent &&
        notifier.orders.length < notifier.totalOrders) {
      page++;
      _fetchForSelectedStatus(resetPage: false);
    }
  }

  void orderScrollListener() {
    final notifier = ref.read(orderServiceProvider.notifier);
    if (listController.offset >= listController.position.maxScrollExtent &&
        notifier.orders.length < notifier.totalOrders) {
      page++;
      _fetchForSelectedStatus(resetPage: false);
    }
  }

  int _resolveTabCount(
    List<OrderStatusModel> apiStatuses,
    _OrderTabConfig tab,
  ) {
    int count = 0;
    bool matchedAny = false;
    for (final item in apiStatuses) {
      final normalized = item.status.toLowerCase().trim();
      if (tab.matchKeys.contains(normalized)) {
        matchedAny = true;
        count += item.value;
      }
    }
    if (!matchedAny && _isTabSelected(ref.read(selectedOrderStatusProvider), tab)) {
      return ref.read(orderServiceProvider.notifier).orders.length;
    }
    return count;
  }

  String _resolveApiStatus(
    List<OrderStatusModel> apiStatuses,
    _OrderTabConfig tab,
  ) {
    String? firstMatch;
    for (final item in apiStatuses) {
      final normalized = item.status.toLowerCase().trim();
      if (tab.matchKeys.contains(normalized)) {
        firstMatch ??= item.status;
        if (item.value > 0) {
          return item.status;
        }
      }
    }
    return firstMatch ?? tab.apiStatus;
  }

  bool _isTabSelected(String selectedStatus, _OrderTabConfig tab) {
    final normalized = selectedStatus.toLowerCase().trim();
    return normalized == tab.apiStatus.toLowerCase() ||
        tab.matchKeys.contains(normalized);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: buildAppBar(context), body: buildBody());
  }

  Widget buildBody() {
    return Consumer(
      builder: (context, ref, _) {
        return Column(
          children: [
            buildOrderStatusListWidget(),
            buildListWidget(),
            Visibility(
              visible: ref.watch(orderServiceProvider) && page > 1,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: const CircularProgressIndicator(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  PreferredSize buildAppBar(BuildContext context) {
    final locale = GlobalFunction.currentLocaleCode(context);
    final saudiNow = GlobalFunction.toSaudiTime(DateTime.now());
    final formattedNow = GlobalFunction.formatSaudiDateTime(
      saudiNow,
      locale: locale,
    );

    return PreferredSize(
      preferredSize: Size(double.infinity, 74.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        color: colors(context).containerColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.of(context).orders,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle(
                      context: context,
                    ).text16B700.copyWith(fontSize: 18.sp, height: 1.2),
                  ),
                  Gap(2.h),
                  Text(
                    '${S.of(context).today} • $formattedNow',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle(context: context).text14B400.copyWith(
                      fontSize: 12.sp,
                      height: 1.2,
                      color: AppStaticColor.gray,
                    ),
                  ),
                ],
              ),
            ),
            Gap(8.w),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStoreToggle(context, ref),
                Gap(8.w),
                GestureDetector(
                  onTap: () => showDialog(
                    context: GlobalFunction.navigatorKey.currentContext!,
                    builder: (_) => const CustomDatePicker(),
                  ),
                  child: CircleAvatar(
                    radius: 21.r,
                    backgroundColor: colors(context).accentColor,
                    child: SvgPicture.asset(Assets.svg.calendar),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreToggle(BuildContext context, WidgetRef ref) {
    final isOpen = ref.watch(isShopOpenProvider);
    final isToggling = ref.watch(shopStatusToggleServiceProvider);
    final toggleColor = isOpen ? const Color(0xFF2ECC71) : const Color(0xFFE74C3C);

    return GestureDetector(
      onTap: isToggling
          ? null
          : () async {
              final result = await ref
                  .read(shopStatusToggleServiceProvider.notifier)
                  .toggle();
              if (!mounted) return;
              if (result.status) {
                final serverStatus = result.data;
                final newState = serverStatus is int
                    ? serverStatus == 1
                    : (serverStatus is String
                        ? int.tryParse(serverStatus) == 1
                        : !isOpen);
                ref.read(isShopOpenProvider.notifier).state = newState;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      newState
                          ? S.of(context).storeIsNowOpen
                          : S.of(context).storeIsNowClosed,
                    ),
                    backgroundColor:
                        newState ? const Color(0xFF2ECC71) : const Color(0xFFE74C3C),
                    duration: const Duration(seconds: 2),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(S.of(context).toggleFailed),
                    backgroundColor: const Color(0xFFE74C3C),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
      child: Container(
        height: 42.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: toggleColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(21.r),
          border: Border.all(color: toggleColor.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isToggling)
              SizedBox(
                width: 16.r,
                height: 16.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: toggleColor,
                ),
              )
            else
              Icon(
                isOpen ? Icons.storefront : Icons.storefront_outlined,
                color: toggleColor,
                size: 20.r,
              ),
            Gap(4.w),
            Text(
              isOpen ? S.of(context).storeOpen : S.of(context).storeClosed,
              style: AppTextStyle(context: context).text14B400.copyWith(
                color: toggleColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOrderStatusListWidget() {
    return Consumer(
      builder: (context, ref, _) {
        ref.watch(orderServiceProvider);
        final apiStatuses =
            ref.read(orderServiceProvider.notifier).orderStatusList;
        final selectedStatus = ref.watch(selectedOrderStatusProvider);
        final s = S.of(context);

        return Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppStaticColor.gray.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
          ),
          height: 62.h,
          child: ListView.separated(
            padding: EdgeInsetsDirectional.only(
              start: 16.w,
              end: 24.w,
              top: 10.h,
              bottom: 10.h,
            ),
            itemCount: _allowedOrderTabs.length,
            scrollDirection: Axis.horizontal,
            separatorBuilder: (_, __) => Gap(8.w),
            itemBuilder: (context, index) {
              final tab = _allowedOrderTabs[index];
              final count = _resolveTabCount(apiStatuses, tab);
              final resolvedStatus = _resolveApiStatus(apiStatuses, tab);
              final statusModel = OrderStatusModel(
                name: tab.labelBuilder(s),
                status: resolvedStatus,
                value: count,
              );

              return OrderFilterCard(
                isActive: _isTabSelected(selectedStatus, tab),
                statusModel: statusModel,
                callback: () {
                  final selectedStatusNotifier = ref.read(
                    selectedOrderStatusProvider.notifier,
                  );
                  if (!_isTabSelected(selectedStatusNotifier.state, tab) ||
                      selectedStatusNotifier.state != resolvedStatus) {
                    selectedStatusNotifier.state = resolvedStatus;
                    page = 1;
                    ref.read(orderServiceProvider.notifier).getOrders(
                          filter: OrderFilterModel(
                            page: page,
                            perPage: perPage,
                            status: resolvedStatus,
                          ),
                          allowedOrderStatusValues: tab.orderStatusValues,
                        );
                  }
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget buildListWidget() {
    final isLoading = ref.watch(orderServiceProvider);
    final selectedStatus = ref.watch(selectedOrderStatusProvider);

    if (isLoading && page == 1) {
      return const Expanded(child: Center(child: CircularProgressIndicator()));
    }

    return _isTabSelected(selectedStatus, _allowedOrderTabs.first)
        ? buildPendingOrderList()
        : buildOrderList();
  }

  Widget buildPendingOrderList() {
    final orders = ref.watch(orderServiceProvider.notifier).orders;
    if (orders.isEmpty) {
      return Expanded(
        child: Center(child: Text(S.of(context).noOrdersFound)),
      );
    }

    return Expanded(
      child: RefreshIndicator(
        onRefresh: () => _fetchForSelectedStatus(resetPage: true),
        child: ListView.builder(
          controller: pendingListController,
          padding: EdgeInsets.symmetric(horizontal: 16.w).copyWith(
            top: 12.h,
            bottom: 16.h,
          ),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: PendingOrderCard(
                order: order,
                callback: () {
                  showModalBottomSheet(
                    isScrollControlled: true,
                    context: context,
                    builder: (_) => OrderDetailsBottomSheet(order: order),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget buildOrderList() {
    final orders = ref.watch(orderServiceProvider.notifier).orders;
    if (orders.isEmpty) {
      return Expanded(
        child: Center(child: Text(S.of(context).noOrdersFound)),
      );
    }

    return Expanded(
      child: RefreshIndicator(
        onRefresh: () => _fetchForSelectedStatus(resetPage: true),
        child: ListView.builder(
          controller: listController,
          padding: EdgeInsets.symmetric(horizontal: 16.w).copyWith(
            top: 12.h,
            bottom: 16.h,
          ),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: OrderCard(
                order: order,
                callback: () {
                  GoRouter.of(context).push(
                    Routes.orderDetails,
                    extra: order.id,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

final selectedOrderStatusProvider = StateProvider<String>((ref) => 'pending');
final isShopOpenProvider = StateProvider<bool>((ref) => false);
