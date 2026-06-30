import 'package:flutter/material.dart';

// ---------- IMPORT SCREENS ----------
// ignore_for_file: constant_identifier_names

import 'screens/splash_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/farmer/farmer_home.dart';
import 'screens/customer/customer_home.dart';
import 'screens/farmer/post_crop_screen.dart';
import 'screens/customer/crop_detail_screen.dart';
import 'screens/common/settings_screen.dart';

// ---------- ROUTE NAMES ----------
const String ROUTE_SPLASH = '/splash';
const String ROUTE_ROLE = '/role';
const String ROUTE_LOGIN = '/login';
const String ROUTE_SIGNUP = '/signup';
const String ROUTE_FARMER_HOME = '/farmerHome';
const String ROUTE_CUSTOMER_HOME = '/customerHome';
const String ROUTE_POST_CROP = '/postCrop';
const String ROUTE_CROP_DETAIL = '/cropDetail';
const String ROUTE_SETTINGS = '/settings';
const String ROUTE_PAYMENT = '/payment';

// ---------- ROUTE MAP ----------
final Map<String, WidgetBuilder> routes = {
  ROUTE_SPLASH: (context) => const SplashScreen(),
  ROUTE_ROLE: (context) => const RoleSelectionScreen(),
  ROUTE_LOGIN: (context) => const LoginScreen(),
  ROUTE_SIGNUP: (context) => const SignupScreen(),
  ROUTE_FARMER_HOME: (context) => const FarmerHome(),
  ROUTE_CUSTOMER_HOME: (context) => const CustomerHome(),
  ROUTE_POST_CROP: (context) => const PostCropScreen(),
  ROUTE_CROP_DETAIL: (context) => const CropDetailScreen(),
  ROUTE_SETTINGS: (context) => const SettingsScreen(),
};
