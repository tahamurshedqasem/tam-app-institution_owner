import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/user_model.dart'; // ✅ ADD THIS IMPORT
// import '../models/customer_model.dart'; // ✅ ADD THIS IMPORT
// import '../models/commission_model.dart'; // ✅ ADD THIS IMPORT
class ApiService {
  static const String baseUrl = 'https://tam-app-production.up.railway.app/api';
// static const String baseUrl = 'http://127.0.0.1:8000/api';
  final http.Client _client = http.Client();

  // أضف هذه الدالة
  Map<String, String> _getHeaders(String? token) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // دوال المصادقة
  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: _getHeaders(null), // لا يحتاج token لتسجيل الدخول
            body: jsonEncode({'phone': phone, 'password': password}),
          )
          .timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Login failed');
      }
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow;
    }
  }

  Future<void> forgotPassword(String phone) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/auth/forgot-password'),
            headers: _getHeaders(null),
            body: jsonEncode({'phone': phone}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to send reset link');
      }
    } catch (e) {
      debugPrint('Forgot password error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String token,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/auth/change-password'),
            headers: _getHeaders(token),
            body: jsonEncode({
              'current_password': currentPassword,
              'new_password': newPassword,
              'new_password_confirmation': newPassword,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Failed to change password');
      }
    } catch (e) {
      debugPrint('Change password error: $e');
      rethrow;
    }
  }
  Future<Map<String, dynamic>> resetCustomerPassword(
    String token,
    String customerId,
  ) async {
    try {
      final response = await _client
       .post(
        Uri.parse('$baseUrl/admin/customers/$customerId/reset-password'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to reset password');
      }
    } catch (e) {
      throw Exception('Error resetting password: $e');
    }
  }

  /// ✅ تغيير كلمة المرور (لجميع الأدوار)
  Future<void> changeCustomerPassword(
    String token,
    String currentPassword,
    String newPassword,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/profile/change-password'),
            headers: _getHeaders(token),
            body: jsonEncode({
              'current_password': currentPassword,
              'new_password': newPassword,
              'confirm_password': newPassword,
            }),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('📡 Changing password at: $baseUrl/profile/change-password');
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (responseData['success'] == true) {
          return;
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to change password',
          );
        }
      } else if (response.statusCode == 422) {
        final errors = responseData['errors'] ?? {};
        final firstError = errors.isNotEmpty
            ? errors.values.first.first
            : 'بيانات غير صحيحة';
        throw Exception(firstError);
      } else {
        throw Exception(responseData['message'] ?? 'Failed to change password');
      }
    } catch (e) {
      debugPrint('❌ Change password error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getProfile(String token) async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/auth/me'), headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Failed to get profile');
      }
    } catch (e) {
      debugPrint('Get profile error: $e');
      rethrow;
    }
  }

  Future<void> logout(String token) async {
    try {
      final response = await _client
          .post(Uri.parse('$baseUrl/auth/logout'), headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to logout');
      }
    } catch (e) {
      debugPrint('Logout error: $e');
      rethrow;
    }
  }

  // دوال لوحة التحكم (Admin Dashboard)
  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> getAdminDashboard(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/admin/dashboard'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load dashboard');
      }
    } catch (e) {
      debugPrint('Get admin dashboard error: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> getRecentActivities(
    String token, {
    int limit = 5,
  }) async {
    try {
      final response = await _client
          .get(
            Uri.parse(
              '$baseUrl/admin/dashboard/recent-activities?limit=$limit',
            ),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        return [];
      }
    } catch (e) {
      debugPrint('Get recent activities error: $e');
      return [];
    }
  }

  Future<List<dynamic>> getTopMarketers(String token, {int limit = 3}) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/admin/dashboard/top-marketers?limit=$limit'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        return [];
      }
    } catch (e) {
      debugPrint('Get top marketers error: $e');
      return [];
    }
  }

  Future<List<dynamic>> getNewInstitutions(
    String token, {
    int limit = 4,
  }) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/admin/dashboard/new-institutions?limit=$limit'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        return [];
      }
    } catch (e) {
      debugPrint('Get new institutions error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getMonthlyStats(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/admin/dashboard/monthly-stats'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load monthly stats');
      }
    } catch (e) {
      debugPrint('Get monthly stats error: $e');
      rethrow;
    }
  }
 // أضف هذه الدوال إلى ApiService.dart

  // في ApiService.dart

  Future<Map<String, dynamic>> createCustomerMarketer(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere(
        (key, value) => value == null || value.toString().isEmpty,
      );

      debugPrint(
        'Creating customer marketer at: $baseUrl/admin/customer-marketers',
      );
      debugPrint('Data: ${jsonEncode(cleanedData)}');

      final response = await _client
          .post(
            Uri.parse('$baseUrl/admin/customer-marketers'),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      // ✅ التحقق من أن response.body ليس فارغاً
      if (response.body.isEmpty) {
        throw Exception('Empty response from server');
      }

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (responseData['success'] == true) {
          return responseData['data'];
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to create customer marketer',
          );
        }
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to create customer marketer',
        );
      }
    } catch (e) {
      debugPrint('Create customer marketer error: $e');
      rethrow;
    }
  }
  Future<Map<String, dynamic>> updateCustomerMarketer(
    String token,
    String marketerId,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _client
          .put(
            Uri.parse('$baseUrl/admin/customer-marketers/$marketerId'),
            headers: _getHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData['data'] ?? responseData;
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update customer marketer',
        );
      }
    } catch (e) {
      debugPrint('Update customer marketer error: $e');
      rethrow;
    }
  }


  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> getCustomerMarketers(
    String token, {
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
    String? performance,
    String? sortBy = 'created_at',
    String? sortDirection = 'desc',
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null && status.isNotEmpty) 'status': status,
        if (performance != null && performance.isNotEmpty)
          'performance': performance,
        if (sortBy != null) 'sort_by': sortBy,
        if (sortDirection != null) 'sort_direction': sortDirection,
      };

      final uri = Uri.parse(
        '$baseUrl/admin/customer-marketers',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load customer marketers');
      }
    } catch (e) {
      debugPrint('Get customer marketers error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCustomerMarketersStats(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/admin/customer-marketers/stats'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load customer marketers stats');
      }
    } catch (e) {
      debugPrint('Get customer marketers stats error: $e');
      rethrow;
    }
  }

  Future<void> updateMarketerStatus(
    String token,
    String marketerId,
    String status,
  ) async {
    try {
      final response = await _client
          .put(
            Uri.parse('$baseUrl/admin/customer-marketers/$marketerId/status'),
            headers: _getHeaders(token),
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to update status');
      }
    } catch (e) {
      debugPrint('Update marketer status error: $e');
      rethrow;
    }
  }

  Future<void> deleteMarketer(String token, String marketerId) async {
    try {
      final response = await _client
          .delete(
            Uri.parse('$baseUrl/admin/customer-marketers/$marketerId'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to delete marketer');
      }
    } catch (e) {
      debugPrint('Delete marketer error: $e');
      rethrow;
    }
  }
  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> getCustomerMarketerDetails(
    String token,
    String marketerId,
  ) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/admin/customer-marketers/$marketerId'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load customer marketer details');
      }
    } catch (e) {
      debugPrint('Get customer marketer details error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCustomersByMarketer(
    String token,
    String marketerId, {
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
        'marketer_id': marketerId,
      };

      final uri = Uri.parse(
        '$baseUrl/customers',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load customers');
      }
    } catch (e) {
      debugPrint('Get customers by marketer error: $e');
      rethrow;
    }
  }
  // أضف هذه الدوال إلى ApiService.dart

  

 
  

  
