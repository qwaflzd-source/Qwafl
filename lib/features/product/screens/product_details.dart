import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/routes.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/product/models/product_details.dart';
import 'package:razin_commerce_seller_flutter/features/product/providers/product_notifers_provider.dart';
import 'package:razin_commerce_seller_flutter/gen/assets.gen.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final int productId;
  const ProductDetailsScreen(this.productId, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).productDetails),
        actions: [
          TextButton.icon(
            onPressed: () {
              if (ref.read(getProductDetailsNotifierProvider) is AsyncData) {
                final productMetaData =
                    ref.read(productMetaDataNotifierProvider).valueOrNull;
                final productDetails =
                    ref.read(getProductDetailsNotifierProvider).value;
                context.push(
                  Routes.addProductScreen,
                  extra: {
                    'metaData': productMetaData,
                    'productDetails': productDetails,
                  },
                );
              }
            },
            label: Text(
              S.of(context).edit,
              style: AppTextStyle(context: context).text14B400,
            ),
            icon: SvgPicture.asset(Assets.svg.edit),
          ),
        ],
      ),
      body: ref
          .watch(getProductDetailsNotifierProvider)
          .when(
            data: (details) => SingleChildScrollView(
              padding: EdgeInsets.only(bottom: 32.h),
              child: Column(
                children: [
                  _buildThumbnailWidget(context, details),
                  _buildMainInfoWidget(context, details),
                ],
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) =>
                Center(child: Text(error.toString())),
          ),
    );
  }

  Widget _buildThumbnailWidget(BuildContext context, ProductDetails details) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 8.h),
      color: colors(context).containerColor,
      padding: EdgeInsets.all(16.dm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.of(context).thumbnailImage,
            style: AppTextStyle(
              context: context,
            ).text16B700.copyWith(fontSize: 16.sp),
          ),
          Gap(12.h),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: CachedNetworkImage(
                imageUrl: details.thumbnail,
                height: 180.h,
                width: 180.w,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainInfoWidget(BuildContext context, ProductDetails details) {
    final s = S.of(context);
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 8.h),
      color: colors(context).containerColor,
      padding: EdgeInsets.all(16.dm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            details.name,
            style: AppTextStyle(
              context: context,
            ).text16B700.copyWith(fontSize: 18.sp),
          ),
          Gap(12.h),
          Divider(
            thickness: 1.5,
            color: AppStaticColor.gray.withValues(alpha: 0.25),
          ),
          Gap(12.h),
          _buildInfoRowWidget(
            context: context,
            key: s.price,
            value: GlobalFunction.formatPrice(details.price, context),
          ),
          if (details.code > 0) ...[
            Gap(10.h),
            _buildInfoRowWidget(
              context: context,
              key: s.productSku,
              value: details.code.toString(),
            ),
          ],
          Gap(16.h),
          Text(
            s.shortDescription,
            style: AppTextStyle(
              context: context,
            ).text14B700.copyWith(fontWeight: FontWeight.w600),
          ),
          Gap(6.h),
          Text(
            details.shortDescription,
            style: AppTextStyle(context: context).text14B400.copyWith(
              color: colors(context).hintTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRowWidget({
    required BuildContext context,
    required String key,
    required String value,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          key,
          style: AppTextStyle(
            context: context,
          ).text14B400.copyWith(color: AppStaticColor.gray),
        ),
        Text(
          value,
          style: AppTextStyle(context: context).text14B700,
        ),
      ],
    );
  }
}
