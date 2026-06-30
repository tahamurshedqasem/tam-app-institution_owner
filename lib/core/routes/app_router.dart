import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


import '../../features/auth/screens/login_screen.dart';
import '../../features/institution_owner/screens/institution_owner_dashboard.dart';
import '../../features/institution_owner/screens/customer_verification_screen.dart';


import '../../features/splash/screens/splash_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',

    routes: [
      /// Splash
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),

      /// Login
      GoRoute(path: '/login', builder: (context, state) => const InstitutionOwnerLoginScreen()),

      /// Customer
     
      /// Institution Owner
      GoRoute(
        path: '/institution-owner',
        builder: (context, state) => const InstitutionOwnerDashboard(),
      ),
       GoRoute(
        path: '/customer-verification',
        builder: (context, state) => const CustomerVerificationScreen(),

      ),
    ]
    
  );
}