// في ApiService.dart

  // ✅ صحيح - استخدام المسار الصحيح مع الـ prefix
  Future<Map<String, dynamic>> createCustomer(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere(
        (key, value) => value == null || value.toString().isEmpty,
      );

      // استخدام المسار الصحيح مع prefix customer-marketer
      final url = '$baseUrl/customer-marketer/customers';

      debugPrint('Creating customer at: $url');
      debugPrint('Data: ${jsonEncode(cleanedData)}');

      final response = await _client
          .post(
            Uri.parse(url),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return responseData['data'];
      } else {
        throw Exception(responseData['message'] ?? 'Failed to create customer');
      }
    } catch (e) {
      debugPrint('Create customer error: $e');
      rethrow;
    }
  }

  // ==================== CUSTOMER API METHODS ====================

  Future<Map<String, dynamic>> getCustomers(
    String token, {
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
    String? marketerId,
    String sortBy = 'created_at',
    String sortDirection = 'desc',
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        'sort_by': sortBy,
        'sort_direction': sortDirection,
      };
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (marketerId != null && marketerId.isNotEmpty)
        queryParams['marketer_id'] = marketerId;

      final uri = Uri.parse(
        '$baseUrl/customers',
      ).replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to load customers');
      }
    } catch (e) {
      debugPrint('❌ Get customers error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCustomersStats(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/customers/stats'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load customer stats');
      }
    } catch (e) {
      debugPrint('❌ Get customers stats error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCustomerDetails(
    String token,
    String id,
  ) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/customers/$id'), headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load customer details');
      }
    } catch (e) {
      debugPrint('❌ Get customer details error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateCustomerStatus(
    String token,
    String id,
    String status,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/customers/$id/status'),
            headers: _getHeaders(token),
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to update customer status');
      }
    } catch (e) {
      debugPrint('❌ Update customer status error: $e');
      rethrow;
    }
  }

  Future<void> deleteCustomer(String token, String id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/customers/$id'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('Failed to delete customer');
      }
    } catch (e) {
      debugPrint('❌ Delete customer error: $e');
      rethrow;
    }
  }
  Future<Map<String, dynamic>> updateCustomer(
    String token,
    String customerId,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere((key, value) => value == null);

      // استخدام المسار الصحيح مع prefix customer-marketer
      final url = '$baseUrl/customer-marketer/customers/$customerId';

      final response = await _client
          .put(
            Uri.parse(url),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData['data'];
      } else {
        throw Exception(responseData['message'] ?? 'Failed to update customer');
      }
    } catch (e) {
      debugPrint('Update customer error: $e');
      rethrow;
    }
  }

  

  Future<Map<String, dynamic>> adminCreateCustomer(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere(
        (key, value) => value == null || value.toString().isEmpty,
      );

      // ✅ المسار الصحيح لإنشاء العميل
      final url = '$baseUrl/customers';

      debugPrint('Creating customer at: $url');
      debugPrint('Data: ${jsonEncode(cleanedData)}');

      final response = await http
          .post(
            Uri.parse(url),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to create customer');
      }
    } catch (e) {
      debugPrint('❌ Create customer error: $e');
      rethrow;
    }
  }

  /// ✅ تحديث بيانات عميل
  Future<Map<String, dynamic>> adminUpdateCustomer(
    String token,
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere(
        (key, value) => value == null || value.toString().isEmpty,
      );

      final url = '$baseUrl/customers/$id';

      debugPrint('Updating customer at: $url');
      debugPrint('Data: ${jsonEncode(cleanedData)}');

      final response = await http
          .put(
            Uri.parse(url),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to update customer');
      }
    } catch (e) {
      debugPrint('❌ Update customer error: $e');
      rethrow;
    }
  }

  /// ✅ حذف عميل
  

  /// ✅ تحديث حالة العميل
  Future<Map<String, dynamic>> adminUpdateCustomerStatus(
    String token,
    String id,
    String status,
  ) async {
    try {
      final url = '$baseUrl/customers/$id/status';

      debugPrint('Updating customer status at: $url');
      debugPrint('Status: $status');

      final response = await http
          .put(
            Uri.parse(url),
            headers: _getHeaders(token),
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update customer status',
        );
      }
    } catch (e) {
      debugPrint('❌ Update customer status error: $e');
      rethrow;
    }
  }
  // أضف هذه الدوال إلى ApiService.dart

  
  Future<Map<String, dynamic>> getCustomerTransactions(
    String token,
    String customerId, {
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      final uri = Uri.parse(
        '$baseUrl/customer-marketer/customers/$customerId/transactions',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load customer transactions');
      }
    } catch (e) {
      debugPrint('Get customer transactions error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> renewCustomerMembership(
    String token,
    String customerId,
    int months,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse(
              '$baseUrl/customer-marketer/customers/$customerId/renew-membership',
            ),
            headers: _getHeaders(token),
            body: jsonEncode({'months': months}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to renew membership');
      }
    } catch (e) {
      debugPrint('Renew membership error: $e');
      rethrow;
    }
  }

  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> getInstitutions(
    String token, {
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
    int? typeId,
    String? sortBy = 'created_at',
    String? sortDirection = 'desc',
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null && status.isNotEmpty) 'status': status,
        if (typeId != null) 'type_id': typeId.toString(),
        if (sortBy != null) 'sort_by': sortBy,
        if (sortDirection != null) 'sort_direction': sortDirection,
      };

      final uri = Uri.parse(
        '$baseUrl/institutions',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load institutions');
      }
    } catch (e) {
      debugPrint('Get institutions error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getInstitutionTypes(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/institutions/types'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Fetching institution types from: $baseUrl/institutions/types',
      );
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final types = data['data'];
          if (types is List) {
            return types.cast<Map<String, dynamic>>();
          }
          return [];
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load institution types',
          );
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to load institution types',
        );
      }
    } catch (e) {
      debugPrint('❌ Get institution types error: $e');
      return []; // ✅ إرجاع مصفوفة فارغة بدلاً من رمي Exception
    }
  }

  // Future<Map<String, dynamic>> createInstitutionType(
  //   String token,
  //   Map<String, dynamic> data,
  // ) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse('$baseUrl/institution-types/institutions'),
  //       headers: {
  //         'Authorization': 'Bearer $token',
  //         'Content-Type': 'application/json',
  //         'Accept': 'application/json',
  //       },
  //       body: jsonEncode(data),
  //     );

  //     if (response.statusCode == 201 || response.statusCode == 200) {
  //       final result = jsonDecode(response.body);
  //       return result['data'] ?? result;
  //     } else {
  //       final error = jsonDecode(response.body);
  //       throw Exception(
  //         error['message'] ?? 'Failed to create institution type',
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint('Error in createInstitutionType: $e');
  //     rethrow;
  //   }
  // }

// في api_service.dart

  // Future<Map<String, dynamic>> createInstitutionType(
  //   String token,
  //   Map<String, dynamic> data,
  // ) async {
  //   try {
  //     debugPrint('📤 Creating institution type');
  //     debugPrint('📤 Data: $data');
  //     debugPrint('📤 URL: $baseUrl/institution-types/institutions');

  //     final response = await http.post(
  //       Uri.parse('$baseUrl/institution-marketers/institutions/institutions'),
  //       headers: {
  //         'Authorization': 'Bearer $token',
  //         'Content-Type': 'application/json',
  //         'Accept': 'application/json',
  //       },
  //       body: jsonEncode(data),
  //     );

  //     debugPrint('📥 Response status: ${response.statusCode}');
  //     debugPrint('📥 Response body: ${response.body}');

  //     if (response.statusCode == 201 || response.statusCode == 200) {
  //       final result = jsonDecode(response.body);
  //       return result['data'] ?? result;
  //     } else {
  //       final error = jsonDecode(response.body);
  //       final errorMessage =
  //           error['message'] ?? 'Failed to create institution type';

  //       // ✅ عرض رسالة خطأ مفصلة
  //       if (response.statusCode == 403) {
  //         throw Exception('ليس لديك صلاحية لإضافة أنواع المؤسسات');
  //       } else if (response.statusCode == 401) {
  //         throw Exception('الرجاء تسجيل الدخول مرة أخرى');
  //       } else {
  //         throw Exception(errorMessage);
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint('❌ Error in createInstitutionType: $e');
  //     rethrow;
  //   }
  // }
  Future<Map<String, dynamic>> createInstitutionType(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      debugPrint('📤 Creating institution type');
      debugPrint('📤 Data: $data');

      // ✅ استخدام المسار الصحيح للمسوقين
      final url = '$baseUrl/institution-marketers/institutions/types';
      debugPrint('📤 URL: $url');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(data),
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['data'] ?? result;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(
          error['message'] ?? 'Failed to create institution type',
        );
      }
    } catch (e) {
      debugPrint('❌ Error in createInstitutionType: $e');
      rethrow;
    }
  }
  /// ✅ تحديث نوع مؤسسة
  Future<Map<String, dynamic>> updateInstitutionType(
    String token,
    int typeId,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/institution-types/institutions/$typeId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['data'] ?? result;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(
          error['message'] ?? 'Failed to update institution type',
        );
      }
    } catch (e) {
      debugPrint('Error in updateInstitutionType: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getInstitutionsStats(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/institutions/stats'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load institutions stats');
      }
    } catch (e) {
      debugPrint('Get institutions stats error: $e');
      rethrow;
    }
  }

  Future<void> deleteInstitution(String token, int institutionId) async {
    try {
      final response = await _client
          .delete(
            Uri.parse('$baseUrl/institutions/$institutionId'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to delete institution');
      }
    } catch (e) {
      debugPrint('Delete institution error: $e');
      rethrow;
    }
  }

  Future<void> updateInstitutionStatus(
    String token,
    int institutionId,
    String status,
  ) async {
    try {
      final response = await _client
          .put(
            Uri.parse('$baseUrl/institutions/$institutionId/status'),
            headers: _getHeaders(token),
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(
          data['message'] ?? 'Failed to update institution status',
        );
      }
    } catch (e) {
      debugPrint('Update institution status error: $e');
      rethrow;
    }
  }
  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> createInstitution(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere(
        (key, value) => value == null || value.toString().isEmpty,
      );

      debugPrint('Creating institution at: $baseUrl/institutions');
      debugPrint('Data: ${jsonEncode(cleanedData)}');

      final response = await _client
          .post(
            Uri.parse('$baseUrl/institutions'),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return responseData['data'];
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to create institution',
        );
      }
    } catch (e) {
      debugPrint('Create institution error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateInstitution(
    String token,
    int institutionId,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere((key, value) => value == null);

      final response = await _client
          .put(
            Uri.parse('$baseUrl/institutions/$institutionId'),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData['data'];
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update institution',
        );
      }
    } catch (e) {
      debugPrint('Update institution error: $e');
      rethrow;
    }
  }

  
