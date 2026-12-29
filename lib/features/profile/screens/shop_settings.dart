import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/common/providers/common_provider.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_button.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_text_field.dart';
import 'package:razin_commerce_seller_flutter/features/profile/models/profile_details.dart';
import 'package:razin_commerce_seller_flutter/features/profile/models/shop_settings_update_model.dart';
import 'package:razin_commerce_seller_flutter/features/profile/providers/profile_provider.dart';
import 'package:razin_commerce_seller_flutter/features/profile/widgets/custom_date_picker.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class ShopSettingsScreen extends ConsumerStatefulWidget {
  final UserAccountDetails userAccountDetails;
  const ShopSettingsScreen({super.key, required this.userAccountDetails});

  @override
  ConsumerState<ShopSettingsScreen> createState() => _ShopSettingsScreenState();
}

class _ShopSettingsScreenState extends ConsumerState<ShopSettingsScreen> {
  late final TextEditingController _minDeliveryTimeController;
  late final TextEditingController _maxDeliveryTimeController;
  late final TextEditingController _deliveryChargeController;
  late final TextEditingController _openingTimeController;
  late final TextEditingController _closingTimeController;
  late final TextEditingController _orderPrefixController;
  late final TextEditingController _minimumOrderAmountController;
  late final GlobalKey<FormBuilderState> _formKey;

  TimeOfDay _openTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _closeTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    final hive = ref.read(hiveServiceProvider);
    final (minMinutes, maxMinutes) = hive.getDeliveryMinutesRange(
      serverEstimatedText: widget.userAccountDetails.shop.estimatedDeliveryTime,
    );
    final savedCharge = hive.getDeliveryCharge(
      fallback: widget.userAccountDetails.shop.deliveryCharge ?? 0.0,
    );

