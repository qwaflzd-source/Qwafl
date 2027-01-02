// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name =
        (locale.countryCode?.isEmpty ?? false)
            ? locale.languageCode
            : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Qawafil Partner`
  String get appName {
    return Intl.message('Qawafil Partner', name: 'appName', desc: '', args: []);
  }

  /// `SAR`
  String get currencySymbol {
    return Intl.message('SAR', name: 'currencySymbol', desc: '', args: []);
  }

  /// `Welcome back!`
  String get welcomeBack {
    return Intl.message(
      'Welcome back!',
      name: 'welcomeBack',
      desc: '',
      args: [],
    );
  }

  /// `Phone Number or Email`
  String get phoneOrEmail {
    return Intl.message(
      'Phone Number or Email',
      name: 'phoneOrEmail',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Forgot Password?`
  String get forgotPassword {
    return Intl.message(
      'Forgot Password?',
      name: 'forgotPassword',
      desc: '',
      args: [],
    );
  }

  /// `Log In`
  String get login {
    return Intl.message('Log In', name: 'login', desc: '', args: []);
  }

  /// `Don't have an account?`
  String get dontHaveAnAccount {
    return Intl.message(
      'Don\'t have an account?',
      name: 'dontHaveAnAccount',
      desc: '',
      args: [],
    );
  }

  /// `Register Now`
  String get registerNow {
    return Intl.message(
      'Register Now',
      name: 'registerNow',
      desc: '',
      args: [],
    );
  }

  /// `Enter your registered email address and we will send you an OTP code to reset your password.`
  String get enterRegisterEmailAddress {
    return Intl.message(
      'Enter your registered email address and we will send you an OTP code to reset your password.',
      name: 'enterRegisterEmailAddress',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get email {
    return Intl.message('Email', name: 'email', desc: '', args: []);
  }

  /// `Enter Email Address`
  String get enterEmail {
    return Intl.message(
      'Enter Email Address',
      name: 'enterEmail',
      desc: '',
      args: [],
    );
  }

  /// `Send OTP`
  String get sendOtp {
    return Intl.message('Send OTP', name: 'sendOtp', desc: '', args: []);
  }

  /// `First Name`
  String get firstName {
    return Intl.message('First Name', name: 'firstName', desc: '', args: []);
  }

  /// `Last Name`
  String get lastName {
    return Intl.message('Last Name', name: 'lastName', desc: '', args: []);
  }

  /// `Enter First Name`
  String get enterFirstName {
    return Intl.message(
      'Enter First Name',
      name: 'enterFirstName',
      desc: '',
      args: [],
    );
  }

  /// `Enter Last Name`
  String get enterLastName {
    return Intl.message(
      'Enter Last Name',
      name: 'enterLastName',
      desc: '',
      args: [],
    );
  }

  /// `Enter Email Address`
  String get emailAddrees {
    return Intl.message(
      'Enter Email Address',
      name: 'emailAddrees',
      desc: '',
      args: [],
    );
  }

  /// `Gender`
  String get gender {
    return Intl.message('Gender', name: 'gender', desc: '', args: []);
  }

  /// `Select`
  String get select {
    return Intl.message('Select', name: 'select', desc: '', args: []);
  }

  /// `Date of Birth`
  String get dateOfBirth {
    return Intl.message(
      'Date of Birth',
      name: 'dateOfBirth',
      desc: '',
      args: [],
    );
  }

  /// `Add a Profile Photo`
  String get addProfilePhoto {
    return Intl.message(
      'Add a Profile Photo',
      name: 'addProfilePhoto',
      desc: '',
      args: [],
    );
  }

  /// `Proceed Next`
  String get proccedNext {
    return Intl.message(
      'Proceed Next',
      name: 'proccedNext',
      desc: '',
      args: [],
    );
  }

  /// `Take Photo`
  String get takePhoto {
    return Intl.message('Take Photo', name: 'takePhoto', desc: '', args: []);
  }

  /// `Upload Photo`
  String get uploadPhoto {
    return Intl.message(
      'Upload Photo',
      name: 'uploadPhoto',
      desc: '',
      args: [],
    );
  }

  /// `Enter OTP`
  String get enterOpt {
    return Intl.message('Enter OTP', name: 'enterOpt', desc: '', args: []);
  }

  /// `We sent an OTP code to your email address`
  String get weSentOtp {
    return Intl.message(
      'We sent an OTP code to your email address',
      name: 'weSentOtp',
      desc: '',
      args: [],
    );
  }

  /// `Confirm OTP`
  String get confirmOtp {
    return Intl.message('Confirm OTP', name: 'confirmOtp', desc: '', args: []);
  }

  /// `Resend code in`
  String get resendCode {
    return Intl.message(
      'Resend code in',
      name: 'resendCode',
      desc: '',
      args: [],
    );
  }

  /// `Resend`
  String get resend {
    return Intl.message('Resend', name: 'resend', desc: '', args: []);
  }

  /// `sec`
  String get sec {
    return Intl.message('sec', name: 'sec', desc: '', args: []);
  }

  /// `ORDER OVERVIEW`
  String get orderOverview {
    return Intl.message(
      'ORDER OVERVIEW',
      name: 'orderOverview',
      desc: '',
      args: [],
    );
  }

  /// `Pending Orders`
  String get pendingOrders {
    return Intl.message(
      'Pending Orders',
      name: 'pendingOrders',
      desc: '',
      args: [],
    );
  }

  /// `Today's Orders`
  String get todaysOrders {
    return Intl.message(
      'Today\'s Orders',
      name: 'todaysOrders',
      desc: '',
      args: [],
    );
  }

  /// `To Pickup`
  String get toPickup {
    return Intl.message('To Pickup', name: 'toPickup', desc: '', args: []);
  }

  /// `To Deliver`
  String get toDeliver {
    return Intl.message('To Deliver', name: 'toDeliver', desc: '', args: []);
  }

  /// `Withdrawable Amount`
  String get withdrawableAmount {
    return Intl.message(
      'Withdrawable Amount',
      name: 'withdrawableAmount',
      desc: '',
      args: [],
    );
  }

  /// `Sales This Month`
  String get salesThisMonth {
    return Intl.message(
      'Sales This Month',
      name: 'salesThisMonth',
      desc: '',
      args: [],
    );
  }

  /// `Sales Statistics`
  String get salesStatistics {
    return Intl.message(
      'Sales Statistics',
      name: 'salesStatistics',
      desc: '',
      args: [],
    );
  }

  /// `Orders`
  String get orders {
    return Intl.message('Orders', name: 'orders', desc: '', args: []);
  }

  /// `Delivery`
  String get delivery {
    return Intl.message('Delivery', name: 'delivery', desc: '', args: []);
  }

  /// `Products`
  String get productsMenu {
    return Intl.message('Products', name: 'productsMenu', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `Today`
  String get today {
    return Intl.message('Today', name: 'today', desc: '', args: []);
  }

  /// `All`
  String get all {
    return Intl.message('All', name: 'all', desc: '', args: []);
  }

  /// `Pending`
  String get pending {
    return Intl.message('Pending', name: 'pending', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `To Pickup`
  String get toPcikup {
    return Intl.message('To Pickup', name: 'toPcikup', desc: '', args: []);
  }

  /// `In Delivery`
  String get toDelivery {
    return Intl.message('In Delivery', name: 'toDelivery', desc: '', args: []);
  }

  /// `Completed`
  String get deliverd {
    return Intl.message('Completed', name: 'deliverd', desc: '', args: []);
  }

  /// `Order`
  String get orderTabNew {
    return Intl.message('Order', name: 'orderTabNew', desc: '', args: []);
  }

  /// `Preparing`
  String get orderTabProcessing {
    return Intl.message(
      'Preparing',
      name: 'orderTabProcessing',
      desc: '',
      args: [],
    );
  }

  /// `Delivery`
  String get orderTabDelivery {
    return Intl.message(
      'Delivery',
      name: 'orderTabDelivery',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get orderTabCompleted {
    return Intl.message(
      'Completed',
      name: 'orderTabCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get orderTabCancelled {
    return Intl.message(
      'Cancelled',
      name: 'orderTabCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Delivery`
  String get startDeliveryAction {
    return Intl.message(
      'Delivery',
      name: 'startDeliveryAction',
      desc: '',
      args: [],
    );
  }

  /// `There is already an active order in delivery. Please complete the current delivery first.`
  String get activeDeliveryConflictMessage {
    return Intl.message(
      'There is already an active order in delivery. Please complete the current delivery first.',
      name: 'activeDeliveryConflictMessage',
      desc: '',
      args: [],
    );
  }

  /// `Navigate in Maps`
  String get navigateInMaps {
    return Intl.message(
      'Navigate in Maps',
      name: 'navigateInMaps',
      desc: '',
      args: [],
    );
  }

  /// `Customer Location Map`
  String get customerLocationMap {
    return Intl.message(
      'Customer Location Map',
      name: 'customerLocationMap',
      desc: '',
      args: [],
    );
  }

  /// `Exact GPS coordinates are not available for this order`
  String get exactCoordinatesUnavailable {
    return Intl.message(
      'Exact GPS coordinates are not available for this order',
      name: 'exactCoordinatesUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `No orders found`
  String get noOrdersFound {
    return Intl.message(
      'No orders found',
      name: 'noOrdersFound',
      desc: '',
      args: [],
    );
  }

  /// `No active delivery orders right now`
  String get noDeliveryOrders {
    return Intl.message(
      'No active delivery orders right now',
      name: 'noDeliveryOrders',
      desc: '',
      args: [],
    );
  }

  /// `Order Details`
  String get orderDetails {
    return Intl.message(
      'Order Details',
      name: 'orderDetails',
      desc: '',
      args: [],
    );
  }

  /// `Order Items`
  String get orderItems {
    return Intl.message('Order Items', name: 'orderItems', desc: '', args: []);
  }

  /// `Order Date & Time`
  String get orderPlaced {
    return Intl.message(
      'Order Date & Time',
      name: 'orderPlaced',
      desc: '',
      args: [],
    );
  }

  /// `Order Amount`
  String get orderAmount {
    return Intl.message(
      'Order Amount',
      name: 'orderAmount',
      desc: '',
      args: [],
    );
  }

  /// `Payment Method`
  String get paymentMethod {
    return Intl.message(
      'Payment Method',
      name: 'paymentMethod',
      desc: '',
      args: [],
    );
  }

  /// `Cash on Delivery`
  String get cashOnDelivery {
    return Intl.message(
      'Cash on Delivery',
      name: 'cashOnDelivery',
      desc: '',
      args: [],
    );
  }

  /// `Online Payment`
  String get onlinePayment {
    return Intl.message(
      'Online Payment',
      name: 'onlinePayment',
      desc: '',
      args: [],
    );
  }

  /// `Customer & Delivery Info`
  String get shippingInfo {
    return Intl.message(
      'Customer & Delivery Info',
      name: 'shippingInfo',
      desc: '',
      args: [],
    );
  }

  /// `Picked Up`
  String get pickedUp {
    return Intl.message('Picked Up', name: 'pickedUp', desc: '', args: []);
  }

  /// `Delivered On`
  String get deliveredDateLabel {
    return Intl.message(
      'Delivered On',
      name: 'deliveredDateLabel',
      desc: '',
      args: [],
    );
  }

  /// `Assigned Rider`
  String get assignForDelivery {
    return Intl.message(
      'Assigned Rider',
      name: 'assignForDelivery',
      desc: '',
      args: [],
    );
  }

  /// `Call`
  String get callCustomer {
    return Intl.message('Call', name: 'callCustomer', desc: '', args: []);
  }

  /// `WhatsApp`
  String get whatsappCustomer {
    return Intl.message(
      'WhatsApp',
      name: 'whatsappCustomer',
      desc: '',
      args: [],
    );
  }

  /// `Open Map`
  String get openInGoogleMaps {
    return Intl.message(
      'Open Map',
      name: 'openInGoogleMaps',
      desc: '',
      args: [],
    );
  }

  /// `Completed / Delivered`
  String get markAsDelivered {
    return Intl.message(
      'Completed / Delivered',
      name: 'markAsDelivered',
      desc: '',
      args: [],
    );
  }

  /// `Confirm marking this order as delivered?`
  String get confirmMarkDelivered {
    return Intl.message(
      'Confirm marking this order as delivered?',
      name: 'confirmMarkDelivered',
      desc: '',
      args: [],
    );
  }

  /// `Order marked as completed successfully`
  String get orderDeliveredSuccess {
    return Intl.message(
      'Order marked as completed successfully',
      name: 'orderDeliveredSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Customer phone number is not available`
  String get phoneNotAvailable {
    return Intl.message(
      'Customer phone number is not available',
      name: 'phoneNotAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Unable to open location in Google Maps`
  String get locationNotAvailable {
    return Intl.message(
      'Unable to open location in Google Maps',
      name: 'locationNotAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Unable to launch external application`
  String get couldNotLaunchAction {
    return Intl.message(
      'Unable to launch external application',
      name: 'couldNotLaunchAction',
      desc: '',
      args: [],
    );
  }

  /// `Customer Name`
  String get customerName {
    return Intl.message(
      'Customer Name',
      name: 'customerName',
      desc: '',
      args: [],
    );
  }

  /// `Total Amount`
  String get totalAmount {
    return Intl.message(
      'Total Amount',
      name: 'totalAmount',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get shortAddress {
    return Intl.message('Address', name: 'shortAddress', desc: '', args: []);
  }

  /// `Wallet`
  String get wallet {
    return Intl.message('Wallet', name: 'wallet', desc: '', args: []);
  }

  /// `Sales in`
  String get salesIn {
    return Intl.message('Sales in', name: 'salesIn', desc: '', args: []);
  }

  /// `Commission`
  String get commission {
    return Intl.message('Commission', name: 'commission', desc: '', args: []);
  }

  /// `Profit`
  String get profit {
    return Intl.message('Profit', name: 'profit', desc: '', args: []);
  }

  /// `Withdrawal Request`
  String get withdrawalRequest {
    return Intl.message(
      'Withdrawal Request',
      name: 'withdrawalRequest',
      desc: '',
      args: [],
    );
  }

  /// `Total Sales`
  String get lifetimeSales {
    return Intl.message(
      'Total Sales',
      name: 'lifetimeSales',
      desc: '',
      args: [],
    );
  }

  /// `Withdrawal History`
  String get WithdrawalHistory {
    return Intl.message(
      'Withdrawal History',
      name: 'WithdrawalHistory',
      desc: '',
      args: [],
    );
  }

  /// `Withdraw`
  String get withdraw {
    return Intl.message('Withdraw', name: 'withdraw', desc: '', args: []);
  }

  /// `Load More`
  String get loadMore {
    return Intl.message('Load More', name: 'loadMore', desc: '', args: []);
  }

  /// `Send a Withdrawal Request`
  String get sendWithdrawalRequest {
    return Intl.message(
      'Send a Withdrawal Request',
      name: 'sendWithdrawalRequest',
      desc: '',
      args: [],
    );
  }

  /// `Please enter withdrawal amount and tap send request`
  String get enterWithdrawalHint {
    return Intl.message(
      'Please enter withdrawal amount and tap send request',
      name: 'enterWithdrawalHint',
      desc: '',
      args: [],
    );
  }

  /// `Current Balance`
  String get currentBalance {
    return Intl.message(
      'Current Balance',
      name: 'currentBalance',
      desc: '',
      args: [],
    );
  }

  /// `Bank Transfer`
  String get bankTransfer {
    return Intl.message(
      'Bank Transfer',
      name: 'bankTransfer',
      desc: '',
      args: [],
    );
  }

  /// `Enter Amount (SAR)`
  String get enterAmountSar {
    return Intl.message(
      'Enter Amount (SAR)',
      name: 'enterAmountSar',
      desc: '',
      args: [],
    );
  }

  /// `Minimum withdrawal amount is`
  String get minWithdrawalAmount {
    return Intl.message(
      'Minimum withdrawal amount is',
      name: 'minWithdrawalAmount',
      desc: '',
      args: [],
    );
  }

  /// `Send Request`
  String get sendRequest {
    return Intl.message(
      'Send Request',
      name: 'sendRequest',
      desc: '',
      args: [],
    );
  }

  /// `Amount is required`
  String get amountIsRequired {
    return Intl.message(
      'Amount is required',
      name: 'amountIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Invalid amount`
  String get invalidAmount {
    return Intl.message(
      'Invalid amount',
      name: 'invalidAmount',
      desc: '',
      args: [],
    );
  }

  /// `Bill ID`
  String get billId {
    return Intl.message('Bill ID', name: 'billId', desc: '', args: []);
  }

  /// `Online`
  String get online {
    return Intl.message('Online', name: 'online', desc: '', args: []);
  }

  /// `Products`
  String get products {
    return Intl.message('Products', name: 'products', desc: '', args: []);
  }

  /// `items`
  String get itemsCountLabel {
    return Intl.message('items', name: 'itemsCountLabel', desc: '', args: []);
  }

  /// `Pcs`
  String get pcs {
    return Intl.message('Pcs', name: 'pcs', desc: '', args: []);
  }

  /// `Theme Mode`
  String get themeMode {
    return Intl.message('Theme Mode', name: 'themeMode', desc: '', args: []);
  }

  /// `Account Info`
  String get userInfo {
    return Intl.message('Account Info', name: 'userInfo', desc: '', args: []);
  }

  /// `Full Name`
  String get fullName {
    return Intl.message('Full Name', name: 'fullName', desc: '', args: []);
  }

  /// `Phone Number`
  String get phoneNumber {
    return Intl.message(
      'Phone Number',
      name: 'phoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Store Info`
  String get shopInfo {
    return Intl.message('Store Info', name: 'shopInfo', desc: '', args: []);
  }

  /// `Store Name`
  String get shopName {
    return Intl.message('Store Name', name: 'shopName', desc: '', args: []);
  }

  /// `Store Phone Number`
  String get shopPhoneNumber {
    return Intl.message(
      'Store Phone Number',
      name: 'shopPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
  }

  /// `Description`
  String get description {
    return Intl.message('Description', name: 'description', desc: '', args: []);
  }

  /// `Store Banners`
  String get shopBanners {
    return Intl.message(
      'Store Banners',
      name: 'shopBanners',
      desc: '',
      args: [],
    );
  }

  /// `Update`
  String get update {
    return Intl.message('Update', name: 'update', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Store Logo`
  String get shopLogo {
    return Intl.message('Store Logo', name: 'shopLogo', desc: '', args: []);
  }

  /// `Store Settings`
  String get shopSettings {
    return Intl.message(
      'Store Settings',
      name: 'shopSettings',
      desc: '',
      args: [],
    );
  }

  /// `Delivery Information`
  String get deliveryInfoSection {
    return Intl.message(
      'Delivery Information',
      name: 'deliveryInfoSection',
      desc: '',
      args: [],
    );
  }

  /// `Delivery Fee (SAR)`
  String get deliveryPriceSar {
    return Intl.message(
      'Delivery Fee (SAR)',
      name: 'deliveryPriceSar',
      desc: '',
      args: [],
    );
  }

  /// `Enter delivery fee in SAR`
  String get enterDeliveryPrice {
    return Intl.message(
      'Enter delivery fee in SAR',
      name: 'enterDeliveryPrice',
      desc: '',
      args: [],
    );
  }

  /// `Expected Delivery Time (Minutes)`
  String get expectedDeliveryTimeMinutes {
    return Intl.message(
      'Expected Delivery Time (Minutes)',
      name: 'expectedDeliveryTimeMinutes',
      desc: '',
      args: [],
    );
  }

  /// `Min Delivery Time (Minutes)`
  String get minDeliveryTimeMinutes {
    return Intl.message(
      'Min Delivery Time (Minutes)',
      name: 'minDeliveryTimeMinutes',
      desc: '',
      args: [],
    );
  }

  /// `Max Delivery Time (Minutes)`
  String get maxDeliveryTimeMinutes {
    return Intl.message(
      'Max Delivery Time (Minutes)',
      name: 'maxDeliveryTimeMinutes',
      desc: '',
      args: [],
    );
  }

  /// `Must be greater than or equal to min`
  String get maxMustBeGreaterOrEqualMin {
    return Intl.message(
      'Must be greater than or equal to min',
      name: 'maxMustBeGreaterOrEqualMin',
      desc: '',
      args: [],
    );
  }

  /// `Expected Delivery Time`
  String get expectedDeliveryClockLabel {
    return Intl.message(
      'Expected Delivery Time',
      name: 'expectedDeliveryClockLabel',
      desc: '',
      args: [],
    );
  }

  /// `From`
  String get fromWord {
    return Intl.message('From', name: 'fromWord', desc: '', args: []);
  }

  /// `to`
  String get toWord {
    return Intl.message('to', name: 'toWord', desc: '', args: []);
  }

  /// `Enter expected delivery time in minutes`
  String get enterExpectedDeliveryTime {
    return Intl.message(
      'Enter expected delivery time in minutes',
      name: 'enterExpectedDeliveryTime',
      desc: '',
      args: [],
    );
  }

  /// `Delivery information saved successfully`
  String get deliveryInfoSavedSuccess {
    return Intl.message(
      'Delivery information saved successfully',
      name: 'deliveryInfoSavedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Minutes`
  String get minutesUnit {
    return Intl.message('Minutes', name: 'minutesUnit', desc: '', args: []);
  }

  /// `Delivery Charge`
  String get deliveryCharge {
    return Intl.message(
      'Delivery Charge',
      name: 'deliveryCharge',
      desc: '',
      args: [],
    );
  }

  /// `Estimated Delivery Time`
  String get EstimatedDeliveryTime {
    return Intl.message(
      'Estimated Delivery Time',
      name: 'EstimatedDeliveryTime',
      desc: '',
      args: [],
    );
  }

  /// `Opening Time`
  String get openingTime {
    return Intl.message(
      'Opening Time',
      name: 'openingTime',
      desc: '',
      args: [],
    );
  }

  /// `Closing Time`
  String get closingTime {
    return Intl.message(
      'Closing Time',
      name: 'closingTime',
      desc: '',
      args: [],
    );
  }

  /// `Off Days`
  String get offDays {
    return Intl.message('Off Days', name: 'offDays', desc: '', args: []);
  }

  /// `Order ID Prefix`
  String get orderIdPrefix {
    return Intl.message(
      'Order ID Prefix',
      name: 'orderIdPrefix',
      desc: '',
      args: [],
    );
  }

  /// `Min. Order Amount`
  String get minOrderAmount {
    return Intl.message(
      'Min. Order Amount',
      name: 'minOrderAmount',
      desc: '',
      args: [],
    );
  }

  /// `Banner`
  String get banner {
    return Intl.message('Banner', name: 'banner', desc: '', args: []);
  }

  /// `New Banner`
  String get newBanner {
    return Intl.message('New Banner', name: 'newBanner', desc: '', args: []);
  }

  /// `Tap to change banner image`
  String get tapToChangeBannerImage {
    return Intl.message(
      'Tap to change banner image',
      name: 'tapToChangeBannerImage',
      desc: '',
      args: [],
    );
  }

  /// `This Year`
  String get thisYear {
    return Intl.message('This Year', name: 'thisYear', desc: '', args: []);
  }

  /// `Last Year`
  String get lastYear {
    return Intl.message('Last Year', name: 'lastYear', desc: '', args: []);
  }

  /// `Reset`
  String get reset {
    return Intl.message('Reset', name: 'reset', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Apply`
  String get apply {
    return Intl.message('Apply', name: 'apply', desc: '', args: []);
  }

  /// `This Week`
  String get thisWeek {
    return Intl.message('This Week', name: 'thisWeek', desc: '', args: []);
  }

  /// `Last Week`
  String get lastWeek {
    return Intl.message('Last Week', name: 'lastWeek', desc: '', args: []);
  }

  /// `This Month`
  String get thisMonth {
    return Intl.message('This Month', name: 'thisMonth', desc: '', args: []);
  }

  /// `Last Month`
  String get lastMonth {
    return Intl.message('Last Month', name: 'lastMonth', desc: '', args: []);
  }

  /// `Enter Full Name`
  String get enterFullName {
    return Intl.message(
      'Enter Full Name',
      name: 'enterFullName',
      desc: '',
      args: [],
    );
  }

  /// `is required`
  String get isRequired {
    return Intl.message('is required', name: 'isRequired', desc: '', args: []);
  }

  /// `Please enter a valid integer`
  String get mustBeNumber {
    return Intl.message(
      'Please enter a valid integer',
      name: 'mustBeNumber',
      desc: '',
      args: [],
    );
  }

  /// `Offline`
  String get offline {
    return Intl.message('Offline', name: 'offline', desc: '', args: []);
  }

  /// `Days`
  String get days {
    return Intl.message('Days', name: 'days', desc: '', args: []);
  }

  /// `05XXXXXXXX`
  String get enterPhoneNumber {
    return Intl.message(
      '05XXXXXXXX',
      name: 'enterPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Phone number must be 10 digits starting with 0 (e.g., 05XXXXXXXX)`
  String get invalidSaudiPhoneNumber {
    return Intl.message(
      'Phone number must be 10 digits starting with 0 (e.g., 05XXXXXXXX)',
      name: 'invalidSaudiPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Select Gender`
  String get selectGender {
    return Intl.message(
      'Select Gender',
      name: 'selectGender',
      desc: '',
      args: [],
    );
  }

  /// `Male`
  String get male {
    return Intl.message('Male', name: 'male', desc: '', args: []);
  }

  /// `Female`
  String get female {
    return Intl.message('Female', name: 'female', desc: '', args: []);
  }

  /// `Other`
  String get other {
    return Intl.message('Other', name: 'other', desc: '', args: []);
  }

  /// `Enter Store Name`
  String get enterShopName {
    return Intl.message(
      'Enter Store Name',
      name: 'enterShopName',
      desc: '',
      args: [],
    );
  }

  /// `Store Address`
  String get shopAddress {
    return Intl.message(
      'Store Address',
      name: 'shopAddress',
      desc: '',
      args: [],
    );
  }

  /// `Enter Store Address`
  String get enterShopAddress {
    return Intl.message(
      'Enter Store Address',
      name: 'enterShopAddress',
      desc: '',
      args: [],
    );
  }

  /// `Enter Store Description`
  String get enterShopDescription {
    return Intl.message(
      'Enter Store Description',
      name: 'enterShopDescription',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `OK`
  String get ok {
    return Intl.message('OK', name: 'ok', desc: '', args: []);
  }

  /// `Yes`
  String get yes {
    return Intl.message('Yes', name: 'yes', desc: '', args: []);
  }

  /// `No`
  String get no {
    return Intl.message('No', name: 'no', desc: '', args: []);
  }

  /// `ORDER ID`
  String get orderId {
    return Intl.message('ORDER ID', name: 'orderId', desc: '', args: []);
  }

  /// `Address`
  String get location {
    return Intl.message('Address', name: 'location', desc: '', args: []);
  }

  /// `View Details`
  String get viewDetails {
    return Intl.message(
      'View Details',
      name: 'viewDetails',
      desc: '',
      args: [],
    );
  }

  /// `New Order`
  String get newOrder {
    return Intl.message('New Order', name: 'newOrder', desc: '', args: []);
  }

  /// `Enter Phone Number or Email Address`
  String get enterPhoneOrEmailAddress {
    return Intl.message(
      'Enter Phone Number or Email Address',
      name: 'enterPhoneOrEmailAddress',
      desc: '',
      args: [],
    );
  }

  /// `Enter Your Password Here`
  String get enterYourPassHere {
    return Intl.message(
      'Enter Your Password Here',
      name: 'enterYourPassHere',
      desc: '',
      args: [],
    );
  }

  /// `Password must be at least 6 characters`
  String get passwordMustBe {
    return Intl.message(
      'Password must be at least 6 characters',
      name: 'passwordMustBe',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get passwordDoesNotMatch {
    return Intl.message(
      'Passwords do not match',
      name: 'passwordDoesNotMatch',
      desc: '',
      args: [],
    );
  }

  /// `Enter Password`
  String get enterPassword {
    return Intl.message(
      'Enter Password',
      name: 'enterPassword',
      desc: '',
      args: [],
    );
  }

  /// `Invalid Email`
  String get invalidEmail {
    return Intl.message(
      'Invalid Email',
      name: 'invalidEmail',
      desc: '',
      args: [],
    );
  }

  /// `Create Password`
  String get createPassword {
    return Intl.message(
      'Create Password',
      name: 'createPassword',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Password`
  String get confrimPassword {
    return Intl.message(
      'Confirm Password',
      name: 'confrimPassword',
      desc: '',
      args: [],
    );
  }

  /// `Enter Confirm Password`
  String get enterConfrimPassword {
    return Intl.message(
      'Enter Confirm Password',
      name: 'enterConfrimPassword',
      desc: '',
      args: [],
    );
  }

  /// `Set Password`
  String get setPassword {
    return Intl.message(
      'Set Password',
      name: 'setPassword',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to log out?`
  String get areYouSureWantToLogout {
    return Intl.message(
      'Are you sure you want to log out?',
      name: 'areYouSureWantToLogout',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete it?`
  String get areYouSureWantToDelete {
    return Intl.message(
      'Are you sure you want to delete it?',
      name: 'areYouSureWantToDelete',
      desc: '',
      args: [],
    );
  }

  /// `Log Out`
  String get logout {
    return Intl.message('Log Out', name: 'logout', desc: '', args: []);
  }

  /// `Messages`
  String get message {
    return Intl.message('Messages', name: 'message', desc: '', args: []);
  }

  /// `Search Customer`
  String get searchCustomer {
    return Intl.message(
      'Search Customer',
      name: 'searchCustomer',
      desc: '',
      args: [],
    );
  }

  /// `Type a message...`
  String get typeMessage {
    return Intl.message(
      'Type a message...',
      name: 'typeMessage',
      desc: '',
      args: [],
    );
  }

  /// `No messages yet`
  String get noMessagesYet {
    return Intl.message(
      'No messages yet',
      name: 'noMessagesYet',
      desc: '',
      args: [],
    );
  }

  /// `Active`
  String get activeStatus {
    return Intl.message('Active', name: 'activeStatus', desc: '', args: []);
  }

  /// `Inactive`
  String get inactiveStatus {
    return Intl.message('Inactive', name: 'inactiveStatus', desc: '', args: []);
  }

  /// `Value cannot be empty`
  String get valueCannotBeEmpty {
    return Intl.message(
      'Value cannot be empty',
      name: 'valueCannotBeEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Send`
  String get send {
    return Intl.message('Send', name: 'send', desc: '', args: []);
  }

  /// `Amount`
  String get amount {
    return Intl.message('Amount', name: 'amount', desc: '', args: []);
  }

  /// `Status`
  String get status {
    return Intl.message('Status', name: 'status', desc: '', args: []);
  }

  /// `Date`
  String get date {
    return Intl.message('Date', name: 'date', desc: '', args: []);
  }

  /// `Store Registration`
  String get registration {
    return Intl.message(
      'Store Registration',
      name: 'registration',
      desc: '',
      args: [],
    );
  }

  /// `Submit`
  String get submit {
    return Intl.message('Submit', name: 'submit', desc: '', args: []);
  }

  /// `Next`
  String get next {
    return Intl.message('Next', name: 'next', desc: '', args: []);
  }

  /// `Edit`
  String get edit {
    return Intl.message('Edit', name: 'edit', desc: '', args: []);
  }

  /// `Profile image is required`
  String get profileImageRequired {
    return Intl.message(
      'Profile image is required',
      name: 'profileImageRequired',
      desc: '',
      args: [],
    );
  }

  /// `Store logo is required`
  String get shopLogoRequired {
    return Intl.message(
      'Store logo is required',
      name: 'shopLogoRequired',
      desc: '',
      args: [],
    );
  }

  /// `Store banner is required`
  String get shopBannerRequired {
    return Intl.message(
      'Store banner is required',
      name: 'shopBannerRequired',
      desc: '',
      args: [],
    );
  }

  /// `Upload Logo`
  String get uploadLogo {
    return Intl.message('Upload Logo', name: 'uploadLogo', desc: '', args: []);
  }

  /// `Banner Image`
  String get bannerImage {
    return Intl.message(
      'Banner Image',
      name: 'bannerImage',
      desc: '',
      args: [],
    );
  }

  /// `Upload Banner`
  String get uploadBanner {
    return Intl.message(
      'Upload Banner',
      name: 'uploadBanner',
      desc: '',
      args: [],
    );
  }

  /// `First name is required`
  String get nameIsRequired {
    return Intl.message(
      'First name is required',
      name: 'nameIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Last name is required`
  String get lastNameIsRequired {
    return Intl.message(
      'Last name is required',
      name: 'lastNameIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Phone number is required`
  String get phoneIsRequired {
    return Intl.message(
      'Phone number is required',
      name: 'phoneIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Email address is required`
  String get emailIsRequired {
    return Intl.message(
      'Email address is required',
      name: 'emailIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Gender is required`
  String get genderIsRequired {
    return Intl.message(
      'Gender is required',
      name: 'genderIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Date is required`
  String get dateIsRequired {
    return Intl.message(
      'Date is required',
      name: 'dateIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Store name is required`
  String get shopIsRequired {
    return Intl.message(
      'Store name is required',
      name: 'shopIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Phone number must be 10 digits starting with 0`
  String get minPhoneLengthError {
    return Intl.message(
      'Phone number must be 10 digits starting with 0',
      name: 'minPhoneLengthError',
      desc: '',
      args: [],
    );
  }

  /// `Maximum phone number length is 10 digits`
  String get maxPhoneLengthError {
    return Intl.message(
      'Maximum phone number length is 10 digits',
      name: 'maxPhoneLengthError',
      desc: '',
      args: [],
    );
  }

  /// `I accept and agree to the `
  String get iAcceptAndAgree {
    return Intl.message(
      'I accept and agree to the ',
      name: 'iAcceptAndAgree',
      desc: '',
      args: [],
    );
  }

  /// `Terms & Conditions`
  String get termsAndConditions {
    return Intl.message(
      'Terms & Conditions',
      name: 'termsAndConditions',
      desc: '',
      args: [],
    );
  }

  /// ` and `
  String get andText {
    return Intl.message(' and ', name: 'andText', desc: '', args: []);
  }

  /// `Privacy Policy`
  String get privacyPolicy {
    return Intl.message(
      'Privacy Policy',
      name: 'privacyPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Registration Completed!`
  String get registrationDone {
    return Intl.message(
      'Registration Completed!',
      name: 'registrationDone',
      desc: '',
      args: [],
    );
  }

  /// `Your store is under review`
  String get profileUnderReview {
    return Intl.message(
      'Your store is under review',
      name: 'profileUnderReview',
      desc: '',
      args: [],
    );
  }

  /// `Your store registration has been submitted and is currently being reviewed. You will be notified once approved.`
  String get profileUnderReviewDesc {
    return Intl.message(
      'Your store registration has been submitted and is currently being reviewed. You will be notified once approved.',
      name: 'profileUnderReviewDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter OTP code`
  String get pleaseEnterOtp {
    return Intl.message(
      'Please enter OTP code',
      name: 'pleaseEnterOtp',
      desc: '',
      args: [],
    );
  }

  /// `Add Product`
  String get addProduct {
    return Intl.message('Add Product', name: 'addProduct', desc: '', args: []);
  }

  /// `Update Product`
  String get updateProduct {
    return Intl.message(
      'Update Product',
      name: 'updateProduct',
      desc: '',
      args: [],
    );
  }

  /// `No products found`
  String get noProductsFound {
    return Intl.message(
      'No products found',
      name: 'noProductsFound',
      desc: '',
      args: [],
    );
  }

  /// `Product Details`
  String get productDetails {
    return Intl.message(
      'Product Details',
      name: 'productDetails',
      desc: '',
      args: [],
    );
  }

  /// `Product Information`
  String get productInfo {
    return Intl.message(
      'Product Information',
      name: 'productInfo',
      desc: '',
      args: [],
    );
  }

  /// `Product Name`
  String get productName {
    return Intl.message(
      'Product Name',
      name: 'productName',
      desc: '',
      args: [],
    );
  }

  /// `Enter product name`
  String get enterProductName {
    return Intl.message(
      'Enter product name',
      name: 'enterProductName',
      desc: '',
      args: [],
    );
  }

  /// `Short Description`
  String get shortDescription {
    return Intl.message(
      'Short Description',
      name: 'shortDescription',
      desc: '',
      args: [],
    );
  }

  /// `Short description may not exceed 200 characters`
  String get shortDescMaxError {
    return Intl.message(
      'Short description may not exceed 200 characters',
      name: 'shortDescMaxError',
      desc: '',
      args: [],
    );
  }

  /// `Enter product description`
  String get enterProductDescription {
    return Intl.message(
      'Enter product description',
      name: 'enterProductDescription',
      desc: '',
      args: [],
    );
  }

  /// `Write a detailed description`
  String get writeDescription {
    return Intl.message(
      'Write a detailed description',
      name: 'writeDescription',
      desc: '',
      args: [],
    );
  }

  /// `Description is required`
  String get descriptionIsRequired {
    return Intl.message(
      'Description is required',
      name: 'descriptionIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Pricing & Stock Information`
  String get priceInformation {
    return Intl.message(
      'Pricing & Stock Information',
      name: 'priceInformation',
      desc: '',
      args: [],
    );
  }

  /// `Price`
  String get price {
    return Intl.message('Price', name: 'price', desc: '', args: []);
  }

  /// `Product Price`
  String get productPrice {
    return Intl.message(
      'Product Price',
      name: 'productPrice',
      desc: '',
      args: [],
    );
  }

  /// `Discount Price`
  String get discountPrice {
    return Intl.message(
      'Discount Price',
      name: 'discountPrice',
      desc: '',
      args: [],
    );
  }

  /// `Current Stock Quantity`
  String get currentStockQuantity {
    return Intl.message(
      'Current Stock Quantity',
      name: 'currentStockQuantity',
      desc: '',
      args: [],
    );
  }

  /// `Minimum Order Quantity`
  String get minimumOrderQuantity {
    return Intl.message(
      'Minimum Order Quantity',
      name: 'minimumOrderQuantity',
      desc: '',
      args: [],
    );
  }

  /// `General Information`
  String get generalInformation {
    return Intl.message(
      'General Information',
      name: 'generalInformation',
      desc: '',
      args: [],
    );
  }

  /// `Brand`
  String get brand {
    return Intl.message('Brand', name: 'brand', desc: '', args: []);
  }

  /// `No Brand`
  String get noBrand {
    return Intl.message('No Brand', name: 'noBrand', desc: '', args: []);
  }

  /// `Select Brand`
  String get selectBrand {
    return Intl.message(
      'Select Brand',
      name: 'selectBrand',
      desc: '',
      args: [],
    );
  }

  /// `Categories`
  String get categories {
    return Intl.message('Categories', name: 'categories', desc: '', args: []);
  }

  /// `Select Category`
  String get selectCategory {
    return Intl.message(
      'Select Category',
      name: 'selectCategory',
      desc: '',
      args: [],
    );
  }

  /// `Sub Category`
  String get subCategory {
    return Intl.message(
      'Sub Category',
      name: 'subCategory',
      desc: '',
      args: [],
    );
  }

  /// `Select Sub Category`
  String get selectSubCategory {
    return Intl.message(
      'Select Sub Category',
      name: 'selectSubCategory',
      desc: '',
      args: [],
    );
  }

  /// `Color`
  String get color {
    return Intl.message('Color', name: 'color', desc: '', args: []);
  }

  /// `Select Colors`
  String get selectColors {
    return Intl.message(
      'Select Colors',
      name: 'selectColors',
      desc: '',
      args: [],
    );
  }

  /// `Unit`
  String get unit {
    return Intl.message('Unit', name: 'unit', desc: '', args: []);
  }

  /// `Select Unit`
  String get selectUnit {
    return Intl.message('Select Unit', name: 'selectUnit', desc: '', args: []);
  }

  /// `Size`
  String get size {
    return Intl.message('Size', name: 'size', desc: '', args: []);
  }

  /// `Select Size`
  String get selectSize {
    return Intl.message('Select Size', name: 'selectSize', desc: '', args: []);
  }

  /// `Product SKU`
  String get productSku {
    return Intl.message('Product SKU', name: 'productSku', desc: '', args: []);
  }

  /// `Generate Code`
  String get generateCode {
    return Intl.message(
      'Generate Code',
      name: 'generateCode',
      desc: '',
      args: [],
    );
  }

  /// `This field is required`
  String get fieldIsRequired {
    return Intl.message(
      'This field is required',
      name: 'fieldIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Select an option`
  String get selectAnOption {
    return Intl.message(
      'Select an option',
      name: 'selectAnOption',
      desc: '',
      args: [],
    );
  }

  /// `Please select at least one option`
  String get selectAtLeastOneOption {
    return Intl.message(
      'Please select at least one option',
      name: 'selectAtLeastOneOption',
      desc: '',
      args: [],
    );
  }

  /// `Thumbnail Image`
  String get thumbnailImage {
    return Intl.message(
      'Thumbnail Image',
      name: 'thumbnailImage',
      desc: '',
      args: [],
    );
  }

  /// `Additional Images`
  String get additionalThumbnail {
    return Intl.message(
      'Additional Images',
      name: 'additionalThumbnail',
      desc: '',
      args: [],
    );
  }

  /// `Upload Image`
  String get uploadImage {
    return Intl.message(
      'Upload Image',
      name: 'uploadImage',
      desc: '',
      args: [],
    );
  }

  /// `Please upload thumbnail image`
  String get pleaseUploadThumbnail {
    return Intl.message(
      'Please upload thumbnail image',
      name: 'pleaseUploadThumbnail',
      desc: '',
      args: [],
    );
  }

  /// `Sunday`
  String get sunday {
    return Intl.message('Sunday', name: 'sunday', desc: '', args: []);
  }

  /// `Monday`
  String get monday {
    return Intl.message('Monday', name: 'monday', desc: '', args: []);
  }

  /// `Tuesday`
  String get tuesday {
    return Intl.message('Tuesday', name: 'tuesday', desc: '', args: []);
  }

  /// `Wednesday`
  String get wednesday {
    return Intl.message('Wednesday', name: 'wednesday', desc: '', args: []);
  }

  /// `Thursday`
  String get thursday {
    return Intl.message('Thursday', name: 'thursday', desc: '', args: []);
  }

  /// `Friday`
  String get friday {
    return Intl.message('Friday', name: 'friday', desc: '', args: []);
  }

  /// `Saturday`
  String get saturday {
    return Intl.message('Saturday', name: 'saturday', desc: '', args: []);
  }

  /// `Page Not Found`
  String get invalidRoute {
    return Intl.message(
      'Page Not Found',
      name: 'invalidRoute',
      desc: '',
      args: [],
    );
  }

  /// `Saudi Arabia`
  String get saudiCountryName {
    return Intl.message(
      'Saudi Arabia',
      name: 'saudiCountryName',
      desc: '',
      args: [],
    );
  }

  /// `New Order`
  String get statusPending {
    return Intl.message('New Order', name: 'statusPending', desc: '', args: []);
  }

  /// `Preparing`
  String get statusConfirm {
    return Intl.message('Preparing', name: 'statusConfirm', desc: '', args: []);
  }

  /// `Preparing`
  String get statusProcessing {
    return Intl.message(
      'Preparing',
      name: 'statusProcessing',
      desc: '',
      args: [],
    );
  }

  /// `Ready for Pickup`
  String get statusPickup {
    return Intl.message(
      'Ready for Pickup',
      name: 'statusPickup',
      desc: '',
      args: [],
    );
  }

  /// `In Delivery`
  String get statusOnTheWay {
    return Intl.message(
      'In Delivery',
      name: 'statusOnTheWay',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get statusDelivered {
    return Intl.message(
      'Completed',
      name: 'statusDelivered',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get statusCancelled {
    return Intl.message(
      'Cancelled',
      name: 'statusCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Open`
  String get storeOpen {
    return Intl.message('Open', name: 'storeOpen', desc: '', args: []);
  }

  /// `Closed`
  String get storeClosed {
    return Intl.message('Closed', name: 'storeClosed', desc: '', args: []);
  }

  /// `Store is now open`
  String get storeIsNowOpen {
    return Intl.message('Store is now open', name: 'storeIsNowOpen', desc: '', args: []);
  }

  /// `Store is now closed`
  String get storeIsNowClosed {
    return Intl.message('Store is now closed', name: 'storeIsNowClosed', desc: '', args: []);
  }

  /// `Failed to toggle store status`
  String get toggleFailed {
    return Intl.message(
      'Failed to toggle store status',
      name: 'toggleFailed',
      desc: '',
      args: [],
    );
  }

  /// `Import / Export`
  String get importExport {
    return Intl.message('Import / Export', name: 'importExport', desc: '', args: []);
  }

  /// `Export Products`
  String get exportProducts {
    return Intl.message('Export Products', name: 'exportProducts', desc: '', args: []);
  }

  /// `Download Template`
  String get downloadTemplate {
    return Intl.message('Download Template', name: 'downloadTemplate', desc: '', args: []);
  }

  /// `Import Products`
  String get importProducts {
    return Intl.message('Import Products', name: 'importProducts', desc: '', args: []);
  }

  /// `Products exported successfully`
  String get exportSuccess {
    return Intl.message('Products exported successfully', name: 'exportSuccess', desc: '', args: []);
  }

  /// `Products imported successfully`
  String get importSuccess {
    return Intl.message('Products imported successfully', name: 'importSuccess', desc: '', args: []);
  }

  /// `Import failed`
  String get importFailed {
    return Intl.message('Import failed', name: 'importFailed', desc: '', args: []);
  }

  /// `No file selected`
  String get noFileSelected {
    return Intl.message('No file selected', name: 'noFileSelected', desc: '', args: []);
  }

  /// `Select Excel file`
  String get selectFile {
    return Intl.message('Select Excel file', name: 'selectFile', desc: '', args: []);
  }

  /// `Loading...`
  String get loading {
    return Intl.message('Loading...', name: 'loading', desc: '', args: []);
  }

  /// `Owner Settings`
  String get ownerSettings {
    return Intl.message('Owner Settings', name: 'ownerSettings', desc: '', args: []);
  }

  /// `Enter Owner PIN`
  String get enterPin {
    return Intl.message('Enter Owner PIN', name: 'enterPin', desc: '', args: []);
  }

  /// `Enter your 4-digit PIN`
  String get enterPinDescription {
    return Intl.message('Enter your 4-digit PIN', name: 'enterPinDescription', desc: '', args: []);
  }

  /// `Set Owner PIN`
  String get setPinFirstTime {
    return Intl.message('Set Owner PIN', name: 'setPinFirstTime', desc: '', args: []);
  }

  /// `Create a 4-digit PIN to protect store data editing`
  String get setPinFirstTimeDescription {
    return Intl.message('Create a 4-digit PIN to protect store data editing', name: 'setPinFirstTimeDescription', desc: '', args: []);
  }

  /// `PIN must be exactly 4 digits`
  String get pinMustBe4Digits {
    return Intl.message('PIN must be exactly 4 digits', name: 'pinMustBe4Digits', desc: '', args: []);
  }

  /// `Incorrect PIN`
  String get incorrectPin {
    return Intl.message('Incorrect PIN', name: 'incorrectPin', desc: '', args: []);
  }

  /// `PIN set successfully`
  String get pinSetSuccess {
    return Intl.message('PIN set successfully', name: 'pinSetSuccess', desc: '', args: []);
  }

  /// `Edit unlocked`
  String get editUnlocked {
    return Intl.message('Edit unlocked', name: 'editUnlocked', desc: '', args: []);
  }

  /// `Edit locked`
  String get editLocked {
    return Intl.message('Edit locked', name: 'editLocked', desc: '', args: []);
  }

  /// `Lock Editing`
  String get lockEdit {
    return Intl.message('Lock Editing', name: 'lockEdit', desc: '', args: []);
  }

  /// `Unlock Editing`
  String get unlockEdit {
    return Intl.message('Unlock Editing', name: 'unlockEdit', desc: '', args: []);
  }

  /// `Confirm`
  String get confirmPin {
    return Intl.message('Confirm', name: 'confirmPin', desc: '', args: []);
  }

  /// `Current PIN is required`
  String get currentPinRequired {
    return Intl.message('Current PIN is required', name: 'currentPinRequired', desc: '', args: []);
  }

  /// `Current PIN is incorrect`
  String get incorrectCurrentPin {
    return Intl.message('Current PIN is incorrect', name: 'incorrectCurrentPin', desc: '', args: []);
  }

  /// `Policies`
  String get policies => Intl.message('Policies', name: 'policies', desc: '', args: []);

  /// `Privacy Policy`
  String get privacyPolicy => Intl.message('Privacy Policy', name: 'privacyPolicy', desc: '', args: []);

  /// `Terms & Conditions`
  String get termsAndConditions => Intl.message('Terms & Conditions', name: 'termsAndConditions', desc: '', args: []);

  /// `Support Ticket`
  String get supportTicket => Intl.message('Support Ticket', name: 'supportTicket', desc: '', args: []);

  /// `For Urgent Issues`
  String get urgentIssues => Intl.message('For Urgent Issues', name: 'urgentIssues', desc: '', args: []);

  /// `Contact us via WhatsApp`
  String get urgentIssuesDesc => Intl.message('Contact us via WhatsApp', name: 'urgentIssuesDesc', desc: '', args: []);

  /// `Issue Type`
  String get issueType => Intl.message('Issue Type', name: 'issueType', desc: '', args: []);

  /// `Select issue type`
  String get selectIssueType => Intl.message('Select issue type', name: 'selectIssueType', desc: '', args: []);

  /// `Enter issue type`
  String get enterIssueType => Intl.message('Enter issue type', name: 'enterIssueType', desc: '', args: []);

  /// `Subject`
  String get subject => Intl.message('Subject', name: 'subject', desc: '', args: []);

  /// `Enter subject (optional)`
  String get enterSubject => Intl.message('Enter subject (optional)', name: 'enterSubject', desc: '', args: []);

  /// `Message`
  String get messageLabel => Intl.message('Message', name: 'messageLabel', desc: '', args: []);

  /// `Write your message here`
  String get enterMessage => Intl.message('Write your message here', name: 'enterMessage', desc: '', args: []);

  /// `Attachment`
  String get attachment => Intl.message('Attachment', name: 'attachment', desc: '', args: []);

  /// `Choose File`
  String get chooseFile => Intl.message('Choose File', name: 'chooseFile', desc: '', args: []);

  /// `Send Ticket`
  String get sendTicket => Intl.message('Send Ticket', name: 'sendTicket', desc: '', args: []);

  /// `Ticket created successfully`
  String get ticketCreatedSuccess => Intl.message('Ticket created successfully', name: 'ticketCreatedSuccess', desc: '', args: []);

  /// `Retry`
  String get retry => Intl.message('Retry', name: 'retry', desc: '', args: []);

  /// `Failed to load profile data`
  String get failedToLoadProfile => Intl.message('Failed to load profile data', name: 'failedToLoadProfile', desc: '', args: []);
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
  /// `Want to join your store?`
  String get wantToJoin => Intl.message('Want to join your store?', name: 'wantToJoin', desc: '', args: []);

  /// `Submit join request`
  String get submitJoinRequest => Intl.message('Submit join request', name: 'submitJoinRequest', desc: '', args: []);

  /// `Report order / customer`
  String get reportOrder => Intl.message('Report order / customer', name: 'reportOrder', desc: '', args: []);

  /// `Report reason`
  String get reportReason => Intl.message('Report reason', name: 'reportReason', desc: '', args: []);

  /// `— Select reason —`
  String get selectReason => Intl.message('— Select reason —', name: 'selectReason', desc: '', args: []);

  /// `Fake order`
  String get fakeOrder => Intl.message('Fake order', name: 'fakeOrder', desc: '', args: []);

  /// `No answer`
  String get noAnswer => Intl.message('No answer', name: 'noAnswer', desc: '', args: []);

  /// `Refused delivery`
  String get refusedDelivery => Intl.message('Refused delivery', name: 'refusedDelivery', desc: '', args: []);

  /// `Wrong price`
  String get wrongPrice => Intl.message('Wrong price', name: 'wrongPrice', desc: '', args: []);

  /// `Bad behavior`
  String get badBehavior => Intl.message('Bad behavior', name: 'badBehavior', desc: '', args: []);

  /// `Other`
  String get otherReason => Intl.message('Other', name: 'otherReason', desc: '', args: []);

  /// `Additional details (optional)`
  String get optionalDetails => Intl.message('Additional details (optional)', name: 'optionalDetails', desc: '', args: []);

  /// `Submit report`
  String get sendReport => Intl.message('Submit report', name: 'sendReport', desc: '', args: []);

  /// `Report submitted successfully`
  String get reportSent => Intl.message('Report submitted successfully', name: 'reportSent', desc: '', args: []);

}
