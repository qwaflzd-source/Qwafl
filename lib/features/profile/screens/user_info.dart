import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_button.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_text_field.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/saudi_phone_prefix.dart';
import 'package:razin_commerce_seller_flutter/features/profile/models/profile_details.dart';
import 'package:razin_commerce_seller_flutter/features/profile/models/user_info_update_model.dart';
import 'package:razin_commerce_seller_flutter/features/profile/providers/profile_provider.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class UserInfoScreen extends ConsumerStatefulWidget {
  final UserAccountDetails userInfo;
  const UserInfoScreen({super.key, required this.userInfo});

  @override
  ConsumerState<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends ConsumerState<UserInfoScreen> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final GlobalKey<FormBuilderState> _formKey;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormBuilderState>();
    _firstNameController = TextEditingController(
      text: widget.userInfo.firstName,
    );
    _phoneController = TextEditingController(
      text: GlobalFunction.normalizeSaudiLocalMobile(widget.userInfo.phone),
    );
    _emailController = TextEditingController(text: widget.userInfo.email);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _formKey.currentState?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildBottomNavigationBar(),
      appBar: AppBar(title: Text(S.of(context).userInfo)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Container(
      margin: EdgeInsets.only(top: 16.h),
      width: double.infinity,
      color: colors(context).containerColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: SingleChildScrollView(
        child: FormBuilder(
          key: _formKey,
          child: Column(
            children: [
              CustomTextFormField(
                name: S.of(context).fullName,
                textInputType: TextInputType.text,
                isRequired: true,
                controller: _firstNameController,
                textInputAction: TextInputAction.next,
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(
                    errorText:
                        '${S.of(context).fullName} ${S.of(context).isRequired}',
                  ),
                ]),
                hintText: S.of(context).enterFullName,
              ),
              Gap(20.h),
              CustomTextFormField(
                name: S.of(context).phoneNumber,
                textInputType: TextInputType.phone,
                isRequired: true,
                controller: _phoneController,
                textInputAction: TextInputAction.next,
                prefixwidget: const SaudiPhonePrefixWidget(),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (value) => GlobalFunction.validateSaudiMobileNumber(
                  value,
                  context: context,
                  isRequired: true,
                ),
                hintText: S.of(context).enterPhoneNumber,
              ),
              Gap(20.h),
              CustomTextFormField(
                readOnly: true,
                name: S.of(context).email,
                isRequired: true,
                fillColor: colors(context).accentColor,
                textInputType: TextInputType.emailAddress,
                controller: _emailController,
                textInputAction: TextInputAction.done,
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(
                    errorText:
                        '${S.of(context).email} ${S.of(context).isRequired}',
                  ),
                ]),
                hintText: S.of(context).enterEmail,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      height: 86.h,
      color: colors(context).containerColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child:
          ref.watch(userInfoUpdateServiceProvider)
              ? const Center(child: CircularProgressIndicator())
              : CustomButton(
                buttonName: S.of(context).update,
                onTap: () {
                  if (_formKey.currentState!.validate()) {
                    final UserInfoUpdateMode model = UserInfoUpdateMode(
                      firstName: _firstNameController.text.trim(),
                      lastName: widget.userInfo.lastName ?? '',
                      phone: _phoneController.text.trim(),
                      email: _emailController.text.trim(),
                      gender:
                          (widget.userInfo.gender == 'Female' ||
                                  widget.userInfo.gender == 'Male')
                              ? widget.userInfo.gender
                              : 'Male',
                      dateOfBirth: widget.userInfo.dateOfBirth ?? '',
                    );
                    ref
                        .read(userInfoUpdateServiceProvider.notifier)
                        .updateUserInfo(model: model, image: null)
                        .then((response) {
                          if (response.status) {
                            ref.invalidate(profileDetailsServiceProvider);
                          }
                          GlobalFunction.showCustomSnackbar(
                            message: response.message,
                            isSuccess: response.status,
                          );
                        });
                  }
                },
              ),
    );
  }
}