// في ApiService.dart

Future<Map<String, dynamic>> getInstitutionDetails(
    String token,
    int institutionId,
  ) async {
    try {
      debugPrint('📊 Fetching institution details for ID: $institutionId');

      final response = await http.get(
        Uri.parse('$baseUrl/institutions/$institutionId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      debugPrint('📊 Response status: ${response.statusCode}');
      debugPrint('📊 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('📊 Parsed data: $data');

        // ✅ تأكد من إرجاع data['data'] وليس data نفسها
        if (data.containsKey('data')) {
          return data['data'] as Map<String, dynamic>;
        } else {
          return data as Map<String, dynamic>;
        }
      } else {
        throw Exception(
          'Failed to load institution details: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('❌ Get institution details error: $e');
      rethrow;
    }
  }


  Future<Map<String, dynamic>> renewInstitutionAgreement(
    String token,
    int institutionId,
    int months,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/institutions/$institutionId/renew-agreement'),
            headers: _getHeaders(token),
            body: jsonEncode({'months': months}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to renew agreement');
      }
    } catch (e) {
      debugPrint('Renew agreement error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateInstitutionDiscount(
    String token,
    int institutionId,
    double discountPercentage,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/institutions/$institutionId/update-discount'),
            headers: _getHeaders(token),
            body: jsonEncode({'discount_percentage': discountPercentage}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to update discount');
      }
    } catch (e) {
      debugPrint('Update discount error: $e');
      rethrow;
    }
  }
  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> getInstitutionMarketers(
    String token, {
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
    String? performance,
    String? sortBy = 'created_at',
    String? sortDirection = 'desc',
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null && status.isNotEmpty) 'status': status,
        if (performance != null && performance.isNotEmpty)
          'performance': performance,
        if (sortBy != null) 'sort_by': sortBy,
        if (sortDirection != null) 'sort_direction': sortDirection,
      };

      final uri = Uri.parse(
        '$baseUrl/admin/institution-marketers',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load institution marketers');
      }
    } catch (e) {
      debugPrint('Get institution marketers error: $e');
      rethrow;
    }
  }
    Future<Map<String, dynamic>> resetInstitutionOwnerPassword(
    String token,
    int institutionId,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/institution-marketers/institutions/$institutionId/reset-owner-password'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to reset owner password');
      }
    } catch (e) {
      debugPrint('Error in resetInstitutionOwnerPassword: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getInstitutionMarketersStats(
    String token,
  ) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/admin/institution-marketers/stats'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load institution marketers stats');
      }
    } catch (e) {
      debugPrint('Get institution marketers stats error: $e');
      rethrow;
    }
  }

  
  Future<void> updateInstitutionMarketerStatus(
    String token,
    String marketerId,
    String status,
  ) async {
    try {
      final response = await _client
          .put(
            Uri.parse(
              '$baseUrl/admin/institution-marketers/$marketerId/status',
            ),
            headers: _getHeaders(token),
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to update status');
      }
    } catch (e) {
      debugPrint('Update institution marketer status error: $e');
      rethrow;
    }
  }

  Future<void> deleteInstitutionMarketer(
    String token,
    String marketerId,
  ) async {
    try {
      final response = await _client
          .delete(
            Uri.parse('$baseUrl/admin/institution-marketers/$marketerId'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to delete marketer');
      }
    } catch (e) {
      debugPrint('Delete institution marketer error: $e');
      rethrow;
    }
  }
  // أضف هذه الدوال إلى ApiService.dart

   Future<Map<String, dynamic>> createInstitutionMarketer(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere(
        (key, value) => value == null || value.toString().isEmpty,
      );

      // ✅ التصحيح: استخدام المسار الصحيح
      final url = '$baseUrl/admin/institution-marketers';

      debugPrint('Creating institution marketer at: $url');
      debugPrint('Data: ${jsonEncode(cleanedData)}');

      final response = await _client
          .post(
            Uri.parse(url),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (responseData['success'] == true) {
          return responseData['data'] ?? responseData;
        }
        return responseData;
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to create institution marketer',
        );
      }
    } catch (e) {
      debugPrint('Create institution marketer error: $e');
      rethrow;
    }
  }

  

