import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_constants.dart';
import 'package:razin_commerce_seller_flutter/config/app_text_style.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/features/common/providers/common_provider.dart';
import 'package:razin_commerce_seller_flutter/features/order/models/order_model.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';

class GlobalFunction {
  static void changeStatusBarTheme({required bool isDark}) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: isDark ? AppStaticColor.black : AppStaticColor.white,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
    );
  }

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static BuildContext get context => navigatorKey.currentState!.context;

  static String currentLocaleCode([BuildContext? ctx]) {
    try {
      if (ctx != null) {
        return Localizations.localeOf(ctx).languageCode;
      }
      final box = Hive.box(AppConstants.appSettingsBox);
      final raw = box.get(AppConstants.appLocal, defaultValue: 'ar');
      if (raw is String && raw.trim().isNotEmpty) return raw.trim();
    } catch (_) {}
    return 'ar';
  }

  static String currencySymbol([BuildContext? ctx]) {
    final code = currentLocaleCode(ctx);
    return code == 'ar' ? 'ر.س' : 'SAR';
  }

  static String formatPrice(dynamic amount, [BuildContext? ctx]) {
    final double value =
        amount is num
            ? amount.toDouble()
            : double.tryParse(amount?.toString() ?? '0') ?? 0.0;
    final formatted =
        value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(2);
    final symbol = currencySymbol(ctx);
    final code = currentLocaleCode(ctx);
    return code == 'ar' ? '$formatted $symbol' : '$symbol $formatted';
  }

  static String price({required WidgetRef ref, required String price}) {
    final parsed = double.tryParse(price) ?? 0;
    final locale = appLocale(ref: ref);
    final formatted =
        parsed % 1 == 0 ? parsed.toInt().toString() : parsed.toStringAsFixed(2);
    return locale == 'ar' ? '$formatted ر.س' : 'SAR $formatted';
  }

  static String? validateSaudiMobileNumber(
    String? value, {
    required BuildContext context,
    bool isRequired = true,
  }) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return isRequired ? S.of(context).phoneIsRequired : null;
    }
    if (!RegExp(r'^0\d{9}$').hasMatch(trimmed)) {
      return S.of(context).invalidSaudiPhoneNumber;
    }
    return null;
  }

  static String normalizeSaudiLocalMobile(String rawPhone) {
    final digits = rawPhone.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('00966') && digits.length >= 14) {
      return '0${digits.substring(5)}';
    }
    if (digits.startsWith('9660') && digits.length >= 13) {
      return digits.substring(3);
    }
    if (digits.startsWith('966') && digits.length >= 12) {
      return '0${digits.substring(3)}';
    }
    if (digits.length == 9 && !digits.startsWith('0')) {
      return '0$digits';
    }
    return digits.length > 10 ? digits.substring(0, 10) : digits;
  }

  static String normalizeSaudiPhoneForWhatsApp(String rawPhone) {
    String digits = rawPhone.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('00966')) {
      digits = digits.substring(2);
    } else if (digits.startsWith('9660') && digits.length > 12) {
      digits = '966${digits.substring(4)}';
    } else if (digits.startsWith('966')) {
      // Already starts with Saudi country code
    } else if (digits.startsWith('05') && digits.length == 10) {
      digits = '966${digits.substring(1)}';
    } else if (digits.startsWith('5') && digits.length == 9) {
      digits = '966$digits';
    } else if (digits.startsWith('0')) {
      digits = '966${digits.substring(1)}';
    }
    return digits;
  }

  static String formatSaudiDisplayPhone(String rawPhone) {
    final trimmed = rawPhone.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('+966')) return trimmed;
    final digits = trimmed.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) return trimmed;
    if (digits.startsWith('00966')) {
      return '+${digits.substring(2)}';
    }
    if (digits.startsWith('966')) {
      return '+$digits';
    }
    if (digits.startsWith('0')) {
      return '+966${digits.substring(1)}';
    }
    return '+966$digits';
  }

  static DateTime toSaudiTime(DateTime dt) {
    final utc = dt.toUtc();
    return utc.add(const Duration(hours: 3));
  }

  static String formatSaudiDateTime(DateTime dt, {String locale = 'ar'}) {
    final datePart = DateFormat('yyyy/MM/dd', 'en').format(dt);
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minuteStr = dt.minute.toString().padLeft(2, '0');
    final hourStr = hour12.toString().padLeft(2, '0');
    final isPm = dt.hour >= 12;
    final suffix = locale == 'ar' ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM');
    return '$datePart - $hourStr:$minuteStr $suffix';
  }

  static String formatSaudiClock12(DateTime dt, {String locale = 'ar'}) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minuteStr = dt.minute.toString().padLeft(2, '0');
    final isPm = dt.hour >= 12;
    final suffix = locale == 'ar' ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM');
    return '$hour12:$minuteStr $suffix';
  }

  static DateTime? resolveOrderSaudiDateTime(Order order) {
    if (order.orderDateTime != null) {
      final rawDt = order.orderDateTime!;
      return rawDt.isUtc ? toSaudiTime(rawDt) : toSaudiTime(rawDt.toUtc());
    }
    final raw = order.orderPlaced.trim();
    if (raw.isEmpty) return null;

    final patternsWithTime = <String>[
      'dd MMM, yyyy hh:mm a',
      'd MMM, yyyy hh:mm a',
      'dd MMM, yyyy h:mm a',
      'd MMM, yyyy h:mm a',
      'yyyy-MM-dd HH:mm:ss',
      'yyyy-MM-dd HH:mm',
      'yyyy/MM/dd - hh:mm a',
      'yyyy/MM/dd hh:mm a',
      'd MMM, yyyy HH:mm',
    ];
    for (final pattern in patternsWithTime) {
      try {
        return DateFormat(pattern, 'en').parseLoose(raw);
      } catch (_) {}
    }
    return null;
  }

  static String formatExpectedDeliveryClockRange({
    required Order order,
    required int minMinutes,
    required int maxMinutes,
    BuildContext? ctx,
  }) {
    final locale = currentLocaleCode(ctx);
    final baseSaudiTime =
        resolveOrderSaudiDateTime(order) ?? toSaudiTime(DateTime.now());
    final safeMin = minMinutes > 0 ? minMinutes : 15;
    final safeMax = maxMinutes >= safeMin ? maxMinutes : safeMin;

    final startDt = baseSaudiTime.add(Duration(minutes: safeMin));
    final endDt = baseSaudiTime.add(Duration(minutes: safeMax));

    final startClock = formatSaudiClock12(startDt, locale: locale);
    final endClock = formatSaudiClock12(endDt, locale: locale);

    if (locale == 'ar') {
      return 'من $startClock إلى $endClock';
    }
    return 'From $startClock to $endClock';
  }

  static String formatOrderDateTime(Order order, [BuildContext? ctx]) {
    final locale = currentLocaleCode(ctx);
    if (order.orderDateTime != null) {
      final rawDt = order.orderDateTime!;
      final saudiDt =
          rawDt.isUtc ? toSaudiTime(rawDt) : toSaudiTime(rawDt.toUtc());
      return formatSaudiDateTime(saudiDt, locale: locale);
    }
    final raw = order.orderPlaced.trim();
    if (raw.isEmpty) return '';

    final patternsWithTime = <String>[
      'dd MMM, yyyy hh:mm a',
      'd MMM, yyyy hh:mm a',
      'dd MMM, yyyy h:mm a',
      'd MMM, yyyy h:mm a',
      'yyyy-MM-dd HH:mm:ss',
      'yyyy-MM-dd HH:mm',
      'yyyy/MM/dd - hh:mm a',
      'yyyy/MM/dd hh:mm a',
      'd MMM, yyyy HH:mm',
    ];
    for (final pattern in patternsWithTime) {
      try {
        final parsed = DateFormat(pattern, 'en').parseLoose(raw);
        return formatSaudiDateTime(parsed, locale: locale);
      } catch (_) {}
    }

    if (RegExp(r'\d{1,2}:\d{2}').hasMatch(raw)) {
      if (locale == 'ar') {
        return raw
            .replaceAll(RegExp(r'\bAM\b', caseSensitive: false), 'ص')
            .replaceAll(RegExp(r'\bPM\b', caseSensitive: false), 'م');
      }
      return raw;
    }

    final dateOnlyPatterns = <String>[
      'dd MMM, yyyy',
      'd MMM, yyyy',
      'd MMMM, yyyy',
      'yyyy-MM-dd',
    ];
    for (final pattern in dateOnlyPatterns) {
      try {
        final parsed = DateFormat(pattern, 'en').parseLoose(raw);
        return DateFormat('yyyy/MM/dd', 'en').format(parsed);
      } catch (_) {}
    }
    return raw;
  }

  static String _normalizeSegmentForCompare(String input) {
    var s = input.toLowerCase().trim();
    s = s
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'^حي\s+'), '')
        .replaceAll(RegExp(r'\s+district$'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
    return s;
  }

  static bool _isIgnoredAddressToken(String segment) {
    final lower = segment.toLowerCase().trim();
    if (lower.isEmpty || lower == 'null' || lower == 'undefined' || lower == '-') {
      return true;
    }
    // Pure postal code (4-6 digits or Saudi 5-4 national code)
    if (RegExp(r'^\d{4,6}(-\d{4})?$').hasMatch(lower)) {
      return true;
    }
    const countryTokens = <String>{
      'المملكة العربية السعودية',
      'المملكه العربيه السعوديه',
      'السعودية',
      'السعوديه',
      'saudi arabia',
      'kingdom of saudi arabia',
      'ksa',
      'sa',
    };
    return countryTokens.contains(lower);
  }

  static String cleanAddress(Address address, {BuildContext? ctx}) {
    final rawInputs = <String?>[
      address.flatNo,
      address.addressLine,
      address.addressLine2,
      address.area,
    ];

    final keptSegments = <String>[];
    final seenNormalized = <String>[];

    for (final raw in rawInputs) {
      if (raw == null || raw.trim().isEmpty) continue;
      // Strip embedded 5-digit postal codes inside freeform address lines
      final withoutPostal = raw.replaceAll(
        RegExp(r'\b\d{5}(?:-\d{4})?\b'),
        '',
      );
      final pieces = withoutPostal.split(RegExp(r'[,،\n]+'));
      for (var piece in pieces) {
        piece = piece.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (_isIgnoredAddressToken(piece)) continue;

        final norm = _normalizeSegmentForCompare(piece);
        if (norm.isEmpty) continue;

        bool isDuplicate = false;
        for (int i = 0; i < seenNormalized.length; i++) {
          final existingNorm = seenNormalized[i];
          if (existingNorm == norm || existingNorm.contains(norm)) {
            isDuplicate = true;
            break;
          }
          if (norm.contains(existingNorm) && piece.length > keptSegments[i].length) {
            // Replace shorter generic segment (e.g. "النرجس") with richer ("حي النرجس")
            keptSegments[i] = piece;
            seenNormalized[i] = norm;
            isDuplicate = true;
            break;
          }
        }
        if (!isDuplicate) {
          keptSegments.add(piece);
          seenNormalized.add(norm);
        }
      }
    }

    final separator = currentLocaleCode(ctx) == 'ar' ? '، ' : ', ';
    return keptSegments.join(separator);
  }

  static String getLocalizedOrderStatus(String status, BuildContext context) {
    final s = S.of(context);
    switch (status.toLowerCase().trim()) {
      case 'pending':
        return s.statusPending;
      case 'confirm':
      case 'confirmed':
        return s.statusConfirm;
      case 'processing':
      case 'preparing':
        return s.statusProcessing;
      case 'pickup':
      case 'to_pickup':
        return s.statusPickup;
      case 'on the way':
      case 'on_the_way':
      case 'to_delivery':
        return s.statusOnTheWay;
      case 'delivered':
      case 'completed':
        return s.statusDelivered;
      case 'cancelled':
      case 'canceled':
      case 'cancel':
        return s.statusCancelled;
      default:
        return status;
    }
  }

  static String getLocalizedPaymentMethod(String method, BuildContext context) {
    final s = S.of(context);
    switch (method.toLowerCase().trim()) {
      case 'cash':
      case 'cash on delivery':
      case 'cod':
        return s.cashOnDelivery;
      case 'online':
      case 'card':
        return s.onlinePayment;
      default:
        return method;
    }
  }

  static void showCustomSnackbar({
    required String message,
    required bool isSuccess,
  }) {
    final navContext = navigatorKey.currentContext;
    if (navContext == null) return;
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      dismissDirection: DismissDirection.startToEnd,
      backgroundColor:
          isSuccess
              ? colors(navContext).primaryColor
              : colors(navContext).errorColor,
      content: Text(message),
    );
    ScaffoldMessenger.of(navContext).showSnackBar(snackBar);
  }

  static Future<String?> pickDate({required BuildContext context}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1800),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      return DateFormat('yyyy-MM-dd').format(picked);
    }
    return null;
  }

  static Future<XFile?> pickImageFromGallery() async {
    final picker = ImagePicker();
    return await picker.pickImage(source: ImageSource.gallery);
  }

  static Future<File?> compressedImage(File? image) async {
    try {
      if (image == null) {
        return null;
      }
      if (getSize(image) > 2.0) {
        final String targetPath = '${image.path}_compressed.jpg';

        final result = await FlutterImageCompress.compressAndGetFile(
          image.path,
          targetPath,
          quality: 70,
        );

        return result != null ? File(result.path) : image;
      }
      return image;
    } catch (e) {
      debugPrint('Error during image compression: $e');
      return image;
    }
  }

  static double getSize(File image) {
    final int sizeInBytes = image.lengthSync();
    return sizeInBytes / (1024 * 1024);
  }

  static Future<XFile?> pickImageFromCamera() async {
    final picker = ImagePicker();
    return await picker.pickImage(source: ImageSource.camera);
  }

  static InputDecoration inputDecoration({
    required String hintText,
    required Widget? widget,
    Widget? prefixwidget,
    required BuildContext context,
    Color? fillColor,
    double? borderRadius,
  }) {
    return InputDecoration(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8),
      alignLabelWithHint: true,
      hintText: hintText,
      hintStyle: AppTextStyle(
        context: context,
      ).hintText16B400.copyWith(fontSize: 12.sp, fontWeight: FontWeight.w500),
      suffixIcon: widget,
      prefixIcon: prefixwidget,
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      filled: true,
      fillColor: fillColor ?? colors(context).containerColor,
      errorStyle: AppTextStyle(
        context: context,
      ).text14B400.copyWith(color: colors(context).errorColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 8.r),
        borderSide: BorderSide(
          color: colors(context).hintTextColor!.withValues(alpha: 0.2),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 8.r),
        borderSide: BorderSide(
          color: colors(context).hintTextColor!.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 8.r),
        borderSide: BorderSide(
          color: colors(context).primaryColor!,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 8.r),
        borderSide: BorderSide(color: colors(context).errorColor!, width: 1.5),
      ),
    );
  }

  static Color getOrderStatsusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'pending':
        return AppStaticColor.orange;
      case 'confirm':
      case 'confirmed':
        return AppStaticColor.carrotOrange;
      case 'processing':
      case 'preparing':
        return AppStaticColor.primary;
      case 'pickup':
      case 'to_pickup':
      case 'on the way':
      case 'on_the_way':
      case 'to_delivery':
        return AppStaticColor.blue;
      case 'delivered':
      case 'completed':
        return AppStaticColor.green;
      default:
        return AppStaticColor.red;
    }
  }

  static String getFormattedAddress(Address address) {
    return cleanAddress(address);
  }

  static String appLocale({required WidgetRef ref}) {
    return ref.read(hiveServiceProvider).getAppLocale();
  }

  static Color getContainerColor() {
    bool isDark = Hive.box(
      AppConstants.appSettingsBox,
    ).get(AppConstants.isDarkTheme, defaultValue: false);

    return isDark ? AppStaticColor.black : AppStaticColor.white;
  }

  static String formatMessageDateTime(DateTime dateTime) {
    try {
      DateTime parsedDate = dateTime.toLocal();
      return DateFormat('h:mm a, MMMM dd, yyyy').format(parsedDate);
    } catch (e) {
      return '';
    }
  }

  static String formatDeliveryAddress({
    required BuildContext context,
    required Address address,
  }) {
    return cleanAddress(address, ctx: context);
  }

  static Color getStatusWidgetColor({
    required BuildContext context,
    required String status,
  }) {
    return getOrderStatsusColor(status);
  }

  static Widget getStatusWidget({
    required BuildContext context,
    required String status,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: getStatusWidgetColor(context: context, status: status),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Center(
        child: Text(
          getLocalizedOrderStatus(status, context),
          style: AppTextStyle(
            context: context,
          ).text14B400.copyWith(fontSize: 12.sp, color: AppStaticColor.white),
        ),
      ),
    );
  }
}
