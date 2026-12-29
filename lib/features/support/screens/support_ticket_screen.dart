import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_button.dart';
import 'package:razin_commerce_seller_flutter/features/common/widgets/custom_text_field.dart';
import 'package:razin_commerce_seller_flutter/features/support/providers/support_provider.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/api_client.dart';
import 'package:razin_commerce_seller_flutter/config/app_constants.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

class SupportTicketScreen extends ConsumerStatefulWidget {
  const SupportTicketScreen({super.key});

  @override
  ConsumerState<SupportTicketScreen> createState() => _SupportTicketScreenState();
}

class _SupportTicketScreenState extends ConsumerState<SupportTicketScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  final _issueTypeController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  XFile? _attachment;
  bool _isLoading = false;
  List<String> _issueTypes = [];

  @override
  void initState() {
    super.initState();
    _loadIssueTypes();
  }

  Future<void> _loadIssueTypes() async {
    try {
      final response = await ref.read(apiClientProvider).get(
        AppConstants.ticketIssueTypes,
      );
      if (response.statusCode == 200) {
        final types = response.data['data'] as List?;
        if (types != null) {
          setState(() {
            _issueTypes = types
                .map((t) => t['name']?.toString() ?? '')
                .where((n) => n.isNotEmpty)
                .toList();
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _pickAttachment() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _attachment = image);
    }
  }

  Future<void> _submitTicket() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final formData = dio.FormData.fromMap({
        'issue_type': _issueTypeController.text.trim(),
        'subject': _subjectController.text.trim(),
        'message': _messageController.text.trim(),
        'email': ref.read(supportUserEmailProvider),
        if (_attachment != null)
          'attachments[]': await dio.MultipartFile.fromFile(_attachment!.path),
      });

      final response = await ref.read(apiClientProvider).post(
        AppConstants.createSupportTicket,
        data: formData,
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).ticketCreatedSuccess),
            backgroundColor: const Color(0xFF2ECC71),
          ),
        );
        Navigator.pop(context);
      } else {
        final msg = response.data?['message']?.toString() ?? '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg.isNotEmpty ? msg : S.of(context).toggleFailed),
            backgroundColor: const Color(0xFFE74C3C),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).toggleFailed),
            backgroundColor: const Color(0xFFE74C3C),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _issueTypeController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStaticColor.white,
      appBar: AppBar(
        title: Text(S.of(context).supportTicket),
        backgroundColor: AppStaticColor.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppStaticColor.black),
        titleTextStyle: AppTextStyle(context: context).text16B700.copyWith(
          color: AppStaticColor.black,
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: FormBuilder(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.of(context).issueType,
                style: AppTextStyle(context: context).text14B700,
              ),
              Gap(6.h),
              if (_issueTypes.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _issueTypeController.text.isEmpty
                      ? null
                      : _issueTypeController.text,
                  decoration: InputDecoration(
                    hintText: S.of(context).selectIssueType,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  items: _issueTypes.map((type) {
                    return DropdownMenuItem(value: type, child: Text(type));
                  }).toList(),
                  onChanged: (v) => _issueTypeController.text = v ?? '',
                  validator: FormBuilderValidators.required(
                    errorText: S.of(context).fieldIsRequired,
                  ),
                )
              else
                CustomTextFormField(
                  name: S.of(context).issueType,
                  controller: _issueTypeController,
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  hintText: S.of(context).enterIssueType,
                  validator: FormBuilderValidators.required(
                    errorText: S.of(context).fieldIsRequired,
                  ),
                ),
              Gap(16.h),
              Text(
                S.of(context).subject,
                style: AppTextStyle(context: context).text14B700,
              ),
              Gap(6.h),
              CustomTextFormField(
                name: S.of(context).subject,
                controller: _subjectController,
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
                hintText: S.of(context).enterSubject,
                validator: (value) => null,
              ),
              Gap(16.h),
              Text(
                S.of(context).messageLabel,
                style: AppTextStyle(context: context).text14B700,
              ),
              Gap(6.h),
              CustomTextFormField(
                name: S.of(context).messageLabel,
                controller: _messageController,
                hintText: S.of(context).enterMessage,
                textInputType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                maxLines: 5,
                validator: FormBuilderValidators.required(
                  errorText: S.of(context).fieldIsRequired,
                ),
              ),
              Gap(16.h),
              Text(
                S.of(context).attachment,
                style: AppTextStyle(context: context).text14B700,
              ),
              Gap(6.h),
              GestureDetector(
                onTap: _pickAttachment,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppStaticColor.gray.withValues(alpha: 0.3)),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.attach_file, color: AppStaticColor.gray),
                      Gap(8.w),
                      Text(
                        _attachment != null
                            ? _attachment!.name
                            : S.of(context).chooseFile,
                        style: AppTextStyle(context: context).text14B400.copyWith(
                          color: _attachment != null
                              ? AppStaticColor.black
                              : AppStaticColor.gray,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              Gap(24.h),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButton(
                      buttonName: S.of(context).sendTicket,
                      onTap: _submitTicket,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