// في api_service.dart
// في api_service.dart

  Future<Map<String, dynamic>> updateInstitutionMarketer(
    String token,
    dynamic marketerId, // ✅ تغيير إلى dynamic لقبول كل من int و String
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere((key, value) => value == null);

      // ✅ تحويل إلى String
      final marketerIdString = marketerId.toString();

      debugPrint('📤 Updating institution marketer ID: $marketerIdString');
      debugPrint('📤 Data: $cleanedData');

      final response = await _client
          .put(
            Uri.parse('$baseUrl/admin/institution-marketers/$marketerIdString'),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData['data'] ?? responseData;
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update institution marketer',
        );
      }
    } catch (e) {
      debugPrint('❌ Update institution marketer error: $e');
      rethrow;
    }
  }

 // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> getInstitutionMarketerDetails(
    String token,
    String marketerId,
  ) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/admin/institution-marketers/$marketerId'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load institution marketer details');
      }
    } catch (e) {
      debugPrint('Get institution marketer details error: $e');
      rethrow;
    }
  }

  /// ✅ جلب المؤسسات المسجلة بواسطة مسوق معين
  // Future<Map<String, dynamic>> getInstitutionsByMarketer(
  //   String token,
  //   String marketerId, {
  //   int page = 1,
  //   int perPage = 15,
  //   String? search,
  //   String? status,
  // }) async {
  //   try {
  //     final queryParams = {
  //       'page': page.toString(),
  //       'per_page': perPage.toString(),
  //     };

  //     if (search != null && search.isNotEmpty) {
  //       queryParams['search'] = search;
  //     }
  //     if (status != null && status.isNotEmpty) {
  //       queryParams['status'] = status;
  //     }

  //     final uri = Uri.parse(
  //       '$baseUrl/institutions/marketer/$marketerId',
  //     ).replace(queryParameters: queryParams);

  //     final response = await http.get(
  //       uri,
  //       headers: {
  //         'Authorization': 'Bearer $token',
  //         'Accept': 'application/json',
  //       },
  //     );

  //     if (response.statusCode == 200) {
  //       return jsonDecode(response.body);
  //     } else {
  //       throw Exception('Failed to load institutions by marketer');
  //     }
  //   } catch (e) {
  //     debugPrint('Error in getInstitutionsByMarketer: $e');
  //     rethrow;
  //   }
  // }

  // في ملف api_service.dart
  Future<Map<String, dynamic>> getInstitutionsByMarketer(
    String token,
    dynamic marketerId, { // ✅ تغيير النوع إلى dynamic
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      // ✅ التأكد من تحويل marketerId إلى String
      final marketerIdString = marketerId.toString();

      final uri = Uri.parse(
        '$baseUrl/institutions/marketer/$marketerIdString',
      ).replace(queryParameters: queryParams);

      debugPrint('Request URL: $uri'); // للتصحيح

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'Failed to load institutions by marketer: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Error in getInstitutionsByMarketer: $e');
      rethrow;
    }
  }

  /// ✅ تحديث بيانات مالك المؤسسة
 Future<Map<String, dynamic>> updateInstitutionOwner(
    String token,
    int institutionId,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere((key, value) => value == null);

      debugPrint(
        '📤 Updating institution owner for institution ID: $institutionId',
      );
      debugPrint('📤 Data: $cleanedData');

      final response = await _client
          .put(
            Uri.parse(
              '$baseUrl/institution-marketers/institutions/$institutionId/update-owner',
            ),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData['data'] ?? responseData;
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update institution owner',
        );
      }
    } catch (e) {
      debugPrint('❌ Update institution owner error: $e');
      rethrow;
    }
  }

  /// ✅ جلب بيانات مالك المؤسسة
  Future<Map<String, dynamic>> getInstitutionOwner(
    String token,
    int institutionId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/institution-marketers/admin/institutions/$institutionId/owner'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'] ?? {};
      } else {
        throw Exception('Failed to load institution owner');
      }
    } catch (e) {
      debugPrint('Error in getInstitutionOwner: $e');
      rethrow;
    }
  }
  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> getCustomersReport(
    String token, {
    String? period,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, String>{
        if (period != null) 'period': period,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

      final uri = Uri.parse(
        '$baseUrl/admin/reports/customers',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load customers report');
      }
    } catch (e) {
      debugPrint('Get customers report error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getInstitutionsReport(
    String token, {
    String? period,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, String>{
        if (period != null) 'period': period,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

      final uri = Uri.parse(
        '$baseUrl/admin/reports/institutions',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load institutions report');
      }
    } catch (e) {
      debugPrint('Get institutions report error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getRevenueReport(
    String token, {
    String? period,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, String>{
        if (period != null) 'period': period,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

      final uri = Uri.parse(
        '$baseUrl/admin/reports/revenue',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load revenue report');
      }
    } catch (e) {
      debugPrint('Get revenue report error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCommissionsReport(
    String token, {
    String? period,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, String>{
        if (period != null) 'period': period,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

      final uri = Uri.parse(
        '$baseUrl/admin/reports/commissions',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load commissions report');
      }
    } catch (e) {
      debugPrint('Get commissions report error: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> getTopPerformers(
    String token, {
    int limit = 3,
    String? period,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
        if (period != null) 'period': period,
      };

      final uri = Uri.parse(
        '$baseUrl/admin/reports/top-performers',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load top performers');
      }
    } catch (e) {
      debugPrint('Get top performers error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getChartData(
    String token, {
    String? period,
  }) async {
    try {
      final queryParams = <String, String>{
        if (period != null) 'period': period,
      };

      final uri = Uri.parse(
        '$baseUrl/admin/reports/chart-data',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load chart data');
      }
    } catch (e) {
      debugPrint('Get chart data error: $e');
      rethrow;
    }
  }

  Future<void> exportReport(
    String token,
    String format, {
    String? period,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, String>{
        'format': format,
        if (period != null) 'period': period,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

      final uri = Uri.parse(
        '$baseUrl/admin/reports/export',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 60));

      if (response.statusCode != 200) {
        throw Exception('Failed to export report');
      }
    } catch (e) {
      debugPrint('Export report error: $e');
      rethrow;
    }
  }

  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> getFinancialStats(
    String token, {
    String? period,
  }) async {
    try {
      final queryParams = <String, String>{
        if (period != null) 'period': period,
      };

      // ✅ التصحيح: إزالة 'admin' من المسار
      final uri = Uri.parse(
        '$baseUrl/admin/financial/stats',
      ).replace(queryParameters: queryParams);

      debugPrint('📡 Fetching financial stats from: $uri');

      final response = await http
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(data['message'] ?? 'Failed to load financial stats');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to load financial stats',
        );
      }
    } catch (e) {
      debugPrint('❌ Get financial stats error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getFinancialChartData(
    String token, {
    String? period,
  }) async {
    try {
      final queryParams = <String, String>{
        if (period != null) 'period': period,
      };

      // ✅ التصحيح: إزالة 'admin' من المسار
      final uri = Uri.parse(
        '$baseUrl/admin/financial/chart-data',
      ).replace(queryParameters: queryParams);

      debugPrint('📡 Fetching financial chart data from: $uri');

      final response = await http
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(data['message'] ?? 'Failed to load chart data');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to load chart data');
      }
    } catch (e) {
      debugPrint('❌ Get financial chart data error: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> getRevenueDistribution(String token) async {
    try {
      // ✅ التصحيح: إزالة 'admin' من المسار
      final uri = Uri.parse('$baseUrl/admin/financial/revenue-distribution');

      debugPrint('📡 Fetching revenue distribution from: $uri');

      final response = await http
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load revenue distribution',
          );
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to load revenue distribution',
        );
      }
    } catch (e) {
      debugPrint('❌ Get revenue distribution error: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> getTopMarketersFinancial(
    String token, {
    int limit = 3,
  }) async {
    try {
      final queryParams = {'limit': limit.toString()};

      // ✅ التصحيح: إزالة 'admin' من المسار
      final uri = Uri.parse(
        '$baseUrl/admin/financial/top-marketers',
      ).replace(queryParameters: queryParams);

      debugPrint('📡 Fetching top marketers from: $uri');

      final response = await http
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(data['message'] ?? 'Failed to load top marketers');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to load top marketers');
      }
    } catch (e) {
      debugPrint('❌ Get top marketers financial error: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> getRecentTransactions(
    String token, {
    int limit = 4,
  }) async {
    try {
      final queryParams = {'limit': limit.toString()};

      // ✅ التصحيح: إزالة 'admin' من المسار
      final uri = Uri.parse(
        '$baseUrl/admin/financial/recent-transactions',
      ).replace(queryParameters: queryParams);

      debugPrint('📡 Fetching recent transactions from: $uri');

      final response = await http
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load recent transactions',
          );
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to load recent transactions',
        );
      }
    } catch (e) {
      debugPrint('❌ Get recent transactions error: $e');
      rethrow;
    }
  }

  // ==================== HELPER METHODS ====================

 
  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> getCustomerMarketerStats(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/customer-marketers/stats'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load customer marketer stats');
      }
    } catch (e) {
      debugPrint('Get customer marketer stats error: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> getCustomerMarketerActivities(
    String token, {
    int limit = 3,
  }) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/customer-marketer/my-activities?limit=$limit'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        return [];
      }
    } catch (e) {
      debugPrint('Get customer marketer activities error: $e');
      return [];
    }
  }
  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> createNewCustomer(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere(
        (key, value) => value == null || value.toString().isEmpty,
      );

      debugPrint('Creating customer at: $baseUrl/customer-marketer/customers');
      debugPrint('Data: ${jsonEncode(cleanedData)}');

      final response = await _client
          .post(
            Uri.parse('$baseUrl/customer-marketer/customers'),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return responseData['data'];
      } else {
        throw Exception(responseData['message'] ?? 'Failed to create customer');
      }
    } catch (e) {
      debugPrint('Create customer error: $e');
      rethrow;
    }
  }
  // أضف هذه الدوال إلى ApiService.dart

 // أضف هذه الدالة إلى ApiService.dart

  Future<Map<String, dynamic>> createCustomerWithBase64(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final url = Uri.parse('$baseUrl/customer-marketers/customers');

      debugPrint('📡 Making POST request to: $url');
      debugPrint(
        '🔑 Token: ${token.substring(0, token.length > 20 ? 20 : token.length)}...',
      );
      debugPrint('📦 Data keys: ${data.keys}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(data),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw http.ClientException('Request timeout after 30 seconds');
            },
          );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return responseData;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Server error: ${response.statusCode}';
        throw Exception(errorMessage);
      }
    } on http.ClientException catch (e) {
      debugPrint('❌ Network error: $e');
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      debugPrint('❌ Error: $e');
      rethrow;
    }
  }

  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> createNewInstitution(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere(
        (key, value) => value == null || value.toString().isEmpty,
      );

      debugPrint('Creating institution at: $baseUrl/institutions');
      debugPrint('Data: ${jsonEncode(cleanedData)}');

      final response = await _client
          .post(
            Uri.parse('$baseUrl/institutions'),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return responseData['data'];
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to create institution',
        );
      }
    } catch (e) {
      debugPrint('Create institution error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateNewInstitution(
    String token,
    int institutionId,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere((key, value) => value == null);

      final response = await _client
          .put(
            Uri.parse('$baseUrl/institution-marketers/institutions/$institutionId'),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData['data'];
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update institution',
        );
      }
    } catch (e) {
      debugPrint('Update institution error: $e');
      rethrow;
    }
  }

  // أضف هذه الدوال إلى ApiService.dart

  Future<Map<String, dynamic>> getInstitutionMarketerStats(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/institution-marketer/stats'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load institution marketer stats');
      }
    } catch (e) {
      debugPrint('Get institution marketer stats error: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> getInstitutionMarketerChartData(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/institution-marketer/chart-data'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        return [];
      }
    } catch (e) {
      debugPrint('Get institution marketer chart data error: $e');
      return [];
    }
  }

  Future<List<dynamic>> getInstitutionMarketerInstitutions(
    String token, {
    int limit = 3,
  }) async {
    try {
      final queryParams = {'limit': limit.toString()};
      final uri = Uri.parse(
        '$baseUrl/institution-marketer/institutions',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        return [];
      }
    } catch (e) {
      debugPrint('Get institution marketer institutions error: $e');
      return [];
    }
  }
  // أضف هذه الدوال إلى ApiService.dart

  // Future<Map<String, dynamic>> getOwnerInstitution(String token) async {
  //   try {
  //     final response = await _client
  //         .get(
  //           Uri.parse('$baseUrl/institution-owner/my-institution'),
  //           headers: _getHeaders(token),
  //         )
  //         .timeout(const Duration(seconds: 30));

  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       return data['data'];
  //     } else {
  //       throw Exception('Failed to load owner institution');
  //     }
  //   } catch (e) {
  //     debugPrint('Get owner institution error: $e');
  //     rethrow;
  //   }
  // }

 
  // أضف هذه الدوال إلى ApiService.dart
  // أضف هذه الدوال إلى ApiService.dart

 

  Future<Map<String, dynamic>> verifyCustomerByNumber(
    String token,
    String membershipNumber,
    int institutionId,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/institution-owner/verify-customer'),
            headers: _getHeaders(token),
            body: jsonEncode({
              'membership_number': membershipNumber,
              'institution_id': institutionId,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to verify customer');
      }
    } catch (e) {
      debugPrint('Verify customer by number error: $e');
      rethrow;
    }
  }

  
  // أضف هذه الدالة إلى ApiService.dart

  Future<Map<String, dynamic>> verifyFingerprint(
    String token,
    String phone,
    Map<String, dynamic> fingerprintData,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/institution-owner/verify-fingerprint'),
            headers: _getHeaders(token),
            body: jsonEncode({
              'phone': phone,
              'fingerprint_data': fingerprintData,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to verify fingerprint');
      }
    } catch (e) {
      debugPrint('Verify fingerprint error: $e');
      rethrow;
    }
  }
 Future<Map<String, dynamic>> approveDiscount(
    String token, {
    required int customerId,
    required int institutionId,
    double? originalAmount,
    String? notes,
  }) async {
    try {
      // ✅ استخدام Map<String, dynamic> بشكل صريح
      final Map<String, dynamic> data = {
        'customer_id': customerId,
        'institution_id': institutionId,
      };

      if (originalAmount != null) {
        data['original_amount'] = originalAmount;
      }

      if (notes != null && notes.isNotEmpty) {
        data['notes'] = notes;
      }

      debugPrint('Approve discount request: $data');

      final response = await _client
          .post(
            Uri.parse('$baseUrl/institution-owner/discounts/approve'),
            headers: _getHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 30));

      final result = jsonDecode(response.body);

      debugPrint('Approve discount response: $result');

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (result['success'] == true) {
          return result['data'];
        } else {
          throw Exception(result['message'] ?? 'Failed to approve discount');
        }
      } else {
        throw Exception(result['message'] ?? 'Failed to approve discount');
      }
    } catch (e) {
      debugPrint('Approve discount error: $e');
      rethrow;
    }
  }
  // في ApiService.dart

 /// ✅ جلب مؤسسة المالك الحالي
  Future<Map<String, dynamic>> getOwnerInstitution(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/institution-owner/my-institution'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Fetching owner institution from: $baseUrl/institution-owner/my-institution',
      );
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load owner institution',
          );
        }
      } else if (response.statusCode == 404) {
        // ✅ إذا لم تكن هناك مؤسسة، نعيد بيانات فارغة
        return {};
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ??
              'Failed to load owner institution: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('❌ Get owner institution error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyCustomerByPhone(
    String token,
    String phone,
    int institutionId,
  ) async {
    try {
      debugPrint('Verifying customer by phone: $phone');

      final response = await _client
          .post(
            Uri.parse('$baseUrl/institution-owner/verify-by-phone'),
            headers: _getHeaders(token),
            body: jsonEncode({'phone': phone, 'institution_id': institutionId}),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Verify by phone response status: ${response.statusCode}');
      debugPrint('Verify by phone response body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(data['message'] ?? 'Failed to verify customer');
        }
      } else {
        throw Exception(data['message'] ?? 'Failed to verify customer');
      }
    } catch (e) {
      debugPrint('Verify customer by phone error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCommissions(
    String token, {
    int? userId,
    String? role,
    String? status,
    String? fromDate,
    String? toDate,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (userId != null) queryParams['user_id'] = userId.toString();
      if (role != null) queryParams['role'] = role;
      if (status != null) queryParams['status'] = status;
      if (fromDate != null) queryParams['from_date'] = fromDate;
      if (toDate != null) queryParams['to_date'] = toDate;
      queryParams['page'] = page.toString();
      queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse(
        '$baseUrl/commissions',
      ).replace(queryParameters: queryParams);

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch commissions');
      }
    } catch (e) {
      debugPrint('❌ Error fetching commissions: $e');
      rethrow;
    }
  }

  /// GET /api/commissions/{id}
  Future<Map<String, dynamic>> getCommissionDetails(
    String token,
    int id,
  ) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/commissions/$id'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch commission details');
      }
    } catch (e) {
      debugPrint('❌ Error fetching commission details: $e');
      rethrow;
    }
  }

  /// PUT /api/commissions/{id}/pay
  Future<Map<String, dynamic>> payCommission(String token, int id) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/commissions/$id/pay'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to pay commission');
      }
    } catch (e) {
      debugPrint('❌ Error paying commission: $e');
      rethrow;
    }
  }

  /// GET /api/commissions/stats
  Future<Map<String, dynamic>> getCommissionStats(
    String token, {
    int? userId,
  }) async {
    try {
      final uri = userId != null
          ? Uri.parse('$baseUrl/commissions/stats?user_id=$userId')
          : Uri.parse('$baseUrl/commissions/stats');

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch commission stats');
      }
    } catch (e) {
      debugPrint('❌ Error fetching commission stats: $e');
      rethrow;
    }
  }

  /// GET /api/commissions/revenue-transactions
  Future<Map<String, dynamic>> getRevenueTransactions(
    String token, {
    String? type,
    String? status,
    String? fromDate,
    String? toDate,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (type != null) queryParams['type'] = type;
      if (status != null) queryParams['status'] = status;
      if (fromDate != null) queryParams['from_date'] = fromDate;
      if (toDate != null) queryParams['to_date'] = toDate;
      queryParams['page'] = page.toString();
      queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse(
        '$baseUrl/commissions/revenue-transactions',
      ).replace(queryParameters: queryParams);

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch revenue transactions');
      }
    } catch (e) {
      debugPrint('❌ Error fetching revenue transactions: $e');
      rethrow;
    }
  }

  /// GET /api/commissions/monthly-report
  Future<Map<String, dynamic>> getMonthlyReport(
    String token, {
    int? year,
    int? month,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (year != null) queryParams['year'] = year.toString();
      if (month != null) queryParams['month'] = month.toString();

      final uri = Uri.parse(
        '$baseUrl/commissions/monthly-report',
      ).replace(queryParameters: queryParams);

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch monthly report');
      }
    } catch (e) {
      debugPrint('❌ Error fetching monthly report: $e');
      rethrow;
    }
  }

  /// GET /api/commissions/marketer/{id}/stats
  Future<Map<String, dynamic>> getMarketerStats(
    String token,
    int marketerId,
  ) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/commissions/marketer/$marketerId/stats'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch marketer stats');
      }
    } catch (e) {
      debugPrint('❌ Error fetching marketer stats: $e');
      rethrow;
    }
  }

