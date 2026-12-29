import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/routes.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_button.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_text_field.dart';
import 'package:razin_commerce_seller_flutter/features/product/models/product.dart';
import 'package:razin_commerce_seller_flutter/features/product/models/product_details.dart';
import 'package:razin_commerce_seller_flutter/features/product/models/product_metadata.dart'
    hide Size, Color;
import 'package:razin_commerce_seller_flutter/features/product/providers/product_notifers_provider.dart';
import 'package:razin_commerce_seller_flutter/features/product/providers/product_service_providers.dart';
import 'package:razin_commerce_seller_flutter/features/profile/providers/profile_provider.dart';
import 'package:razin_commerce_seller_flutter/gen/assets.gen.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  final ProductMetadata? productMetaData;
  final ProductDetails? productDetails;

  const AddProductScreen(
    this.productDetails, {
    super.key,
    this.productMetaData,
  });

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  late final TextEditingController _nameController;
  late final TextEditingController _shortDescriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _skuController;

  XFile? _pickedThumbnail;
  String? _existingThumbnailUrl;
  int? _resolvedCategoryId;
  bool _isSubmitting = false;

  bool get isUpdate => widget.productDetails != null;

  @override
  void initState() {
    super.initState();
    final details = widget.productDetails;
    _nameController = TextEditingController(text: details?.name ?? '');
    _shortDescriptionController = TextEditingController(
      text: details?.shortDescription ?? '',
    );
    _priceController = TextEditingController(
      text:
          details != null
              ? (details.price % 1 == 0
                  ? details.price.toInt().toString()
                  : details.price.toString())
              : '',
    );
    _skuController = TextEditingController(
      text: (details != null && details.code > 0) ? details.code.toString() : '',
    );
    _existingThumbnailUrl = details?.thumbnail;

    if (widget.productMetaData != null &&
        widget.productMetaData!.category.isNotEmpty &&
        widget.productMetaData!.category.first.id > 0) {
      _resolvedCategoryId = widget.productMetaData!.category.first.id;
    } else if (details != null && details.category.id > 0) {
      _resolvedCategoryId = details.category.id;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prefetchCategoryInBackground();
    });
  }

  Future<void> _prefetchCategoryInBackground() async {
    if (_resolvedCategoryId != null && _resolvedCategoryId! > 0) return;
    final fetchedId = await ref
        .read(productServiceProvider)
        .fetchFirstAvailableCategoryId();
    if (mounted && fetchedId != null && fetchedId > 0) {
      _resolvedCategoryId = fetchedId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortDescriptionController.dispose();
    _priceController.dispose();
    _skuController.dispose();
    super.dispose();
  }

  String _generateNumericSku() {
    final random = Random();
    final number = 10000000 + random.nextInt(89999999);
    return number.toString();
  }

  Future<int> _ensureCategoryId() async {
    if (_resolvedCategoryId != null && _resolvedCategoryId! > 0) {
      return _resolvedCategoryId!;
    }
    final cachedMeta = ref.read(productMetaDataNotifierProvider).valueOrNull;
    if (cachedMeta != null &&
        cachedMeta.category.isNotEmpty &&
        cachedMeta.category.first.id > 0) {
      _resolvedCategoryId = cachedMeta.category.first.id;
      return _resolvedCategoryId!;
    }
    final fetched = await ref
        .read(productServiceProvider)
        .fetchFirstAvailableCategoryId();
    if (fetched != null && fetched > 0) {
      _resolvedCategoryId = fetched;
      return fetched;
    }
    if (widget.productDetails != null &&
        widget.productDetails!.category.id > 0) {
      return widget.productDetails!.category.id;
    }
    return 1;
  }

  Future<void> _submitProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final hasExistingThumb =
        _existingThumbnailUrl != null && _existingThumbnailUrl!.trim().isNotEmpty;
    if (!isUpdate && _pickedThumbnail == null) {
      GlobalFunction.showCustomSnackbar(
        message: S.of(context).pleaseUploadThumbnail,
        isSuccess: false,
      );
      return;
    }
    if (isUpdate && _pickedThumbnail == null && !hasExistingThumb) {
      GlobalFunction.showCustomSnackbar(
        message: S.of(context).pleaseUploadThumbnail,
        isSuccess: false,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
    });

    try {
      final categoryId = await _ensureCategoryId();

      String skuCode = _skuController.text.trim();
      final digitsOnly = skuCode.replaceAll(RegExp(r'[^\d]'), '');
      if (digitsOnly.length < 5) {
        skuCode = _generateNumericSku();
        _skuController.text = skuCode;
      } else {
        skuCode =
            digitsOnly.length > 25 ? digitsOnly.substring(0, 25) : digitsOnly;
      }

      final shortDesc = _shortDescriptionController.text.trim();
      final unitValue =
          (widget.productDetails?.unit?.name.trim().isNotEmpty == true)
              ? widget.productDetails!.unit!.name.trim()
              : 'قطعة';

      final Map<String, dynamic> payload = {
        'name': _nameController.text.trim(),
        'short_description': shortDesc,
        'description': shortDesc,
        'price': _priceController.text.trim(),
        'discount_price': '0',
        'quantity': '9999',
        'min_order_quantity': '1',
        'min_order_qty': '1',
        'unit': unitValue,
        'code': skuCode,
        'category': categoryId,
        'categories': [categoryId],
        'thumbnail_image': _pickedThumbnail,
        if (isUpdate && _existingThumbnailUrl != null)
          'existing_thumbnail_url': _existingThumbnailUrl,
      };

      final List<dynamic> result;
      if (isUpdate) {
        result = await ref
            .read(updateProductNotifierProvider.notifier)
            .updateProduct(
              productId: widget.productDetails!.id,
              data: payload,
            );
      } else {
        result = await ref
            .read(addProductNotifierProvider.notifier)
            .addProduct(data: payload);
      }

      final bool success = result[0] == true;
      final String message = (result[1] ?? '').toString();

      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });

      GlobalFunction.showCustomSnackbar(
        message: message,
        isSuccess: success,
      );

      if (success) {
        final returnedProduct =
            result.length > 2 && result[2] is Product
                ? result[2] as Product
                : null;
        if (returnedProduct != null) {
          ref
              .read(getProductsNotifierProvider.notifier)
              .prependOrUpdateProduct(returnedProduct);
        }
        await ref
            .read(getProductsNotifierProvider.notifier)
            .getProducts(page: 1, limit: 20);
        if (isUpdate) {
          await ref
              .read(getProductDetailsNotifierProvider.notifier)
              .getProductDetails(productId: widget.productDetails!.id);
        } else {
          ref.invalidate(profileDetailsServiceProvider);
        }
        if (mounted) {
          if (context.canPop()) {
            context.pop(true);
          } else {
            context.go(Routes.productsScreen);
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      GlobalFunction.showCustomSnackbar(
        message: e.toString(),
        isSuccess: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isLoading =
        _isSubmitting ||
        ref.watch(addProductNotifierProvider).isLoading ||
        ref.watch(updateProductNotifierProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(isUpdate ? s.updateProduct : s.addProduct),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        color: colors(context).containerColor,
        child:
            isLoading
                ? SizedBox(
                  height: 50.h,
                  child: const Center(child: CircularProgressIndicator()),
                )
                : CustomButton(
                  buttonName: isUpdate ? s.save : s.submit,
                  onTap: _submitProduct,
                ),
      ),
      body: FormBuilder(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: colors(context).containerColor,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Main Product Image
                _buildMainThumbnailSection(context),
                Gap(20.h),

                // 2. Product Name (Mandatory)
                CustomTextFormField(
                  name: 'product_name',
                  showName: true,
                  isRequired: true,
                  controller: _nameController,
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  hintText: s.enterProductName,
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(
                      errorText: s.fieldIsRequired,
                    ),
                    FormBuilderValidators.maxLength(191),
                  ]),
                ).withCustomLabel(context, s.productName, isRequired: true),
                Gap(18.h),

                // 3. Short Description (Mandatory)
                _buildFieldLabel(context, s.shortDescription, isRequired: true),
                Gap(8.h),
                FormBuilderTextField(
                  name: 'short_description',
                  controller: _shortDescriptionController,
                  minLines: 3,
                  maxLines: 3,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  style: AppTextStyle(
                    context: context,
                  ).text14B700.copyWith(fontWeight: FontWeight.w500),
                  decoration: GlobalFunction.inputDecoration(
                    hintText: s.enterProductDescription,
                    widget: null,
                    context: context,
                  ),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(
                      errorText: s.fieldIsRequired,
                    ),
                    FormBuilderValidators.maxLength(
                      191,
                      errorText: s.shortDescMaxError,
                    ),
                  ]),
                ),
                Gap(18.h),

                // 4. Product Price (SAR) (Mandatory)
                _buildFieldLabel(
                  context,
                  '${s.productPrice} (${s.currencySymbol})',
                  isRequired: true,
                ),
                Gap(8.h),
                FormBuilderTextField(
                  name: 'price',
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  style: AppTextStyle(
                    context: context,
                  ).text14B700.copyWith(fontWeight: FontWeight.w500),
                  decoration: GlobalFunction.inputDecoration(
                    hintText: '0.00',
                    context: context,
                    widget: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                      child: Text(
                        s.currencySymbol,
                        style: AppTextStyle(context: context).text14B700
                            .copyWith(color: colors(context).primaryColor),
                      ),
                    ),
                  ),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(
                      errorText: s.fieldIsRequired,
                    ),
                    FormBuilderValidators.numeric(
                      errorText: s.invalidAmount,
                    ),
                  ]),
                ),
                Gap(18.h),

                // 5. Product SKU / Barcode (Optional + Auto-generate button)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildFieldLabel(
                      context,
                      s.productSku,
                      isRequired: false,
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        setState(() {
                          _skuController.text = _generateNumericSku();
                        });
                      },
                      icon: Icon(
                        Icons.autorenew_rounded,
                        size: 16.sp,
                        color: colors(context).primaryColor,
                      ),
                      label: Text(
                        s.generateCode,
                        style: AppTextStyle(context: context).text12B700
                            .copyWith(color: colors(context).primaryColor),
                      ),
                    ),
                  ],
                ),
                Gap(8.h),
                FormBuilderTextField(
                  name: 'code',
                  controller: _skuController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  style: AppTextStyle(
                    context: context,
                  ).text14B700.copyWith(fontWeight: FontWeight.w500),
                  decoration: GlobalFunction.inputDecoration(
                    hintText: '12345678',
                    widget: null,
                    context: context,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(
    BuildContext context,
    String title, {
    required bool isRequired,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppTextStyle(context: context).text16B400),
        if (isRequired) ...[
          Gap(4.w),
          const Icon(Icons.star, size: 10, color: Colors.red),
        ],
      ],
    );
  }

  Widget _buildMainThumbnailSection(BuildContext context) {
    final s = S.of(context);
    final hasPicked = _pickedThumbnail != null;
    final hasExisting =
        _existingThumbnailUrl != null &&
        _existingThumbnailUrl!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(context, s.thumbnailImage, isRequired: true),
        Gap(10.h),
        GestureDetector(
          onTap: () async {
            final picked = await GlobalFunction.pickImageFromGallery();
            if (picked != null && mounted) {
              setState(() {
                _pickedThumbnail = picked;
              });
            }
          },
          child: DottedBorder(
            color: colors(context).primaryColor!.withValues(alpha: 0.45),
            strokeWidth: 1.5,
            dashPattern: const [6, 4],
            borderType: BorderType.RRect,
            radius: Radius.circular(12.r),
            child: Container(
              height: 160.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors(context).accentColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              clipBehavior: Clip.antiAlias,
              child:
                  hasPicked
                      ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(
                            File(_pickedThumbnail!.path),
                            fit: BoxFit.cover,
                          ),
                          _buildChangeImageOverlay(context),
                        ],
                      )
                      : hasExisting
                          ? Stack(
                            fit: StackFit.expand,
                            children: [
                              CachedNetworkImage(
                                imageUrl: _existingThumbnailUrl!,
                                fit: BoxFit.cover,
                                errorWidget:
                                    (_, __, ___) => _buildUploadPlaceholder(
                                      context,
                                    ),
                              ),
                              _buildChangeImageOverlay(context),
                            ],
                          )
                          : _buildUploadPlaceholder(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadPlaceholder(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          Assets.svg.gallery,
          height: 36.h,
          width: 36.w,
          colorFilter: ColorFilter.mode(
            colors(context).primaryColor!,
            BlendMode.srcIn,
          ),
        ),
        Gap(8.h),
        Text(
          S.of(context).uploadImage,
          style: AppTextStyle(context: context).text14B700.copyWith(
            color: colors(context).primaryColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildChangeImageOverlay(BuildContext context) {
    return PositionedDirectional(
      bottom: 8.h,
      end: 8.w,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppStaticColor.black.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.camera_alt_outlined, size: 15.sp, color: Colors.white),
            Gap(4.w),
            Text(
              S.of(context).uploadImage,
              style: AppTextStyle(context: context).text12B700.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension _LabeledFieldExt on CustomTextFormField {
  Widget withCustomLabel(
    BuildContext context,
    String label, {
    required bool isRequired,
  }) {
    return CustomTextFormField(
      name: label,
      controller: controller,
      textInputType: textInputType,
      textInputAction: textInputAction,
      validator: validator,
      hintText: hintText,
      isRequired: isRequired,
    );
  }
}
