import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:razin_commerce_seller_flutter/config/app_color.dart';
import 'package:razin_commerce_seller_flutter/features/auth/screens/confirm_otp.dart';
import 'package:razin_commerce_seller_flutter/features/auth/screens/create_new_password_layout.dart';
import 'package:razin_commerce_seller_flutter/features/auth/screens/forgot_password.dart';
import 'package:razin_commerce_seller_flutter/features/auth/screens/login.dart';
import 'package:razin_commerce_seller_flutter/features/auth/screens/registration.dart';
import 'package:razin_commerce_seller_flutter/features/auth/screens/under_review.dart';
import 'package:razin_commerce_seller_flutter/features/common/screens/date_picker_screen.dart';
import 'package:razin_commerce_seller_flutter/features/common/screens/scaffold_with_nav_bar.dart';
import 'package:razin_commerce_seller_flutter/features/delivery/screens/delivery_screen.dart';
import 'package:razin_commerce_seller_flutter/features/my_message/model/shop_message_model/user.dart'
    as msg_user;
import 'package:razin_commerce_seller_flutter/features/my_message/my_chat_view.dart';
import 'package:razin_commerce_seller_flutter/features/my_message/my_message_view.dart';
import 'package:razin_commerce_seller_flutter/features/order/screens/order_details.dart';
import 'package:razin_commerce_seller_flutter/features/order/screens/orders.dart';
import 'package:razin_commerce_seller_flutter/features/product/models/product_details.dart';
import 'package:razin_commerce_seller_flutter/features/product/models/product_metadata.dart';
import 'package:razin_commerce_seller_flutter/features/product/screens/add_product_screen.dart';
import 'package:razin_commerce_seller_flutter/features/product/screens/product_details.dart';
import 'package:razin_commerce_seller_flutter/features/product/screens/product_screen.dart';
import 'package:razin_commerce_seller_flutter/features/profile/models/profile_details.dart'
    as pd;
import 'package:razin_commerce_seller_flutter/features/profile/screens/banners.dart';
import 'package:razin_commerce_seller_flutter/features/profile/screens/profile.dart';
import 'package:razin_commerce_seller_flutter/features/profile/screens/shop_info.dart';
import 'package:razin_commerce_seller_flutter/features/profile/screens/shop_settings.dart';
import 'package:razin_commerce_seller_flutter/features/profile/screens/user_info.dart';
import 'package:razin_commerce_seller_flutter/features/splash/screens/splash.dart';
import 'package:razin_commerce_seller_flutter/features/support/screens/support_ticket_screen.dart';
import 'package:razin_commerce_seller_flutter/generated/l10n.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

class Routes {
  Routes._();
  static const splash = '/';
  static const login = '/login';
  static const registration = '/registration';
  static const createPassword = '/createPassword';
  static const underReview = '/underReview';
  static const forgotPassword = '/forgotPassword';
  static const confirmOTP = '/confirmOTP';
  static const orders = '/orders';
  static const delivery = '/delivery';
  static const orderDetails = '/orderDetails';
  static const customDatePicker = '/customDatePicker';
  static const profile = '/profile';
  static const userInfo = '/userInfo';
  static const shopInfo = '/shopInfo';
  static const shopSettings = '/shopSettings';
  static const shopBanners = '/shopBanners';
  static const productsScreen = '/productsScreen';
  static const addProductScreen = '/addProductScreen';
  static const productDetailsScreen = '/productDetailsScreen';
  static const myMessageView = '/myMessageView';
  static const myChatView = '/myChatView';
  static const supportTicket = '/supportTicket';
}