/// ✅ جلب بيانات المستخدم الحالي (من auth/me)
Future<Map<String, dynamic>> getUserProfile(String token) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/auth/me'), headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      debugPrint('📡 Fetching user profile from: $baseUrl/auth/me');
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(data['message'] ?? 'Failed to load user profile');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to load user profile');
      }
    } catch (e) {
      debugPrint('❌ Get user profile error: $e');
      rethrow;
    }
  }
 Future<Map<String, dynamic>> getCustomerProfile(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/customer/me'), // ✅ المسار الصحيح
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('📡 Fetching customer profile from: $baseUrl/customer/me');
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to load customer profile',
        );
      }
    } catch (e) {
      debugPrint('❌ Get customer profile error: $e');
      rethrow;
    }
  }
  /// ✅ جلب المؤسسات
Future<List<Map<String, dynamic>>> getCustomerInstitutions(
    String token, {
    String? search,
    int page = 1,
    int perPage = 100, // ✅ تغيير الـ default إلى 100 لعرض المزيد
    bool loadAll = true, // ✅ إضافة خيار تحميل الكل
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final uri = Uri.parse(
        '$baseUrl/customer/institutions',
      ).replace(queryParameters: queryParams);

      debugPrint('📡 Fetching institutions from: $uri');

      final response = await http
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final result = data['data'];

          // ✅ إذا كان loadAll == true، نحاول جلب جميع الصفحات
          if (loadAll) {
            final List<Map<String, dynamic>> allInstitutions = [];

            // محاولة استخراج البيانات من عدة تنسيقات محتملة
            List<dynamic> institutionsData = [];
            Map<String, dynamic> metaData = {};

            if (result is List) {
              // إذا كانت النتيجة مصفوفة مباشرة
              institutionsData = result;
            } else if (result is Map<String, dynamic>) {
              // إذا كانت النتيجة كائن مع data و meta
              institutionsData = result['data'] ?? [];
              metaData = result['meta'] ?? {};
            } else {
              // محاولة عامة
              institutionsData = result['data'] ?? result ?? [];
            }

            // إضافة الصفحة الأولى
            allInstitutions.addAll(
              institutionsData.cast<Map<String, dynamic>>(),
            );

            // الحصول على إجمالي الصفحات
            final totalPages = metaData['last_page'] ?? 1;
            final currentPage = metaData['current_page'] ?? 1;

            debugPrint(
              '📊 Total pages: $totalPages, Current page: $currentPage',
            );

            // جلب الصفحات المتبقية
            if (totalPages > 1) {
              for (int i = currentPage + 1; i <= totalPages; i++) {
                try {
                  final nextResponse = await http
                      .get(
                        Uri.parse(
                          '$baseUrl/customer/institutions?page=$i&per_page=$perPage',
                        ),
                        headers: _getHeaders(token),
                      )
                      .timeout(const Duration(seconds: 30));

                  if (nextResponse.statusCode == 200) {
                    final nextData = jsonDecode(nextResponse.body);
                    if (nextData['success'] == true) {
                      final nextResult = nextData['data'];
                      List<dynamic> nextInstitutions = [];

                      if (nextResult is List) {
                        nextInstitutions = nextResult;
                      } else if (nextResult is Map<String, dynamic>) {
                        nextInstitutions = nextResult['data'] ?? [];
                      } else {
                        nextInstitutions =
                            nextResult['data'] ?? nextResult ?? [];
                      }

                      allInstitutions.addAll(
                        nextInstitutions.cast<Map<String, dynamic>>(),
                      );
                      debugPrint(
                        '📊 Loaded page $i: ${nextInstitutions.length} institutions',
                      );
                    }
                  }
                } catch (e) {
                  debugPrint('⚠️ Error loading page $i: $e');
                }
              }
            }

            debugPrint(
              '✅ Total institutions loaded: ${allInstitutions.length}',
            );
            return allInstitutions;
          }

          // إذا لم يكن loadAll، نعيد البيانات كما هي
          if (result is List) {
            return result.cast<Map<String, dynamic>>();
          } else if (result is Map<String, dynamic>) {
            return (result['data'] ?? []).cast<Map<String, dynamic>>();
          }
          return [];
        } else {
          throw Exception(data['message'] ?? 'Failed to load institutions');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to load institutions');
      }
    } catch (e) {
      debugPrint('❌ Get institutions error: $e');
      return []; // ✅ إرجاع مصفوفة فارغة بدلاً من رمي Exception
    }
  }
  // ==================== NOTIFICATIONS API METHODS ====================

  /// ✅ جلب جميع الإشعارات
  Future<List<dynamic>> getNotifications(String token) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/notifications'), headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      debugPrint('📡 Fetching notifications from: $baseUrl/notifications');
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data']['notifications'] ?? data['data'];
        } else {
          throw Exception(data['message'] ?? 'Failed to load notifications');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to load notifications');
      }
    } catch (e) {
      debugPrint('❌ Get notifications error: $e');
      rethrow;
    }
  }

  /// ✅ جلب إشعارات المؤسسات فقط
  Future<List<dynamic>> getInstitutionNotifications(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/notifications/institution'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Fetching institution notifications from: $baseUrl/notifications/institution',
      );
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load institution notifications',
          );
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to load institution notifications',
        );
      }
    } catch (e) {
      debugPrint('❌ Get institution notifications error: $e');
      rethrow;
    }
  }

  /// ✅ جلب إشعارات التحقق فقط (الخاصة بالعميل)
  Future<List<dynamic>> getVerificationNotifications(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/notifications/verification'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Fetching verification notifications from: $baseUrl/notifications/verification',
      );
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load verification notifications',
          );
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to load verification notifications',
        );
      }
    } catch (e) {
      debugPrint('❌ Get verification notifications error: $e');
      rethrow;
    }
  }

  /// ✅ جلب الإشعارات حسب النوع المحدد
  Future<List<dynamic>> getNotificationsByType(
    String token,
    String type,
  ) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/notifications/by-type/$type'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Fetching notifications by type ($type) from: $baseUrl/notifications/by-type/$type',
      );
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(data['message'] ?? 'Failed to load notifications');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to load notifications');
      }
    } catch (e) {
      debugPrint('❌ Get notifications by type error: $e');
      rethrow;
    }
  }

  /// ✅ جلب عدد الإشعارات غير المقروءة
  Future<int> getUnreadNotificationsCount(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/notifications/unread-count'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Fetching unread count from: $baseUrl/notifications/unread-count',
      );
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data']['unread_count'] ?? 0;
        } else {
          throw Exception(data['message'] ?? 'Failed to load unread count');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to load unread count');
      }
    } catch (e) {
      debugPrint('❌ Get unread count error: $e');
      rethrow;
    }
  }

  /// ✅ جلب عدد الإشعارات غير المقروءة حسب النوع
  Future<int> getUnreadCountByType(String token, String type) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/notifications/unread-count/by-type/$type'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Fetching unread count by type ($type) from: $baseUrl/notifications/unread-count/by-type/$type',
      );
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data']['unread_count'] ?? 0;
        } else {
          throw Exception(data['message'] ?? 'Failed to load unread count');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to load unread count');
      }
    } catch (e) {
      debugPrint('❌ Get unread count by type error: $e');
      rethrow;
    }
  }

  /// ✅ جلب إشعارات مستخدم محدد (للمدير فقط)
  Future<List<dynamic>> getUserNotifications(String token, int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/notifications/user/$userId'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Fetching user notifications from: $baseUrl/notifications/user/$userId',
      );
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load user notifications',
          );
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to load user notifications',
        );
      }
    } catch (e) {
      debugPrint('❌ Get user notifications error: $e');
      rethrow;
    }
  }

  /// ✅ تحديد إشعار كمقروء
  Future<void> markNotificationAsRead(String token, String id) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/notifications/$id/read'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Marking notification as read: $baseUrl/notifications/$id/read',
      );
      debugPrint('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] != true) {
          throw Exception(
            data['message'] ?? 'Failed to mark notification as read',
          );
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to mark notification as read',
        );
      }
    } catch (e) {
      debugPrint('❌ Mark notification as read error: $e');
      rethrow;
    }
  }

  /// ✅ تحديد جميع الإشعارات كمقروءة
  Future<void> markAllNotificationsAsRead(String token) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/notifications/read-all'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Marking all notifications as read: $baseUrl/notifications/read-all',
      );
      debugPrint('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] != true) {
          throw Exception(data['message'] ?? 'Failed to mark all as read');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to mark all as read');
      }
    } catch (e) {
      debugPrint('❌ Mark all notifications as read error: $e');
      rethrow;
    }
  }

  /// ✅ حذف إشعار
  Future<void> deleteNotification(String token, String id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/notifications/$id'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('📡 Deleting notification: $baseUrl/notifications/$id');
      debugPrint('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] != true) {
          throw Exception(data['message'] ?? 'Failed to delete notification');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to delete notification',
        );
      }
    } catch (e) {
      debugPrint('❌ Delete notification error: $e');
      rethrow;
    }
  }

  /// ✅ مسح جميع الإشعارات
  Future<void> clearAllNotifications(String token) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/notifications/clear-all'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Clearing all notifications: $baseUrl/notifications/clear-all',
      );
      debugPrint('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] != true) {
          throw Exception(data['message'] ?? 'Failed to clear notifications');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to clear notifications',
        );
      }
    } catch (e) {
      debugPrint('❌ Clear all notifications error: $e');
      rethrow;
    }
  }

  /// ✅ جلب أنواع الإشعارات المتاحة
  Future<List<Map<String, dynamic>>> getNotificationTypes(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/notifications/types'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Fetching notification types from: $baseUrl/notifications/types',
      );
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['data']);
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load notification types',
          );
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          errorBody['message'] ?? 'Failed to load notification types',
        );
      }
    } catch (e) {
      debugPrint('❌ Get notification types error: $e');
      rethrow;
    }
  }

  /// ✅ إرسال إشعار (للمدير فقط)
  Future<Map<String, dynamic>> sendNotification(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/notifications/send'),
            headers: _getHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('📡 Sending notification to: $baseUrl/notifications/send');
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (responseData['success'] == true) {
          return responseData['data'] ?? {};
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to send notification',
          );
        }
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to send notification',
        );
      }
    } catch (e) {
      debugPrint('❌ Send notification error: $e');
      rethrow;
    }
  }

  /// ✅ إرسال إشعار لعميل محدد
  Future<Map<String, dynamic>> sendNotificationToCustomer(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/notifications/send-to-customer'),
            headers: _getHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint(
        '📡 Sending notification to customer: $baseUrl/notifications/send-to-customer',
      );
      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (responseData['success'] == true) {
          return responseData['data'] ?? {};
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to send notification',
          );
        }
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to send notification',
        );
      }
    } catch (e) {
      debugPrint('❌ Send notification to customer error: $e');
      rethrow;
    }
  }

