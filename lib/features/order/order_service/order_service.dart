import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razin_commerce_seller_flutter/features/common/models/common_model.dart';
import 'package:razin_commerce_seller_flutter/features/common/providers/common_provider.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_filter_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_status_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/providers/order_provider.dart';

class OrderService extends StateNotifier<bool> {
  final Ref ref;
  OrderService({required this.ref}) : super(false);

  int _totalOrders = 0;
  int get totalOrders => _totalOrders;

  List<Order> _orders = [];
  List<Order> get orders => _orders;

  List<OrderStatusModel> _orderStatusList = [];
  List<OrderStatusModel> get orderStatusList => _orderStatusList;

  Order _applyLocalCompletionOverride(Order order, Set<int> completedIds) {
    final lower = order.orderStatus.toLowerCase().trim();
    if (completedIds.contains(order.id) &&
        lower != 'cancelled' &&
        lower != 'canceled') {
      return order.copyWith(orderStatus: 'Delivered');
    }
    return order;
  }

  Future<void> getOrders({
    required OrderFilterModel filter,
    Set<String>? allowedOrderStatusValues,
  }) async {
    state = true;
    try {
      final response = await ref
          .read(orderRepositoryProvider)
          .getOrders(filter: filter);

      final data = response.data?['data'];
      _totalOrders = (data?['total_items'] is int)
          ? data['total_items'] as int
          : int.tryParse('${data?['total_items'] ?? 0}') ?? 0;

      final List<dynamic> ordersData =
          (data?['orders'] is List) ? data['orders'] as List<dynamic> : [];

      if (filter.page == 1) {
        final List<dynamic> ordersStatusData =
            (data?['status_orders'] is List)
                ? data['status_orders'] as List<dynamic>
                : [];
        if (ordersStatusData.isNotEmpty) {
          _orderStatusList = ordersStatusData
              .whereType<Map<String, dynamic>>()
              .map((orderStatus) => OrderStatusModel.fromMap(orderStatus))
              .toList();
        }
      }

      final completedIds =
          ref.read(hiveServiceProvider).getCompletedDeliveryOrderIds();

      var parsedOrders = <Order>[];
      for (final order in ordersData) {
        if (order is Map<String, dynamic>) {
          try {
            final parsed = Order.fromJson(order);
            parsedOrders.add(_applyLocalCompletionOverride(parsed, completedIds));
          } catch (e) {
            debugPrint('Error parsing order: $e');
          }
        }
      }

      if (allowedOrderStatusValues != null &&
          allowedOrderStatusValues.isNotEmpty) {
        parsedOrders = parsedOrders
            .where(
              (o) => allowedOrderStatusValues.contains(
                o.orderStatus.toLowerCase().trim(),
              ),
            )
            .toList();
      }

      if (filter.page > 1) {
        _orders = [..._orders, ...parsedOrders];
      } else {
        _orders = parsedOrders;
      }
      state = false;
    } catch (e) {
      state = false;
      debugPrint('Error in getOrders: $e');
      rethrow;
    }
  }
}

class OrderStatusService extends StateNotifier<bool> {
  final Ref ref;
  OrderStatusService({required this.ref}) : super(false);

  Future<CommonResponseModel> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    try {
      state = true;
      final response = await ref
          .read(orderRepositoryProvider)
          .updateOrderStatus(orderId: orderId, status: status);
      final isSuccess = response.statusCode == 200;
      if (isSuccess &&
          (status.toLowerCase() == 'delivered' ||
              status.toLowerCase() == 'completed')) {
        await ref
            .read(hiveServiceProvider)
            .markOrderCompletedLocally(orderId);
      }
      state = false;
      return CommonResponseModel(
        status: isSuccess,
        message: (response.data?['message'] ?? '').toString(),
      );
    } catch (e) {
      state = false;
      debugPrint(e.toString());
      return CommonResponseModel(status: false, message: e.toString());
    }
  }
}

class OrderDetailsService extends StateNotifier<AsyncValue<Order>> {
  final Ref ref;
  OrderDetailsService({required this.ref}) : super(const AsyncValue.loading());

  Future<void> getOrderDetails({required int orderId}) async {
    try {
      state = const AsyncValue.loading();
      final response = await ref
          .read(orderRepositoryProvider)
          .getOrderDetails(orderId: orderId);
      final parsed = Order.fromJson(response.data['data']['order']);
      final completedIds =
          ref.read(hiveServiceProvider).getCompletedDeliveryOrderIds();
      final lower = parsed.orderStatus.toLowerCase().trim();
      final adjusted =
          (completedIds.contains(parsed.id) &&
                  lower != 'cancelled' &&
                  lower != 'canceled')
              ? parsed.copyWith(orderStatus: 'Delivered')
              : parsed;
      state = AsyncValue.data(adjusted);
    } catch (e) {
      debugPrint(e.toString());
      state = AsyncValue.error(e.toString(), StackTrace.current);
    }
  }
}
