import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/common/screens/scaffold_with_nav_bar.dart';

class AppBottomNavbar extends ConsumerWidget {
  const AppBottomNavbar({
    super.key,
    required this.bottomItem,
    required this.onSelect,
    this.currentIndex,
  });
  final List<BottomItem> bottomItem;
  final Function(int? index) onSelect;
  final int? currentIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 72.h,
      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 12.w),
      width: double.infinity,
      decoration: BoxDecoration(color: colors(context).containerColor),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(bottomItem.length, (index) {
          return GestureDetector(
            onTap: () => onSelect(index),
            behavior: HitTestBehavior.opaque,
            child: _buildBottomItem(
              bottomItem: bottomItem[index],
              index: index,
              context: context,
              ref: ref,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottomItem({
    required BottomItem bottomItem,
    required int index,
    required BuildContext context,
    required WidgetRef ref,
  }) {
    final selectedIndex = currentIndex ?? ref.watch(selectedTabIndexProvider);
    final isSelected = index == selectedIndex;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration:
          isSelected
              ? BoxDecoration(
                borderRadius: BorderRadius.circular(100.r),
                color: colors(context).primaryColor!.withValues(alpha: 0.1),
              )
              : null,
      height: 46.h,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            isSelected ? bottomItem.activeIcon : bottomItem.icon,
            colorFilter: ColorFilter.mode(
              isSelected
                  ? colors(context).primaryColor!
                  : AppStaticColor.gray,
              BlendMode.srcIn,
            ),
            height: 22.h,
            width: 22.w,
          ),
          if (isSelected)
            Padding(
              padding: EdgeInsetsDirectional.only(start: 6.w),
              child: Text(
                bottomItem.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle(context: context).text14B400.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: colors(context).primaryColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class BottomItem {
  final String icon;
  final String activeIcon;
  final String name;
  final String location;
  BottomItem({
    required this.icon,
    required this.activeIcon,
    required this.name,
    required this.location,
  });
}
