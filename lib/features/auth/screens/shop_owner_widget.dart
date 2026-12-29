import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/common/providers/common_provider.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_text_field.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class ShopOwnerWidget extends StatelessWidget {
  const ShopOwnerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _buildBody());
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Gap(8.h),
          _buildInfoFormWidget(),
          Gap(8.h),
          _buildTermsAndConditionsWidget(),
          Gap(8.h),
        ],
      ),
    );
  }

  Widget _buildInfoFormWidget() {
    return Consumer(
      builder: (context, ref, _) {
        final maseterDataModel =
            ref.watch(commonServiceProvider.notifier).masterModel;
        final bool phoneRequired =
            maseterDataModel?.data.phoneRequired ?? true;
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          color: colors(GlobalFunction.navigatorKey.currentContext).light,
          child: FormBuilder(
            key: ref.read(shopOwnerFormKey),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      flex: 1,
                      child: CustomTextFormField(
                        name: S.of(context).firstName,
                        textInputType: TextInputType.text,
                        isRequired: true,
                        controller: ref.watch(firstNameController),
                        textInputAction: TextInputAction.next,
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                            errorText: S.of(context).nameIsRequired,
                          ),
                        ]),
                        hintText: S.of(context).enterFirstName,
                      ),
                    ),
                    Gap(16.w),
                    Flexible(
                      flex: 1,
                      child: CustomTextFormField(
                        name: S.of(context).lastName,
                        textInputType: TextInputType.text,
                        isRequired: true,
                        controller: ref.watch(lastNameController),
                        textInputAction: TextInputAction.next,
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                            errorText: S.of(context).lastNameIsRequired,
                          ),
                        ]),
                        hintText: S.of(context).enterLastName,
                      ),
                    ),
                  ],
                ),
                Gap(14.h),
                CustomTextFormField(
                  name: S.of(context).phoneNumber,
                  textInputType: TextInputType.phone,
                  isRequired: phoneRequired,
                  controller: ref.watch(phoneController),
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  validator: (value) =>
                      GlobalFunction.validateSaudiMobileNumber(
                        value,
                        context: context,
                        isRequired: phoneRequired,
                      ),
                  hintText: S.of(context).enterPhoneNumber,
                ),
                Gap(20.h),
                CustomTextFormField(
                  name: S.of(context).email,
                  textInputType: TextInputType.text,
                  isRequired: true,
                  controller: ref.watch(emailController),
                  textInputAction: TextInputAction.next,
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(
                      errorText: S.of(context).emailIsRequired,
                    ),
                    FormBuilderValidators.email(
                      errorText: S.of(context).invalidEmail,
                    ),
                  ]),
                  hintText: S.of(context).enterEmail,
                ),
                Gap(20.h),
                Row(
                  children: [
                    Flexible(
                      flex: 1,
                      child: _buildCustomDropDown(
                        context: GlobalFunction.navigatorKey.currentContext!,
                        name: S.of(context).gender,
                        hintText: S.of(context).select,
                        widget: null,
                        isRequired: true,
                        initialValue: ref.watch(selectedGender),
                        onChanged:
                            (v) => ref.read(selectedGender.notifier).state = v,
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                            errorText: S.of(context).genderIsRequired,
                          ),
                        ]),
                        items: [
                          DropdownMenuItem(
                            value: 'Male',
                            child: Text(S.of(context).male),
                          ),
                          DropdownMenuItem(
                            value: 'Female',
                            child: Text(S.of(context).female),
                          ),
                        ],
                      ),
                    ),
                    Gap(16.w),
                    Flexible(
                      flex: 1,
                      child: GestureDetector(
                        onTap:
                            () => GlobalFunction.pickDate(
                              context: context,
                            ).then(
                              (dateOfBirth) =>
                                  dateOfBirth != null
                                      ? ref.read(dateOfBirthController).text =
                                          dateOfBirth.toString()
                                      : null,
                            ),
                        child: CustomTextFormField(
                          readOnly: true,
                          name: S.of(context).dateOfBirth,
                          textInputType: TextInputType.text,
                          isRequired: true,
                          controller: ref.watch(dateOfBirthController),
                          textInputAction: TextInputAction.next,
                          widget: const Icon(Icons.calendar_month),
                          validator: FormBuilderValidators.compose([
                            FormBuilderValidators.required(
                              errorText: S.of(context).dateIsRequired,
                            ),
                          ]),
                          hintText: 'yyyy/mm/dd',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTermsAndConditionsWidget() {
    return Consumer(
      builder: (context, ref, _) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          color: colors(GlobalFunction.navigatorKey.currentContext).light,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Checkbox(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5.r),
                ),
                visualDensity: VisualDensity.compact,
                value: ref.watch(isAcceptTermsAndConditions),
                onChanged: (value) {
                  ref.read(isAcceptTermsAndConditions.notifier).state = value!;
                },
              ),
              Gap(5.w),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: S.of(context).iAcceptAndAgree,
                        style: AppTextStyle(context: context).text14B400,
                      ),
                      TextSpan(
                        text: S.of(context).termsAndConditions,
                        style: AppTextStyle(
                          context: context,
                        ).text14B400.copyWith(
                          color:
                              colors(
                                GlobalFunction.navigatorKey.currentContext,
                              ).primaryColor,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      TextSpan(
                        text: S.of(context).andText,
                        style: AppTextStyle(context: context).text14B400,
                      ),
                      TextSpan(
                        text: '${S.of(context).privacyPolicy} ',
                        style: AppTextStyle(
                          context: context,
                        ).text14B400.copyWith(
                          color:
                              colors(
                                GlobalFunction.navigatorKey.currentContext,
                              ).primaryColor,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      TextSpan(
                        text: ' ${S.of(context).appName} ',
                        style: AppTextStyle(context: context).text14B400,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCustomDropDown({
    required String name,
    required List<DropdownMenuItem<dynamic>> items,
    required String hintText,
    required Widget? widget,
    required bool isRequired,
    required dynamic initialValue,
    required BuildContext context,
    required void Function(dynamic)? onChanged,
    required String? Function(dynamic)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(name, style: AppTextStyle(context: context).text16B400),
            Visibility(
              visible: isRequired,
              child: const Icon(Icons.star, size: 10, color: Colors.red),
            ),
          ],
        ),
        Gap(12.h),
        FormBuilderDropdown(
          name: name,
          items: items,
          initialValue: initialValue,
          dropdownColor: colors(context).light,
          onChanged: onChanged,
          icon: const Icon(Icons.keyboard_arrow_down),
          style: AppTextStyle(context: context).text16B400,
          decoration: GlobalFunction.inputDecoration(
            hintText: hintText,
            widget: widget,
            context: context,
          ),
          validator: validator,
        ),
      ],
    );
  }
}

final firstNameController = Provider<TextEditingController>((ref) {
  final controller = TextEditingController();

  ref.onDispose(() {
    controller.dispose();
  });
  return controller;
});
final lastNameController = Provider<TextEditingController>((ref) {
  final controller = TextEditingController();

  ref.onDispose(() {
    controller.dispose();
  });
  return controller;
});
final phoneController = Provider<TextEditingController>((ref) {
  final controller = TextEditingController();

  ref.onDispose(() {
    controller.dispose();
  });
  return controller;
});
final emailController = Provider<TextEditingController>((ref) {
  final controller = TextEditingController();

  ref.onDispose(() {
    controller.dispose();
  });
  return controller;
});
final dateOfBirthController = Provider<TextEditingController>((ref) {
  final controller = TextEditingController();

  ref.onDispose(() {
    controller.dispose();
  });
  return controller;
});

final selectedProfileImage = StateProvider<XFile?>((ref) => null);
final selectedGender = StateProvider<String?>((ref) => null);
final isGalleryChosen = StateProvider<bool?>((ref) => null);
final isAcceptTermsAndConditions = StateProvider<bool>((ref) => false);
final shopOwnerFormKey = Provider<GlobalKey<FormBuilderState>>(
  (ref) => GlobalKey<FormBuilderState>(),
);
