import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razin_commerce_seller_flutter/features/common/providers/common_provider.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_filter_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_model.dart';
import 'package:razin_commerce_seller_flutter/features/order/providers/order_provider.dart';

class StartDeliveryResult {
  final bool success;
  final bool hasConflict;
  final String message;

  const StartDeliveryResult({
    required this.success,
    this.hasConflict = false,
    this.message = '',
  });
}

class DeliveryOrdersNotifier extends StateNotifier<AsyncValue<Order?>> {
  final Ref ref;

  DeliveryOrdersNotifier({required this.ref})
    : super(const AsyncValue.loading());

  static const Set<String> _activeDeliveryStatuses = {
    'pickup',
    'to_pickup',
    'on the way',
    'on_the_way',
    'to_delivery',
    'delivery',
  };

  static const Set<String> _terminalStatuses = {
    'delivered',
    'completed',
    'complete',
    'cancelled',
    'canceled',
    'cancel',
  };

  Order? get currentActiveOrder => state.valueOrNull;

  Future<Order?> fetchDeliveryOrders({bool showLoading = true}) async {
    if (showLoading) {
      state = const AsyncValue.loading();
    }
    try {
      final repo = ref.read(orderRepositoryProvider);
      final hive = ref.read(hiveServiceProvider);
      final completedIds = hive.getCompletedDeliveryOrderIds();
      final pinnedActiveId = hive.getActiveDeliveryOrderId();

      // 1. Check pinned active delivery order first
      if (pinnedActiveId != null && !completedIds.contains(pinnedActiveId)) {
        try {
          final detailRes = await repo.getOrderDetails(orderId: pinnedActiveId);
          final rawOrder = detailRes.data?['data']?['order'];
          if (rawOrder is Map<String, dynamic>) {
            final parsed = Order.fromJson(rawOrder);
            final normalized = parsed.orderStatus.toLowerCase().trim();
            if (!_terminalStatuses.contains(normalized) &&
                normalized != 'pending') {
              state = AsyncValue.data(parsed);
              return parsed;
            } else {
              await hive.clearActiveDeliveryOrderId();
            }
          }
        } catch (e) {
          debugPrint('Error fetching pinned delivery order: $e');
        }
      }

      // 2. Check server for any active delivery order (On The Way / Pickup)
      final responses = await Future.wait([
        repo.getOrders(
          filter: OrderFilterModel(
            page: 1,
            perPage: 20,
            status: 'to_delivery',
          ),
        ),
        repo.getOrders(
          filter: OrderFilterModel(
            page: 1,
            perPage: 20,
            status: 'all',
          ),
        ),
      ]);

      final List<Order> candidates = [];
      final Set<int> seenIds = {};
      for (final res in responses) {
        final rawList = res.data?['data']?['orders'];
        if (rawList is List) {
          for (final item in rawList) {
            if (item is Map<String, dynamic>) {
              try {
                final parsed = Order.fromJson(item);
                if (seenIds.contains(parsed.id) ||
                    completedIds.contains(parsed.id)) {
                  continue;
                }
                seenIds.add(parsed.id);
                final normalizedStatus =
                    parsed.orderStatus.toLowerCase().trim();
                if (_activeDeliveryStatuses.contains(normalizedStatus)) {
                  candidates.add(parsed);
                }
              } catch (e) {
                debugPrint('Error parsing delivery order: $e');
              }
            }
          }
        }
      }

      if (candidates.isNotEmpty) {
        candidates.sort((a, b) => b.id.compareTo(a.id));
        final singleActive = candidates.first;
        await hive.setActiveDeliveryOrderId(singleActive.id);
        state = AsyncValue.data(singleActive);
        return singleActive;
      }

      await hive.clearActiveDeliveryOrderId();
      state = const AsyncValue.data(null);
      return null;
    } catch (e, st) {
      debugPrint('Error fetching delivery order: $e');
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<StartDeliveryResult> startDeliveryForOrder(Order order) async {
    // Refresh active delivery state to guard strictly against a second order
    final existingActive =
        currentActiveOrder ?? await fetchDeliveryOrders(showLoading: false);

    if (existingActive != null && existingActive.id != order.id) {
      return const StartDeliveryResult(
        success: false,
        hasConflict: true,
      );
    }

    final statusResponse = await ref
        .read(orderStatusProvider.notifier)
        .updateOrderStatus(orderId: order.id, status: 'on_the_way');

    if (!statusResponse.status) {
      return StartDeliveryResult(
        success: false,
        message: statusResponse.message,
      );
    }

    await ref.read(hiveServiceProvider).setActiveDeliveryOrderId(order.id);
    final updatedOrder = order.copyWith(orderStatus: 'On The Way');
    state = AsyncValue.data(updatedOrder);
    // Refresh from API in background to ensure freshest customer coordinates
    fetchDeliveryOrders(showLoading: false);

    return StartDeliveryResult(
      success: true,
      message: statusResponse.message,
    );
  }

  Future<void> clearActiveDelivery() async {
    await ref.read(hiveServiceProvider).clearActiveDeliveryOrderId();
    state = const AsyncValue.data(null);
  }
}

final deliveryOrdersProvider =
    StateNotifierProvider<DeliveryOrdersNotifier, AsyncValue<Order?>>((ref) {
      final notifier = DeliveryOrdersNotifier(ref: ref);
      notifier.fetchDeliveryOrders();
      return notifier;
    });
