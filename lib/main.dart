import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/config/app_constants.dart';
import 'package:razin_commerce_seller_flutter/config/routes.dart';
import 'package:razin_commerce_seller_flutter/config/theme.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';
import 'package:razin_commerce_seller_flutter/utils/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox(AppConstants.appSettingsBox);
  await Hive.openBox(AppConstants.authBox);
  await Hive.openBox(AppConstants.userBox);
  await Hive.openBox(AppConstants.cartModelBox);
  await Hive.openBox(AppConstants.authToken);

  await PushNotificationService.init();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        GlobalFunction.changeStatusBarTheme(isDark: false);
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final settingsBox = Hive.box(AppConstants.appSettingsBox);

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      useInheritedMediaQuery: false,
      builder: (context, child) {
        return ValueListenableBuilder(
          valueListenable: settingsBox.listenable(),
          builder: (context, box, _) {
            final rawDark = box.get(
              AppConstants.isDarkTheme,
              defaultValue: false,
            );
            final bool isDarkTheme = rawDark is bool ? rawDark : false;

            final primaryColor = box.get(AppConstants.primaryColor);
            if (primaryColor is String && primaryColor.trim().isNotEmpty) {
              final parsedColor = tryHexToColor(primaryColor.trim());
              if (parsedColor != null) {
                AppStaticColor.primary = parsedColor;
              }
            }

            final rawLocale = box.get(AppConstants.appLocal, defaultValue: 'ar');
            final String appLocal =
                (rawLocale is String && rawLocale.trim().isNotEmpty)
                    ? rawLocale.trim()
                    : 'ar';

            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              theme: getAppTheme(context: context, isDarkTheme: isDarkTheme),
              title: AppConstants.appName,
              routerConfig: goRouter,
              locale: Locale(appLocal),
              localizationsDelegates: const [
                S.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: S.delegate.supportedLocales,
            );
          },
        );
      },
    );
  }
}

Color? tryHexToColor(String hexString) {
  try {
    final cleaned = hexString.replaceFirst('#', '').trim();
    if (cleaned.length != 6 && cleaned.length != 8) return null;
    final buffer = StringBuffer();
    if (cleaned.length == 6) buffer.write('ff');
    buffer.write(cleaned);
    return Color(int.parse(buffer.toString(), radix: 16));
  } catch (_) {
    return null;
  }
}
