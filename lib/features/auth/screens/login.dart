import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/routes.dart';
import 'package:razin_commerce_seller_flutter/features/auth/providers/auth_provider.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/app_logo.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_button.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_text_field.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/context_less_navigation.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/features/common/screens/scaffold_with_nav_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final emailController = TextEditingController();
  final passController = TextEditingController();
  GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStaticColor.white,
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Consumer(
        builder: (context, ref, _) {
          return FormBuilder(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Gap(24.h),
                  const AppLogo(),
                  Gap(80.h),
                  Text(
                    S.of(context).welcomeBack,
                    style: AppTextStyle(context: context).text24B700,
                  ),
                  Gap(24.h),
                  CustomTextFormField(
                    name: S.of(context).email,
                    textInputType: TextInputType.emailAddress,
                    controller: emailController,
                    textInputAction: TextInputAction.next,
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(
                        errorText: S.of(context).enterEmail,
                      ),
                      FormBuilderValidators.email(
                        errorText: S.of(context).invalidEmail,
                      ),
                    ]),
                    hintText: S.of(context).enterEmail,
                  ),
                  Gap(20.h),
                  Consumer(
                    builder: (context, ref, _) {
                      return CustomTextFormField(
                        obscureText: !ref.watch(passwordVisible),
                        name: S.of(context).password,
                        textInputType: TextInputType.text,
                        controller: passController,
                        textInputAction: TextInputAction.done,
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                            errorText: S.of(context).enterYourPassHere,
                          ),
                          FormBuilderValidators.minLength(
                            6,
                            errorText: S.of(context).passwordMustBe,
                          ),
                        ]),
                        hintText: S.of(context).enterPassword,
                        widget: IconButton(
                          onPressed: () {
                            ref.read(passwordVisible.notifier).state = !ref
                                .watch(passwordVisible);
                          },
                          icon: Icon(
                            ref.watch(passwordVisible)
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                      );
                    },
                  ),
                  Gap(16.h),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: GestureDetector(
                      onTap: () {
                        GoRouter.of(
                          GlobalFunction.navigatorKey.currentContext!,
                        ).push(Routes.forgotPassword);
                      },
                      child: Text(
                        S.of(context).forgotPassword,
                        style: AppTextStyle(context: context).text14B400,
                      ),
                    ),
                  ),
                  Gap(24.h),
                  ref.watch(authServiceProvider)
                      ? const Center(child: CircularProgressIndicator())
                      : CustomButton(
                          buttonName: S.of(context).login,
                          onTap: () {
                            if (formKey.currentState!.validate()) {
                              ref
                                  .read(authServiceProvider.notifier)
                                  .login(
                                    email: emailController.text.trim(),
                                    password: passController.text,
                                  )
                                  .then((response) {
                                    ref
                                        .read(selectedTabIndexProvider.notifier)
                                        .state = 0;
                                    return response.status
                                        ? navigateToOrders()
                                        : null;
                                  });
                            }
                          },
                        ),
                  Gap(16.h),
                  GestureDetector(
                    onTap: () async {
                      final uri = Uri.parse('https://qwafily.com/join');
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    },
                    child: Text.rich(
                      TextSpan(
                        text: S.of(context).wantToJoin + ' ',
                        style: AppTextStyle(context: context).text14B400,
                        children: [
                          TextSpan(
                            text: S.of(context).submitJoinRequest,
                            style: AppTextStyle(context: context).text14B700.copyWith(
                              color: AppStaticColor.primary,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void navigateToOrders() =>
      GoRouter.of(ContextLess.context).go(Routes.orders);
}

final passwordVisible = StateProvider<bool>((ref) => false);