/// ✅ إنشاء مؤسسة جديدة (للمسوق)
  Future<Map<String, dynamic>> createInstitutionByMarketer(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final cleanedData = Map<String, dynamic>.from(data);
      cleanedData.removeWhere(
        (key, value) => value == null || value.toString().isEmpty,
      );

      // ✅ المسار الصحيح لمسوق المؤسسات
      final url = '$baseUrl/institution-marketers/institutions';

      debugPrint('Creating institution by marketer at: $url');
      debugPrint('Data: ${jsonEncode(cleanedData)}');

      final response = await http
          .post(
            Uri.parse(url),
            headers: _getHeaders(token),
            body: jsonEncode(cleanedData),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return responseData['data'];
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to create institution',
        );
      }
    } catch (e) {
      debugPrint('❌ Create institution by marketer error: $e');
      rethrow;
    }
  }
  // ==================== PROFILE API METHODS ====================

/// ✅ جلب بيانات المستخدم الحالي
Future<Map<String, dynamic>> getUsersProfile(String token) async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: _getHeaders(token),
    ).timeout(const Duration(seconds: 30));

    debugPrint('📡 Fetching user profile from: $baseUrl/auth/me');
    debugPrint('📥 Response status: ${response.statusCode}');
    debugPrint('📥 Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to load user profile');
      }
    } else {
      final errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? 'Failed to load user profile');
    }
  } catch (e) {
    debugPrint('❌ Get user profile error: $e');
    rethrow;
  }
}

