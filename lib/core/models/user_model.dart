import 'dart:convert';

class UserModel {
  final int id;
  final String? marketerId; // ✅ إضافة marketerId
  final String fullName;
  final String name;
  final String phone;
  final String? email;
  final String role;
  final String status;
  final String? region;
  final double totalCommission;
  final double pendingCommission;
  final double paidCommission;
  final double totalRevenue;
  final int customersCount;
  final int activeCustomers;
  final int pendingCustomers;
  final int expiredCustomers;
  final int institutionsCount;
  final String? createdAt;
  final String? updatedAt;
  final String? token;
  final List<Map<String, dynamic>>? recentCustomers;
  final List<Map<String, dynamic>>? recentCommissions;

  UserModel({
    required this.id,
    this.marketerId,
    required this.fullName,
    required this.name,
    required this.phone,
    this.email,
    required this.role,
    required this.status,
    this.region,
    this.totalCommission = 0.0,
    this.pendingCommission = 0.0,
    this.paidCommission = 0.0,
    this.totalRevenue = 0.0,
    this.customersCount = 0,
    this.activeCustomers = 0,
    this.pendingCustomers = 0,
    this.expiredCustomers = 0,
    this.institutionsCount = 0,
    this.createdAt,
    this.updatedAt,
    this.token,
    this.recentCustomers,
    this.recentCommissions,
  });

