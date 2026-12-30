import 'package:nobilmove_customer/view/screen/EditProfileScreen.dart';
import 'package:nobilmove_customer/view/screen/auth/PhoneVerificationScreen.dart';
import 'package:nobilmove_customer/view/screen/auth/login_screen.dart';
import 'package:nobilmove_customer/view/screen/auth/provider_otp_screen.dart';
import 'package:nobilmove_customer/view/screen/auth/signup_screen.dart';

import 'view/screen/LanguageScreen.dart';
import 'view/screen/settingsLanguageScreen.dart';
import 'package:flutter/material.dart';
import 'view/screen/home_screen.dart';
import 'view/screen/userTypeSelection_screen.dart';
import 'view/screen/provider/Home_provider_screen.dart';


class AppRoutes {
  static const String login = "/login";
  static const String signUp = "/sign-up";
  static const String home = "/home";
  static const String selectLanguage = "/select-language";
  static const String language = "/language";
  static const String homeProvider = "/home-provider";
  static const String selectType = "/select-type";
  static const String editProfile = "/edit-profile";
  static const String phoneVerification = "/phone-verification";
  static const String providerOtp = "/provider-otp";

  static Map<String, Widget Function(BuildContext)> routes = {
    login: (context) => const LoginScreen (),
    signUp: (context) => const SignUpScreen(),
    home: (context) => const HomeScreen(),
    selectLanguage: (context) => const SettingsLanguageScreen(),
    language: (context) => const LanguageScreen(),
    homeProvider: (context) => const HomeProviderScreen(),
    selectType: (context) => const UserTypeSelectionScreen(),
    editProfile: (context) => const EditProfileScreen(),
    phoneVerification: (context) => const PhoneVerificationScreen(),
    providerOtp: (context) => const ProviderOtpScreen(),
  };
}