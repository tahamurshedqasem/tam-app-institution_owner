import 'dart:convert';
import 'package:flutter/foundation.dart'; // أضف هذا السطر
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class SecureStorageService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<void> saveCredentials(String phone, String password) async {
    await _secureStorage.write(key: 'saved_phone', value: phone);
    await _secureStorage.write(key: 'saved_password', value: password);
  }

  Future<String?> getSavedPhone() async {
    return await _secureStorage.read(key: 'saved_phone');
  }

  Future<String?> getSavedPassword() async {
    return await _secureStorage.read(key: 'saved_password');
  }

  Future<void> clearCredentials() async {
    await _secureStorage.delete(key: 'saved_phone');
    await _secureStorage.delete(key: 'saved_password');
  }

  Future<void> setRememberMe(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('remember_me', value);
  }

  Future<bool> getRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('remember_me') ?? false;
  }

  Future<void> saveUserData(UserModel user, String token) async {
    await _secureStorage.write(key: 'user_token', value: token);
    await _secureStorage.write(key: 'user_id', value: user.id.toString());
    await _secureStorage.write(key: 'user_name', value: user.fullName);
    await _secureStorage.write(key: 'user_phone', value: user.phone);
    await _secureStorage.write(key: 'user_role', value: user.role);
    await _secureStorage.write(
      key: 'user_data',
      value: jsonEncode(user.toJson()),
    );
  }

  Future<String?> getUserToken() async {
    return await _secureStorage.read(key: 'user_token');
  }

  Future<UserModel?> getUserData() async {
    final userDataString = await _secureStorage.read(key: 'user_data');
    if (userDataString != null) {
      try {
        final Map<String, dynamic> userMap = jsonDecode(userDataString);
        return UserModel.fromJson(userMap);
      } catch (e) {
        debugPrint('Error parsing user data: $e'); // الآن تعمل بشكل صحيح
        return null;
      }
    }
    return null;
  }

  Future<void> clearUserData() async {
    await _secureStorage.delete(key: 'user_token');
    await _secureStorage.delete(key: 'user_id');
    await _secureStorage.delete(key: 'user_name');
    await _secureStorage.delete(key: 'user_phone');
    await _secureStorage.delete(key: 'user_role');
    await _secureStorage.delete(key: 'user_data');
  }

  Future<void> setBiometricEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', value);
  }

  Future<bool> getBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('biometric_enabled') ?? false;
  }

  Future<bool> isLoggedIn() async {
    final token = await getUserToken();
    return token != null && token.isNotEmpty;
  }

  Future<String?> getUserRole() async {
    return await _secureStorage.read(key: 'user_role');
  }
  Future<void> saveLastLogin(String dateTime) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_login', dateTime);
  }

  Future<String?> getLastLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('last_login');
  }
}
