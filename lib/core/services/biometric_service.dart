import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();

  Future<BiometricStatus> checkBiometricAvailability() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();

      if (!isDeviceSupported) {
        return BiometricStatus.notSupported;
      }

      if (!isAvailable) {
        return BiometricStatus.notAvailable;
      }

      return BiometricStatus.available;
    } catch (e) {
      debugPrint('Biometric check error: $e');
      return BiometricStatus.error;
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      final isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'سجل دخولك باستخدام بصمة الإصبع أو التعرف على الوجه',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      return isAuthenticated;
    } catch (e) {
      debugPrint('Biometric auth error: $e');
      return false;
    }
  }

  Future<bool> registerBiometric() async {
    try {
      final status = await checkBiometricAvailability();

      if (status != BiometricStatus.available) {
        return false;
      }

      // For registration, we just need to verify that biometrics work
      final isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'سجل بصمتك لتفعيل الدخول السريع',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      return isAuthenticated;
    } catch (e) {
      debugPrint('Biometric registration error: $e');
      return false;
    }
  }

  String getBiometricErrorMessage(BiometricStatus status) {
    switch (status) {
      case BiometricStatus.notSupported:
        return 'جهازك لا يدعم المصادقة البيومترية';
      case BiometricStatus.notAvailable:
        return 'المصادقة البيومترية غير متاحة على هذا الجهاز';
      case BiometricStatus.error:
        return 'حدث خطأ في المصادقة البيومترية';
      case BiometricStatus.available:
        return '';
    }
  }
}

enum BiometricStatus { available, notSupported, notAvailable, error }