/// ✅ جلب بيانات العميل الحالي
Future<Map<String, dynamic>> getCustomersProfile(String token) async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/profile/me'),
      headers: _getHeaders(token),
    ).timeout(const Duration(seconds: 30));

    debugPrint('📡 Fetching customer profile from: $baseUrl/customers/me');
    debugPrint('📥 Response status: ${response.statusCode}');
    debugPrint('📥 Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to load customer profile');
      }
    } else if (response.statusCode == 403) {
      // المستخدم ليس عميلاً
      return {};
    } else {
      final errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? 'Failed to load customer profile');
    }
  } catch (e) {
    debugPrint('❌ Get customer profile error: $e');
    return {};
  }
}

/// ✅ تحديث الملف الشخصي
Future<Map<String, dynamic>> updateProfile(String token, Map<String, dynamic> data) async {
  try {
    final cleanedData = Map<String, dynamic>.from(data);
    cleanedData.removeWhere((key, value) => value == null || value.toString().isEmpty);

    final response = await http.put(
      Uri.parse('$baseUrl/customer/profile'),
      headers: _getHeaders(token),
      body: jsonEncode(cleanedData),
    ).timeout(const Duration(seconds: 30));

    debugPrint('📡 Updating profile at: $baseUrl/customer/profile');
    debugPrint('📥 Response status: ${response.statusCode}');
    debugPrint('📥 Response body: ${response.body}');

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      if (responseData['success'] == true) {
        return responseData['data'];
      } else {
        throw Exception(responseData['message'] ?? 'Failed to update profile');
      }
    } else {
      throw Exception(responseData['message'] ?? 'Failed to update profile');
    }
  } catch (e) {
    debugPrint('❌ Update profile error: $e');
    rethrow;
  }
}

/// ✅ تغيير كلمة المرور

/// ✅ جلب إحصائيات العميل
Future<Map<String, dynamic>> getCustomerStats(String token) async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/customer/stats'),
      headers: _getHeaders(token),
    ).timeout(const Duration(seconds: 30));

    debugPrint('📡 Fetching customer stats from: $baseUrl/customer/stats');
    debugPrint('📥 Response status: ${response.statusCode}');
    debugPrint('📥 Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to load customer stats');
      }
    } else {
      final errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? 'Failed to load customer stats');
    }
  } catch (e) {
    debugPrint('❌ Get customer stats error: $e');
    rethrow;
  }
}

/// ✅ تسجيل بصمة
Future<void> storeFingerprint(String token, Map<String, dynamic> fingerprintData) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/customer/fingerprint'),
      headers: _getHeaders(token),
      body: jsonEncode({
        'fingerprint_data': fingerprintData,
      }),
    ).timeout(const Duration(seconds: 30));

    debugPrint('📡 Storing fingerprint at: $baseUrl/customer/fingerprint');
    debugPrint('📥 Response status: ${response.statusCode}');
    debugPrint('📥 Response body: ${response.body}');

    final responseData = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(responseData['message'] ?? 'Failed to store fingerprint');
    }
  } catch (e) {
    debugPrint('❌ Store fingerprint error: $e');
    rethrow;
  }
}

/// ✅ حذف البصمة
Future<void> deleteFingerprint(String token) async {
  try {
    final response = await http.delete(
      Uri.parse('$baseUrl/customer/fingerprint'),
      headers: _getHeaders(token),
    ).timeout(const Duration(seconds: 30));

    debugPrint('📡 Deleting fingerprint at: $baseUrl/customer/fingerprint');
    debugPrint('📥 Response status: ${response.statusCode}');
    debugPrint('📥 Response body: ${response.body}');

    final responseData = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(responseData['message'] ?? 'Failed to delete fingerprint');
    }
  } catch (e) {
    debugPrint('❌ Delete fingerprint error: $e');
    rethrow;
  }
}
  dynamic _handleResponse(http.Response response) {
    if (kDebugMode) {
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      try {
        return json.decode(response.body);
      } catch (e) {
        return null;
      }
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized - Please login again');
    } else if (response.statusCode == 403) {
      throw Exception('Forbidden - You don\'t have permission');
    } else if (response.statusCode == 404) {
      throw Exception('Resource not found');
    } else if (response.statusCode == 422) {
      final data = json.decode(response.body);
      throw Exception(data['message'] ?? 'Validation error');
    } else {
      final data = json.decode(response.body);
      throw Exception(data['message'] ?? 'Server error');
    }
  }

  Map<String, dynamic> _getDefaultDashboardStats() => {
    'total_customers': 0,
    'active_customers': 0,
    'pending_customers': 0,
    'expired_customers': 0,
    'total_commissions': 0.0,
    'pending_commissions': 0.0,
    'paid_commissions': 0.0,
    'total_revenue': 0.0,
    'monthly_activity': 0,
    'customers_growth': 0.0,
    'commissions_growth': 0.0,
    'recent_customers': [],
    'recent_commissions': [],
  };

  Map<String, dynamic> _getDefaultCommissionStats() => {
    'total_commission': 0.0,
    'pending_commission': 0.0,
    'paid_commission': 0.0,
    'customers_count': 0,
    'active_customers': 0,
    'total_revenue': 0.0,
    'currency': 'YER',
    'monthly_breakdown': [],
  };

