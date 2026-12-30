import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/routes.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/product/providers/product_notifers_provider.dart';
import 'package:razin_commerce_seller_flutter/features/product/providers/product_repo_providers.dart';
import 'package:razin_commerce_seller_flutter/features/product/widgets/product_card.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/context_less_navigation.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';
import 'package:url_launcher/url_launcher.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final int _limit = 20;
  int _page = 1;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _page = 1;
      _loadProducts();
      ref.read(productMetaDataNotifierProvider);
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        final notifier = ref.read(getProductsNotifierProvider.notifier);
        if (notifier.hasMore && !notifier.isFetchingMore) {
          _page++;
          _loadProducts();
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    await ref
        .read(getProductsNotifierProvider.notifier)
        .getProducts(limit: _limit, page: _page, showLoadingOnRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(S.of(context).productsMenu),
      ),
      body: Column(
        children: [
          Gap(5.h),
          _buildHeaderWidget(context),
          Expanded(child: _buildProductsList()),
        ],
      ),
    );
  }

  Widget _buildHeaderWidget(BuildContext context) {
    return Container(
      color:
          colors(context).containerColor ??
          colors(ContextLess.context).containerColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildImportExportButton(context),
          Gap(8.w),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final meta =
                  ref.read(productMetaDataNotifierProvider).valueOrNull;
              final added = await context.push<bool>(
                Routes.addProductScreen,
                extra: {'metaData': meta, 'productDetails': null},
              );
              if (added == true && mounted) {
                _page = 1;
                await ref
                    .read(getProductsNotifierProvider.notifier)
                    .getProducts(limit: _limit, page: 1);
              }
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: colors(context).primaryColor!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.add,
                    size: 18.sp,
                    color: colors(context).primaryColor,
                  ),
                  Gap(5.w),
                  Text(
                    S.of(context).addProduct,
                    style: AppTextStyle(context: context).text12B700.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors(context).primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImportExportButton(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        switch (value) {
          case 'export':
            await _handleExport(context);
            break;
          case 'template':
            await _handleDownloadTemplate(context);
            break;
          case 'import':
            await _handleImport(context);
            break;
        }
      },
      offset: const Offset(0, 40),
      itemBuilder: (ctx) => [
        PopupMenuItem(
          value: 'export',
          child: Row(
            children: [
              Icon(Icons.download, size: 20.r, color: AppStaticColor.primary),
              Gap(8.w),
              Text(S.of(ctx).exportProducts),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'template',
          child: Row(
            children: [
              Icon(Icons.description, size: 20.r, color: AppStaticColor.primary),
              Gap(8.w),
              Text(S.of(ctx).downloadTemplate),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'import',
          child: Row(
            children: [
              Icon(Icons.upload, size: 20.r, color: AppStaticColor.primary),
              Gap(8.w),
              Text(S.of(ctx).importProducts),
            ],
          ),
        ),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: const Color(0xFF3498DB)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.swap_vert,
              size: 18.sp,
              color: const Color(0xFF3498DB),
            ),
            Gap(5.w),
            Text(
              S.of(context).importExport,
              style: AppTextStyle(context: context).text12B700.copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF3498DB),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleExport(BuildContext context) async {
    try {
      GlobalFunction.showCustomSnackbar(
        message: S.of(context).loading,
        isSuccess: true,
      );
      final repo = ref.read(productMetaDataRepoProvider);
      final response = await repo.exportProducts();
      if (response.statusCode == 200 && response.data is List<int>) {
        final dir = await getTemporaryDirectory();
        final fileName =
            'products-${DateTime.now().millisecondsSinceEpoch}.xlsx';
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(Uint8List.fromList(response.data as List<int>));
        await OpenFile.open(file.path);
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).exportSuccess,
          isSuccess: true,
        );
      }
    } catch (e) {
      GlobalFunction.showCustomSnackbar(
        message: e.toString(),
        isSuccess: false,
      );
    }
  }

  Future<void> _handleDownloadTemplate(BuildContext context) async {
    try {
      GlobalFunction.showCustomSnackbar(
        message: S.of(context).loading,
        isSuccess: true,
      );
      final repo = ref.read(productMetaDataRepoProvider);
      final response = await repo.downloadTemplate();
      if (response.statusCode == 200 && response.data is List<int>) {
        final dir = await getTemporaryDirectory();
        final fileName =
            'template-${DateTime.now().millisecondsSinceEpoch}.xlsx';
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(Uint8List.fromList(response.data as List<int>));
        await OpenFile.open(file.path);
      }
    } catch (e) {
      GlobalFunction.showCustomSnackbar(
        message: e.toString(),
        isSuccess: false,
      );
    }
  }

  Future<void> _handleImport(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) {
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).noFileSelected,
          isSuccess: false,
        );
        return;
      }

      final filePath = result.files.single.path;
      if (filePath == null) {
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).noFileSelected,
          isSuccess: false,
        );
        return;
      }

      GlobalFunction.showCustomSnackbar(
        message: S.of(context).loading,
        isSuccess: true,
      );

      final repo = ref.read(productMetaDataRepoProvider);
      final response = await repo.importProducts(filePath: filePath);

      if (response.statusCode == 200) {
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).importSuccess,
          isSuccess: true,
        );
        _page = 1;
        await ref
            .read(getProductsNotifierProvider.notifier)
            .getProducts(limit: _limit, page: 1);
      } else {
        GlobalFunction.showCustomSnackbar(
          message: S.of(context).importFailed,
          isSuccess: false,
        );
      }
    } catch (e) {
      GlobalFunction.showCustomSnackbar(
        message: S.of(context).importFailed,
        isSuccess: false,
      );
    }
  }

  Widget _buildProductsList() {
    return Consumer(
      builder: (context, ref, _) {
        final productNotiferProvider = ref.watch(getProductsNotifierProvider);
        return productNotiferProvider.when(
          data: (products) {
            if (products.isEmpty) {
              return Center(child: Text(S.of(context).noProductsFound));
            }
            return RefreshIndicator(
              onRefresh: () async {
                _page = 1;
                await ref
                    .read(getProductsNotifierProvider.notifier)
                    .getProducts(limit: _limit, page: _page);
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 6.h),
                    child: ProductCard(
                      product: products[index],
                      onTapEdit: () async {
                        if (!ref.read(singleTapProvider)) {
                          ref.read(singleTapProvider.notifier).state = true;
                          await ref
                              .read(getProductDetailsNotifierProvider.notifier)
                              .getProductDetails(productId: products[index].id);
                          ref.read(singleTapProvider.notifier).state = false;
                          if (context.mounted &&
                              ref.read(getProductDetailsNotifierProvider)
                                  is AsyncData) {
                            final updated = await context.push<bool>(
                              Routes.addProductScreen,
                              extra: {
                                'metaData':
                                    ref
                                        .read(productMetaDataNotifierProvider)
                                        .valueOrNull,
                                'productDetails':
                                    ref
                                        .read(getProductDetailsNotifierProvider)
                                        .value,
                              },
                            );
                            if (updated == true && mounted) {
                              _page = 1;
                              await ref
                                  .read(getProductsNotifierProvider.notifier)
                                  .getProducts(limit: _limit, page: 1);
                            }
                          }
                        }
                      },
                    ),
                  );
                },
              ),
            );
          },
          error: (error, stackTrace) => Center(child: Text(error.toString())),
          loading: () => const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

final singleTapProvider = StateProvider<bool>((ref) => false);