  // Static helper methods for safe conversion
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null) return parsed.toInt();
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  static String? _toString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  // Static helper to convert user data safely
  static Map<String, dynamic> _safeUserData(Map<String, dynamic>? userData) {
    if (userData == null) return {};
    return userData;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Safely extract user data
    final data = json['data'] ?? json;

    // Handle nested user data
    final userData = data['user'] ?? data;

    // Safely get recent customers
    List<Map<String, dynamic>>? recentCustomersList;
    if (data['recent_customers'] != null) {
      recentCustomersList = List<Map<String, dynamic>>.from(
        data['recent_customers'] ?? [],
      );
    } else if (userData['recent_customers'] != null) {
      recentCustomersList = List<Map<String, dynamic>>.from(
        userData['recent_customers'] ?? [],
      );
    }

    // Safely get recent commissions
    List<Map<String, dynamic>>? recentCommissionsList;
    if (data['recent_commissions'] != null) {
      recentCommissionsList = List<Map<String, dynamic>>.from(
        data['recent_commissions'] ?? [],
      );
    } else if (userData['recent_commissions'] != null) {
      recentCommissionsList = List<Map<String, dynamic>>.from(
        userData['recent_commissions'] ?? [],
      );
    }

    // ✅ جلب marketerId من عدة مصادر محتملة
    String? marketerId;
    if (userData['marketer_id'] != null) {
      marketerId = _toString(userData['marketer_id']);
    } else if (userData['id'] != null &&
        userData['role'] == 'institution_marketer') {
      marketerId = _toString(userData['id']);
    } else if (data['marketer_id'] != null) {
      marketerId = _toString(data['marketer_id']);
    }

    return UserModel(
      id: _toInt(userData['id'] ?? 0),
      marketerId: marketerId,
      fullName:
          userData['full_name']?.toString() ??
          userData['name']?.toString() ??
          '',
      name:
          userData['name']?.toString() ??
          userData['full_name']?.toString() ??
          '',
      phone: userData['phone']?.toString() ?? '',
      email: userData['email']?.toString(),
      role: userData['role']?.toString() ?? 'customer',
      status: userData['status']?.toString() ?? 'active',
      region: userData['region']?.toString(),
      totalCommission: _toDouble(
        userData['total_commission'] ?? userData['total_commissions'] ?? 0,
      ),
      pendingCommission: _toDouble(
        userData['pending_commission'] ?? userData['pending_commissions'] ?? 0,
      ),
      paidCommission: _toDouble(
        userData['paid_commission'] ?? userData['paid_commissions'] ?? 0,
      ),
      totalRevenue: _toDouble(userData['total_revenue'] ?? 0),
      customersCount: _toInt(
        userData['customers_count'] ?? userData['total_customers'] ?? 0,
      ),
      activeCustomers: _toInt(userData['active_customers'] ?? 0),
      pendingCustomers: _toInt(userData['pending_customers'] ?? 0),
      expiredCustomers: _toInt(userData['expired_customers'] ?? 0),
      institutionsCount: _toInt(userData['institutions_count'] ?? 0),
      createdAt: userData['created_at']?.toString(),
      updatedAt: userData['updated_at']?.toString(),
      token: userData['token']?.toString(),
      recentCustomers: recentCustomersList,
      recentCommissions: recentCommissionsList,
    );
  }

  factory UserModel.fromJsonString(String jsonString) {
    try {
      final Map<String, dynamic> json = jsonDecode(jsonString);
      return UserModel.fromJson(json);
    } catch (e) {
      return UserModel.empty();
    }
  }

  // Empty user factory
  factory UserModel.empty() {
    return UserModel(
      id: 0,
      fullName: '',
      name: '',
      phone: '',
      role: 'customer',
      status: 'inactive',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'marketer_id': marketerId,
      'full_name': fullName,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'status': status,
      'region': region,
      'total_commission': totalCommission,
      'pending_commission': pendingCommission,
      'paid_commission': paidCommission,
      'total_revenue': totalRevenue,
      'customers_count': customersCount,
      'active_customers': activeCustomers,
      'pending_customers': pendingCustomers,
      'expired_customers': expiredCustomers,
      'institutions_count': institutionsCount,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'token': token,
      'recent_customers': recentCustomers,
      'recent_commissions': recentCommissions,
    };
  }

  String toJsonString() {
    return jsonEncode(toJson());
  }

  // Role checks
  bool get isAdmin => role == 'admin';
  bool get isCustomer => role == 'customer';
  bool get isInstitutionOwner => role == 'institution_owner';
  bool get isInstitutionMarketer => role == 'institution_marketer';
  bool get isCustomerMarketer => role == 'customer_marketer';

  // Get role name in Arabic
  String get roleArabic {
    switch (role) {
      case 'admin':
        return 'مدير النظام';
      case 'customer':
        return 'عميل';
      case 'institution_owner':
        return 'مالك مؤسسة';
      case 'institution_marketer':
        return 'مسوق مؤسسات';
      case 'customer_marketer':
        return 'مسوق عملاء';
      default:
        return role;
    }
  }

  // Get role icon
  String get roleIcon {
    switch (role) {
      case 'admin':
        return '👑';
      case 'customer':
        return '👤';
      case 'institution_owner':
        return '🏢';
      case 'institution_marketer':
        return '📢';
      case 'customer_marketer':
        return '📢';
      default:
        return '👤';
    }
  }

  // Check if user is active
  bool get isActive => status == 'active';

  // Get full name with title
  String get displayName {
    if (fullName.isEmpty) return 'مستخدم';
    return fullName;
  }

  // Get short name for avatar
  String get initials {
    if (fullName.isEmpty) return '?';
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  // Get customer status summary
  String get customerStatusSummary {
    return 'إجمالي: $customersCount | نشط: $activeCustomers | معلق: $pendingCustomers | منتهي: $expiredCustomers';
  }

  // Get commission summary
  String get commissionSummary {
    return 'إجمالي: ${totalCommission.toStringAsFixed(0)} ر.س | معلق: ${pendingCommission.toStringAsFixed(0)} ر.س | مدفوع: ${paidCommission.toStringAsFixed(0)} ر.س';
  }

  // Get revenue summary
  String get revenueSummary {
    return '${totalRevenue.toStringAsFixed(0)} ر.س';
  }

  // Copy with modifications
  UserModel copyWith({
    int? id,
    String? marketerId,
    String? fullName,
    String? name,
    String? phone,
    String? email,
    String? role,
    String? status,
    String? region,
    double? totalCommission,
    double? pendingCommission,
    double? paidCommission,
    double? totalRevenue,
    int? customersCount,
    int? activeCustomers,
    int? pendingCustomers,
    int? expiredCustomers,
    int? institutionsCount,
    String? createdAt,
    String? updatedAt,
    String? token,
    List<Map<String, dynamic>>? recentCustomers,
    List<Map<String, dynamic>>? recentCommissions,
  }) {
    return UserModel(
      id: id ?? this.id,
      marketerId: marketerId ?? this.marketerId,
      fullName: fullName ?? this.fullName,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
      region: region ?? this.region,
      totalCommission: totalCommission ?? this.totalCommission,
      pendingCommission: pendingCommission ?? this.pendingCommission,
      paidCommission: paidCommission ?? this.paidCommission,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      customersCount: customersCount ?? this.customersCount,
      activeCustomers: activeCustomers ?? this.activeCustomers,
      pendingCustomers: pendingCustomers ?? this.pendingCustomers,
      expiredCustomers: expiredCustomers ?? this.expiredCustomers,
      institutionsCount: institutionsCount ?? this.institutionsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      token: token ?? this.token,
      recentCustomers: recentCustomers ?? this.recentCustomers,
      recentCommissions: recentCommissions ?? this.recentCommissions,
    );
  }

  // Validation
  bool get isValid {
    return id > 0 && fullName.isNotEmpty && phone.isNotEmpty;
  }

  // Get user summary for quick display
  Map<String, dynamic> get summary {
    return {
      'id': id,
      'marketer_id': marketerId,
      'name': fullName,
      'phone': phone,
      'email': email,
      'role': roleArabic,
      'role_icon': roleIcon,
      'status': status,
      'is_active': isActive,
      'customers_count': customersCount,
      'total_commission': totalCommission,
      'pending_commission': pendingCommission,
      'paid_commission': paidCommission,
    };
  }

  // Get dashboard stats for display
  Map<String, dynamic> get dashboardStats {
    return {
      'total_customers': customersCount,
      'active_customers': activeCustomers,
      'pending_customers': pendingCustomers,
      'expired_customers': expiredCustomers,
      'total_commissions': totalCommission,
      'pending_commissions': pendingCommission,
      'paid_commissions': paidCommission,
      'total_revenue': totalRevenue,
      'customers_count': customersCount,
    };
  }

  // Get recent activities
  List<Map<String, dynamic>> getRecentActivities({int limit = 5}) {
    List<Map<String, dynamic>> activities = [];

    if (recentCustomers != null) {
      for (var customer in recentCustomers!) {
        final user = customer['user'] ?? {};
        activities.add({
          'type': 'customer',
          'title': 'عميل جديد: ${user['full_name'] ?? 'غير معروف'}',
          'subtitle': 'رقم العضوية: ${customer['membership_number'] ?? ''}',
          'icon': 'person_add',
          'icon_color': 'green',
          'timestamp': customer['created_at'],
          'data': customer,
        });
      }
    }

    if (recentCommissions != null) {
      for (var commission in recentCommissions!) {
        final customer = commission['customer'] ?? {};
        final customerName = customer['full_name'] ?? 'عميل';
        activities.add({
          'type': 'commission',
          'title':
              'عمولة جديدة: ${(commission['amount'] ?? 0).toStringAsFixed(0)} ر.س',
          'subtitle': 'لـ $customerName',
          'icon': 'attach_money',
          'icon_color': 'orange',
          'timestamp': commission['created_at'],
          'data': commission,
        });
      }
    }

    // Sort by timestamp (newest first)
    activities.sort((a, b) {
      final aTime = a['timestamp'] ?? '';
      final bTime = b['timestamp'] ?? '';
      return bTime.compareTo(aTime);
    });

    return activities.take(limit).toList();
  }

  // Comparison
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'UserModel(id: $id, marketerId: $marketerId, fullName: $fullName, phone: $phone, email: $email, role: $role, customers: $customersCount, commissions: $totalCommission)';
  }
}