Future<Map<String, dynamic>> getDashboardStats(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/customer-marketer/dashboard/stats'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);

      if (data == null || data['success'] == false) {
        return _getDefaultDashboardStats();
      }

      return data['data'] ?? _getDefaultDashboardStats();
    } catch (e) {
      debugPrint('Get dashboard stats error: $e');
      return _getDefaultDashboardStats();
    }
  }

  /// GET /api/customer-marketer/dashboard/me
  Future<UserModel?> getMarketerProfile(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/customer-marketer/dashboard/me'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);

      if (data == null || data['success'] == false) {
        return null;
      }

      final userData = data['data'] ?? {};
      return UserModel.fromJson(userData);
    } catch (e) {
      debugPrint('Get marketer profile error: $e');
      return null;
    }
  }

  /// GET /api/customer-marketer/dashboard/summary
  Future<Map<String, dynamic>> getDashboardSummary(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/customer-marketer/dashboard/summary'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);

      if (data == null || data['success'] == false) {
        return _getDefaultDashboardStats();
      }

      return data['data'] ?? _getDefaultDashboardStats();
    } catch (e) {
      debugPrint('Get dashboard summary error: $e');
      return _getDefaultDashboardStats();
    }
  }

  /// GET /api/customer-marketer/dashboard/recent-activities
  Future<List<Map<String, dynamic>>> getCustomerRecentActivities(
    String token, {
    int limit = 10,
  }) async {
    try {
      final response = await _client
          .get(
            Uri.parse(
              '$baseUrl/customer-marketer/dashboard/recent-activities?limit=$limit',
            ),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);

      if (data == null || data['success'] == false) {
        return [];
      }

      final activities = data['data'] ?? [];
      return List<Map<String, dynamic>>.from(activities);
    } catch (e) {
      debugPrint('Get recent activities error: $e');
      return [];
    }
  }

  // ============================================================
  // 3. CUSTOMER MANAGEMENT ENDPOINTS
  // ============================================================

  /// GET /api/customer-marketer/dashboard/customers
  Future<Map<String, dynamic>> getDashboardCustomers(
    String token, {
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;

      final uri = Uri.parse(
        '$baseUrl/customer-marketer/dashboard/customers',
      ).replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);

      if (data == null || data['success'] == false) {
        return {
          'data': [],
          'meta': {
            'current_page': 1,
            'last_page': 1,
            'per_page': perPage,
            'total': 0,
          },
        };
      }

      return {
        'data': data['data'] ?? [],
        'meta':
            data['meta'] ??
            {
              'current_page': 1,
              'last_page': 1,
              'per_page': perPage,
              'total': 0,
            },
      };
    } catch (e) {
      debugPrint('Get dashboard customers error: $e');
      return {
        'data': [],
        'meta': {
          'current_page': 1,
          'last_page': 1,
          'per_page': perPage,
          'total': 0,
        },
      };
    }
  }

  /// GET /api/customer-marketer/dashboard/customers/{id}
  Future<Map<String, dynamic>?> getDashboardCustomer(
    String id,
    String token,
  ) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/customer-marketer/dashboard/customers/$id'),
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);

      if (data == null || data['success'] == false) {
        return null;
      }

      return data['data'] ?? {};
    } catch (e) {
      debugPrint('Get dashboard customer error: $e');
      return null;
    }
  }

  // ============================================================
// Institution Marketer Dashboard Endpoints
// ============================================================

/// GET /api/institution-marketer/dashboard/stats
Future<Map<String, dynamic>> getInstitutionMarketerStatsDashboard(String token) async {
  try {
    final response = await _client
        .get(
          Uri.parse('$baseUrl/institution-marketer/dashboard/stats'),
          headers: _getHeaders(token),
        )
        .timeout(const Duration(seconds: 30));

    final data = _handleResponse(response);

    if (data == null || data['success'] == false) {
      return _getDefaultInstitutionStats();
    }

    return data['data'] ?? _getDefaultInstitutionStats();
  } catch (e) {
    debugPrint('Get institution marketer stats error: $e');
    return _getDefaultInstitutionStats();
  }
}

/// GET /api/institution-marketer/dashboard/chart-data
Future<List<Map<String, dynamic>>> getInstitutionMarketerChartDataDashboard(
  String token,
) async {
  try {
    final response = await _client
        .get(
          Uri.parse('$baseUrl/institution-marketer/dashboard/chart-data'),
          headers: _getHeaders(token),
        )
        .timeout(const Duration(seconds: 30));

    final data = _handleResponse(response);

    if (data == null || data['success'] == false) {
      return [];
    }

    return List<Map<String, dynamic>>.from(data['data'] ?? []);
  } catch (e) {
    debugPrint('Get institution marketer chart data error: $e');
    return [];
  }
}

/// GET /api/institution-marketer/dashboard/institutions
Future<List<Map<String, dynamic>>> getInstitutionMarketerInstitutionsDashboard(
  String token, {
  int limit = 10,
}) async {
  try {
    final response = await _client
        .get(
          Uri.parse('$baseUrl/institution-marketer/dashboard/institutions?limit=$limit'),
          headers: _getHeaders(token),
        )
        .timeout(const Duration(seconds: 30));

    final data = _handleResponse(response);

    if (data == null || data['success'] == false) {
      return [];
    }

    return List<Map<String, dynamic>>.from(data['data'] ?? []);
  } catch (e) {
    debugPrint('Get institution marketer institutions error: $e');
    return [];
  }
}

/// GET /api/institution-marketer/dashboard/me
Future<UserModel?> getInstitutionMarketerProfile(String token) async {
  try {
    final response = await _client
        .get(
          Uri.parse('$baseUrl/institution-marketer/dashboard/me'),
          headers: _getHeaders(token),
        )
        .timeout(const Duration(seconds: 30));

    final data = _handleResponse(response);

    if (data == null || data['success'] == false) {
      return null;
    }

    final userData = data['data'] ?? {};
    return UserModel.fromJson(userData);
  } catch (e) {
    debugPrint('Get institution marketer profile error: $e');
    return null;
  }
}

/// GET /api/institution-marketer/dashboard/commission-stats
Future<Map<String, dynamic>> getInstitutionMarketerCommissionStats(
  String token,
) async {
  try {
    final response = await _client
        .get(
          Uri.parse('$baseUrl/institution-marketer/dashboard/commission-stats'),
          headers: _getHeaders(token),
        )
        .timeout(const Duration(seconds: 30));

    final data = _handleResponse(response);

    if (data == null || data['success'] == false) {
      return _getDefaultCommissionStats();
    }

    return data['data'] ?? _getDefaultCommissionStats();
  } catch (e) {
    debugPrint('Get institution marketer commission stats error: $e');
    return _getDefaultCommissionStats();
  }
}

/// GET /api/institution-marketer/dashboard/summary
Future<Map<String, dynamic>> getInstitutionMarketerSummary(String token) async {
  try {
    final response = await _client
        .get(
          Uri.parse('$baseUrl/institution-marketer/dashboard/summary'),
          headers: _getHeaders(token),
        )
        .timeout(const Duration(seconds: 30));

    final data = _handleResponse(response);

    if (data == null || data['success'] == false) {
      return _getDefaultInstitutionStats();
    }

    return data['data'] ?? _getDefaultInstitutionStats();
  } catch (e) {
    debugPrint('Get institution marketer summary error: $e');
    return _getDefaultInstitutionStats();
  }
}

// Default stats for institution marketer
Map<String, dynamic> _getDefaultInstitutionStats() => {
      'total_institutions': 0,
      'active_institutions': 0,
      'expired_institutions': 0,
      'pending_institutions': 0,
      'monthly_new': 0,
      'total_commissions': 0.0,
      'pending_commissions': 0.0,
      'paid_commissions': 0.0,
      'total_revenue': 0.0,
      'institutions_growth': 0.0,
      'active_growth': 0.0,
      'monthly_growth': 0.0,
    };

     Future<UserModel?> getCurrentUser(String token) async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/auth/me'), headers: _getHeaders(token))
          .timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);

      if (data == null || data['success'] == false) {
        return null;
      }

      // Extract user data from response
      final userData = data['data'] ?? data['user'] ?? data;
      return UserModel.fromJson(userData);
    } catch (e) {
      debugPrint('Get current user error: $e');
      return null;
    }
  }
  void dispose() {
    _client.close();
  }
}
