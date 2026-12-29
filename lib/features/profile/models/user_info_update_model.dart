import 'package:razin_commerce_seller_flutter/config/app_constants.dart';

class UserInfoUpdateMode {
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String gender;
  final String dateOfBirth;

  UserInfoUpdateMode({
    required this.firstName,
    this.lastName = '',
    required this.email,
    required this.phone,
    this.gender = 'Male',
    this.dateOfBirth = '',
  });

  Map<String, dynamic> toJson() => {
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'phone': phone,
    'country': AppConstants.defaultCountryCode,
    'phone_code': AppConstants.defaultPhoneCode,
    'gender': gender,
    'date_of_birth': dateOfBirth,
  };
}
