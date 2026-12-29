import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:razin_commerce_seller_flutter/config/routes.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/app_bottom_navbar.dart';
import 'package:razin_commerce_seller_flutter/gen/assets.gen.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';

class ScaffoldWithNavBar extends ConsumerStatefulWidget {
  final String location;
  final Widget child;
  const ScaffoldWithNavBar({
    super.key,
    required this.location,
    required this.child,
  });

  @override
  ConsumerState<ScaffoldWithNavBar> createState() => _ScaffoldWithNavBarState();
}

class _ScaffoldWithNavBarState extends ConsumerState<ScaffoldWithNavBar> {
  int _indexForLocation(String location, List<BottomItem> items) {
    final idx = items.indexWhere((item) => item.location == location);
    return idx >= 0 ? idx : 0;
  }

  @override
  Widget build(BuildContext context) {
    final items = getBottomItems(context: context);
    final activeIndex = _indexForLocation(widget.location, items);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(selectedTabIndexProvider) != activeIndex) {
        ref.read(selectedTabIndexProvider.notifier).state = activeIndex;
      }
    });

    return Scaffold(
      body: SafeArea(child: widget.child),
      bottomNavigationBar: AppBottomNavbar(
        bottomItem: items,
        currentIndex: activeIndex,
        onSelect: (index) {
          if (index == null || index < 0 || index >= items.length) return;
          if (index == activeIndex) return;
          ref.read(selectedTabIndexProvider.notifier).state = index;
          GoRouter.of(context).go(items[index].location);
        },
      ),
    );
  }
}

List<BottomItem> getBottomItems({required BuildContext context}) {
  return [
    BottomItem(
      icon: Assets.svg.bag,
      activeIcon: Assets.svg.activeBag,
      name: S.of(context).orders,
      location: Routes.orders,
    ),
    BottomItem(
      icon: Assets.svg.bike,
      activeIcon: Assets.svg.activeBike,
      name: S.of(context).delivery,
      location: Routes.delivery,
    ),
    BottomItem(
      icon: Assets.svg.box,
      activeIcon: Assets.svg.box,
      name: S.of(context).productsMenu,
      location: Routes.productsScreen,
    ),
    BottomItem(
      icon: Assets.svg.profile,
      activeIcon: Assets.svg.activeProfile,
      name: S.of(context).more,
      location: Routes.profile,
    ),
  ];
}

final selectedTabIndexProvider = StateProvider<int>((ref) => 0);