    _minDeliveryTimeController = TextEditingController(
      text: minMinutes.toString(),
    );
    _maxDeliveryTimeController = TextEditingController(
      text: maxMinutes.toString(),
    );
    _deliveryChargeController = TextEditingController(
      text:
          savedCharge % 1 == 0
              ? savedCharge.toInt().toString()
              : savedCharge.toString(),
    );
    _openingTimeController = TextEditingController(
      text:
          formatTimeOfDay(
            stringToTimeOfDay(widget.userAccountDetails.shop.openTime),
          )[0],
    );
    _closingTimeController = TextEditingController(
      text:
          formatTimeOfDay(
            stringToTimeOfDay(widget.userAccountDetails.shop.closeTime),
          )[0],
    );
    _orderPrefixController = TextEditingController(
      text: widget.userAccountDetails.shop.prefix,
    );
    final minOrderAmt = widget.userAccountDetails.shop.minOrderAmount;
    _minimumOrderAmountController = TextEditingController(
      text:
          minOrderAmt % 1 == 0
              ? minOrderAmt.toInt().toString()
              : minOrderAmt.toString(),
    );
    _formKey = GlobalKey<FormBuilderState>();
  }

  @override
  void dispose() {
    _minDeliveryTimeController.dispose();
    _maxDeliveryTimeController.dispose();
    _deliveryChargeController.dispose();
    _openingTimeController.dispose();
    _closingTimeController.dispose();
    _orderPrefixController.dispose();
    _minimumOrderAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildBottomNavigationBar(),
      appBar: AppBar(title: Text(S.of(context).shopSettings)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Container(
      margin: EdgeInsets.only(top: 16.h),
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      color: colors(context).containerColor,
      child: FormBuilder(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextFormField(
                name: S.of(context).deliveryPriceSar,
                textInputType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                controller: _deliveryChargeController,
                isRequired: true,
                textInputAction: TextInputAction.next,
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(
                    errorText:
                        '${S.of(context).deliveryPriceSar} ${S.of(context).isRequired}',
                  ),
                  FormBuilderValidators.numeric(
                    errorText: S.of(context).invalidAmount,
                  ),
                ]),
                hintText: S.of(context).enterDeliveryPrice,
              ),
              Gap(20.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: CustomTextFormField(
                      name: S.of(context).minDeliveryTimeMinutes,
                      textInputType: TextInputType.number,
                      controller: _minDeliveryTimeController,
                      isRequired: true,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        final trimmed = (value ?? '').trim();
                        if (trimmed.isEmpty) {
                          return '${S.of(context).minDeliveryTimeMinutes} ${S.of(context).isRequired}';
                        }
                        final parsed = int.tryParse(trimmed);
                        if (parsed == null || parsed < 1) {
                          return S.of(context).mustBeNumber;
                        }
                        return null;
                      },
                      hintText: '15',
                    ),
                  ),
                  Gap(12.w),
                  Flexible(
                    child: CustomTextFormField(
                      name: S.of(context).maxDeliveryTimeMinutes,
                      textInputType: TextInputType.number,
                      controller: _maxDeliveryTimeController,
                      isRequired: true,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        final trimmed = (value ?? '').trim();
                        if (trimmed.isEmpty) {
                          return '${S.of(context).maxDeliveryTimeMinutes} ${S.of(context).isRequired}';
                        }
                        final parsedMax = int.tryParse(trimmed);
                        if (parsedMax == null || parsedMax < 1) {
                          return S.of(context).mustBeNumber;
                        }
                        final parsedMin = int.tryParse(
                          _minDeliveryTimeController.text.trim(),
                        );
                        if (parsedMin != null && parsedMax < parsedMin) {
                          return S.of(context).maxMustBeGreaterOrEqualMin;
                        }
                        return null;
                      },
                      hintText: '20',
                    ),
                  ),
                ],
              ),
              Gap(20.h),
              Row(
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: () => _selectTime(context, true),
                      child: CustomTextFormField(
                        readOnly: true,
                        name: S.of(context).openingTime,
                        textInputType: TextInputType.text,
                        controller: _openingTimeController,
                        isRequired: true,
                        textInputAction: TextInputAction.next,
                        validator: FormBuilderValidators.required(
                          errorText:
                              '${S.of(context).openingTime} ${S.of(context).isRequired}',
                        ),
                        hintText: S.of(context).openingTime,
                      ),
                    ),
                  ),
                  const Gap(20),
                  Flexible(
                    child: GestureDetector(
                      onTap: () => _selectTime(context, false),
                      child: CustomTextFormField(
                        readOnly: true,
                        name: S.of(context).closingTime,
                        textInputType: TextInputType.text,
                        isRequired: true,
                        controller: _closingTimeController,
                        textInputAction: TextInputAction.next,
                        validator: FormBuilderValidators.required(
                          errorText:
                              '${S.of(context).closingTime} ${S.of(context).isRequired}',
                        ),
                        hintText: S.of(context).closingTime,
                      ),
                    ),
                  ),
                ],
              ),
              Gap(20.h),
              CustomTextFormField(
                name: S.of(context).minOrderAmount,
                textInputType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                controller: _minimumOrderAmountController,
                textInputAction: TextInputAction.done,
                validator: (v) {
                  final trimmed = (v ?? '').trim();
                  if (trimmed.isEmpty) return null;
                  final parsed = double.tryParse(trimmed);
                  if (parsed == null || parsed < 0 || parsed > 99999) {
                    return S.of(context).invalidAmount;
                  }
                  return null;
                },
                hintText: S.of(context).minOrderAmount,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectTime(BuildContext context, bool isOpeningTime) async {
    await showModalBottomSheet(
      isDismissible: false,
      backgroundColor: Colors.transparent,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16.w,
          ).copyWith(bottom: 20.h),
          child: CustomTimePicker(
            title:
                isOpeningTime
                    ? S.of(context).openingTime
                    : S.of(context).closingTime,
            isAM:
                isOpeningTime
                    ? formatTimeOfDay(
                          stringToTimeOfDay(_openingTimeController.text),
                        )[2] ==
                        'AM'
                    : formatTimeOfDay(
                          stringToTimeOfDay(_closingTimeController.text),
                        )[2] ==
                        'PM',
            initialTime:
                isOpeningTime
                    ? formatTimeOfDay(
                      stringToTimeOfDay(_openingTimeController.text),
                    )[1]
                    : formatTimeOfDay(
                      stringToTimeOfDay(_closingTimeController.text),
                    )[1],
            onTimeChanged: (time, isAM) {
              if (isOpeningTime) {
                _openTime = time;
                _openingTimeController.text = _openTime.format(context);
              } else {
                _closeTime = time;
                _closingTimeController.text = _closeTime.format(context);
              }
            },
          ),
        );
      },
    );
  }

  List<dynamic> formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final minute = time.minute.toString().padLeft(2, '0');
    return [
      '$hour:$minute $period',
      TimeOfDay(hour: hour, minute: int.parse(minute)),
      period,
    ];
  }

  TimeOfDay stringToTimeOfDay(String time) {
    try {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1].split(' ')[0]);
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return const TimeOfDay(hour: 8, minute: 0);
    }
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      height: 86.h,
      color: colors(context).containerColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Consumer(
        builder: (context, ref, _) {
          return ref.watch(shopSettingsServiceProvider)
              ? const Center(child: CircularProgressIndicator())
              : CustomButton(
                buttonName: S.of(context).update,
                onTap: () async {
                  if (_formKey.currentState!.validate()) {
                    final minMin =
                        int.tryParse(_minDeliveryTimeController.text.trim()) ??
                        15;
                    final maxMin =
                        int.tryParse(_maxDeliveryTimeController.text.trim()) ??
                        minMin;
                    final safeMax = maxMin >= minMin ? maxMin : minMin;
                    final deliveryTimeRangeText = '$minMin-$safeMax';

                    final parsedCharge =
                        double.tryParse(
                          _deliveryChargeController.text.trim(),
                        ) ??
                        0.0;

                    await ref
                        .read(hiveServiceProvider)
                        .saveDeliverySettings(
                          deliveryCharge: parsedCharge,
                          estimatedDeliveryTime: deliveryTimeRangeText,
                          minDeliveryMinutes: minMin,
                          maxDeliveryMinutes: safeMax,
                        );

                    final prefixText = _orderPrefixController.text.trim();
                    final safePrefix =
                        prefixText.length == 2
                            ? prefixText
                            : (prefixText.length > 2
                                ? prefixText.substring(0, 2)
                                : 'QW');

                    final ShopSettingsUpdateModel model =
                        ShopSettingsUpdateModel(
                          openingTime: _openingTimeController.text,
                          closingTime: _closingTimeController.text,
                          offDays:
                              widget.userAccountDetails.shop.offDay ?? const [],
                          orderPrefix: safePrefix,
                          minimumOrderAmount:
                              _minimumOrderAmountController.text.trim(),
                          estimatedDeliveryTime: deliveryTimeRangeText,
                          deliveryCharge: parsedCharge,
                        );
                    final response = await ref
                        .read(shopSettingsServiceProvider.notifier)
                        .updateShopSettings(model: model);

                    if (response.status) {
                      ref.invalidate(profileDetailsServiceProvider);
                    }
                    if (!context.mounted) return;
                    GlobalFunction.showCustomSnackbar(
                      message:
                          response.message.isNotEmpty
                              ? response.message
                              : S.of(context).deliveryInfoSavedSuccess,
                      isSuccess: response.status,
                    );
                  }
                },
              );
        },
      ),
    );
  }
}