final _shellNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter goRouter = GoRouter(
  navigatorKey: GlobalFunction.navigatorKey,
  initialLocation: '/',
  errorPageBuilder: (context, state) => MaterialPage(
    child: Scaffold(body: Center(child: Text(S.of(context).invalidRoute))),
  ),
  routes: <RouteBase>[
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      pageBuilder: (context, state, child) {
        return NoTransitionPage(
          child: ScaffoldWithNavBar(
            location: state.matchedLocation,
            child: child,
          ),
        );
      },
      routes: [
        GoRoute(
          path: Routes.orders,
          parentNavigatorKey: _shellNavigatorKey,
          pageBuilder:
              (context, state) => const NoTransitionPage(child: Orders()),
        ),
        GoRoute(
          path: Routes.delivery,
          parentNavigatorKey: _shellNavigatorKey,
          pageBuilder:
              (context, state) =>
                  const NoTransitionPage(child: DeliveryScreen()),
        ),
        GoRoute(
          path: Routes.productsScreen,
          parentNavigatorKey: _shellNavigatorKey,
          pageBuilder:
              (context, state) =>
                  const NoTransitionPage(child: ProductsScreen()),
        ),
        GoRoute(
          path: Routes.profile,
          parentNavigatorKey: _shellNavigatorKey,
          pageBuilder:
              (context, state) => const NoTransitionPage(child: Profile()),
        ),
      ],
    ),
    GoRoute(
      name: 'splash',
      path: Routes.splash,
      builder: (BuildContext context, GoRouterState state) => const Splash(),
    ),
    GoRoute(
      name: 'login',
      path: Routes.login,
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const Login(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            var offsetAnimation = animation.drive(
              Tween(begin: const Offset(0.0, 1.0), end: Offset.zero),
            );
            return SlideTransition(position: offsetAnimation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
          barrierColor: AppStaticColor.black.withValues(alpha: 0.5),
        );
      },
    ),
    // Registration disabled — use https://qwafily.com/join instead
    // GoRoute(
    //   name: 'registration',
    //   path: Routes.registration,
    //   builder:
    //       (BuildContext context, GoRouterState state) => const Registration(),
    // ),
    GoRoute(
      name: 'createPassword',
      path: Routes.createPassword,
      builder: (BuildContext context, GoRouterState state) {
        final token = state.extra as String?;
        return CreatePassword(token: token);
      },
    ),
    GoRoute(
      name: 'underReview',
      path: Routes.underReview,
      builder:
          (BuildContext context, GoRouterState state) => const UnderReview(),
    ),
    GoRoute(
      name: 'forgotPassword',
      path: Routes.forgotPassword,
      builder:
          (BuildContext context, GoRouterState state) => const ForgotPassowrd(),
    ),
    GoRoute(
      name: 'confirmOTP',
      path: Routes.confirmOTP,
      builder: (BuildContext context, GoRouterState state) {
        final email = state.extra as String;
        return ConfirmOTP(email: email);
      },
    ),
    GoRoute(
      name: 'orderDetails',
      path: Routes.orderDetails,
      builder: (BuildContext context, GoRouterState state) {
        final orderId = state.extra;
        return OrderDetails(orderId as int);
      },
    ),
    GoRoute(
      name: 'customDatePicker',
      path: Routes.customDatePicker,
      builder:
          (BuildContext context, GoRouterState state) =>
              const CustomDatePicker(),
    ),
    GoRoute(
      name: 'userInfo',
      path: Routes.userInfo,
      builder: (BuildContext context, GoRouterState state) {
        final userInfo = state.extra as pd.UserAccountDetails;
        return UserInfoScreen(userInfo: userInfo);
      },
    ),
    GoRoute(
      name: 'shopInfo',
      path: Routes.shopInfo,
      builder: (BuildContext context, GoRouterState state) {
        final userInfo = state.extra as pd.UserAccountDetails;
        return ShopInfoScreen(profileDetails: userInfo);
      },
    ),
    GoRoute(
      name: 'shopSettings',
      path: Routes.shopSettings,
      builder: (BuildContext context, GoRouterState state) {
        final userInfo = state.extra as pd.UserAccountDetails;
        return ShopSettingsScreen(userAccountDetails: userInfo);
      },
    ),
    GoRoute(
      name: 'shopBanners',
      path: Routes.shopBanners,
      builder: (BuildContext context, GoRouterState state) {
        final userInfo = state.extra as pd.UserAccountDetails;
        return BannersScreen(profileDetails: userInfo);
      },
    ),
    GoRoute(
      name: 'addProductScreen',
      path: Routes.addProductScreen,
      builder: (BuildContext context, GoRouterState state) {
        final data =
            state.extra is Map<String, dynamic>
                ? state.extra as Map<String, dynamic>
                : <String, dynamic>{};
        final ProductMetadata? metaData = data['metaData'] as ProductMetadata?;
        final ProductDetails? productDetails =
            data['productDetails'] as ProductDetails?;
        return AddProductScreen(productDetails, productMetaData: metaData);
      },
    ),
    GoRoute(
      name: 'productDetailsScreen',
      path: Routes.productDetailsScreen,
      builder: (BuildContext context, GoRouterState state) {
        final data = state.extra as Map<String, dynamic>;
        final int productId = data['productId'] as int;
        return ProductDetailsScreen(productId);
      },
    ),
    GoRoute(
      name: 'myMessageView',
      path: Routes.myMessageView,
      builder: (BuildContext context, GoRouterState state) {
        return const MyMessageView();
      },
    ),
    GoRoute(
      name: 'myChatView',
      path: Routes.myChatView,
      builder: (BuildContext context, GoRouterState state) {
        final user = state.extra as msg_user.User;
        return MyChatView(user: user);
      },
    ),
    GoRoute(
      name: 'supportTicket',
      path: Routes.supportTicket,
      builder: (BuildContext context, GoRouterState state) {
        return const SupportTicketScreen();
      },
    ),
  ],
);
