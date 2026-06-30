import 'package:flutter/material.dart';

class ActivityModel {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String timeAgo;
  final String type;
  final String name;
  final double amount;
  final IconData icon;
  final Color iconColor;
  final Map<String, dynamic>? metadata;

  ActivityModel({
    this.id = '',
    required this.title,
    this.subtitle = '',
    this.description = '',
    required this.timeAgo,
    this.type = 'general',
    this.name = '',
    this.amount = 0,
    required this.icon,
    required this.iconColor,
    this.metadata,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    final type = json['type'] ?? json['activity_type'] ?? 'general';
    final name =
        json['name'] ?? json['customer_name'] ?? json['institution_name'] ?? '';
    final amount = json['amount'] != null
        ? (json['amount'] is int ? json['amount'].toDouble() : json['amount'])
        : 0.0;
    final description = json['description'] ?? json['subtitle'] ?? '';
    final metadata = json['metadata'] as Map<String, dynamic>?;

    return ActivityModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? _getDefaultTitle(type, name),
      subtitle: json['subtitle'] ?? '',
      description: description,
      timeAgo: json['time_ago'] ?? json['created_at'] ?? '',
      type: type,
      name: name,
      amount: amount,
      icon: _getIconFromString(json['icon'] ?? _getIconForType(type)),
      iconColor: _getColorFromString(
        json['icon_color'] ?? _getColorForType(type),
      ),
      metadata: metadata,
    );
  }

  /// ✅ الحصول على الوصف باللغة العربية
  String getArabicDescription() {
    switch (type) {
      case 'customer_registration':
        return '✅ تم تسجيل عميل جديد: $name';
      case 'customer_created':
        return '✅ تم إنشاء عميل جديد: $name';
      case 'institution_registration':
        return '🏢 تم تسجيل مؤسسة جديدة: $name';
      case 'institution_created':
        return '🏢 تم إنشاء مؤسسة جديدة: $name';
      case 'commission_paid':
        return '💰 تم دفع عمولة بقيمة ${_formatCurrency(amount)} للمسوق $name';
      case 'commission_created':
        return '💰 تم إنشاء عمولة بقيمة ${_formatCurrency(amount)} للمسوق $name';
      case 'renewal':
        return '🔄 تم تجديد عضوية $name';
      case 'customer_renewed':
        return '🔄 تم تجديد عضوية العميل: $name';
      case 'institution_renewed':
        return '🔄 تم تجديد اتفاقية المؤسسة: $name';
      case 'login':
        return '🔑 قام $name بتسجيل الدخول';
      case 'logout':
        return '🚪 قام $name بتسجيل الخروج';
      case 'discount_approved':
        return '✅ تم الموافقة على خصم بقيمة ${_formatCurrency(amount)} لـ $name';
      case 'discount_rejected':
        return '❌ تم رفض خصم بقيمة ${_formatCurrency(amount)} لـ $name';
      case 'fingerprint_registered':
        return '👆 تم تسجيل بصمة الإصبع لـ $name';
      case 'password_changed':
        return '🔑 تم تغيير كلمة المرور لـ $name';
      case 'status_updated':
        return '📊 تم تحديث حالة $name';
      case 'payment_received':
        return '💳 تم استلام مبلغ ${_formatCurrency(amount)} من $name';
      case 'payment_sent':
        return '💸 تم إرسال مبلغ ${_formatCurrency(amount)} إلى $name';
      case 'agreement_signed':
        return '📝 تم توقيع اتفاقية مع $name';
      case 'agreement_expired':
        return '⏰ انتهت اتفاقية $name';
      case 'user_activated':
        return '✅ تم تفعيل حساب $name';
      case 'user_deactivated':
        return '⛔ تم تعطيل حساب $name';
      case 'marketer_added':
        return '👤 تم إضافة مسوق جديد: $name';
      case 'marketer_updated':
        return '✏️ تم تحديث بيانات المسوق: $name';
      case 'marketer_deleted':
        return '🗑️ تم حذف المسوق: $name';
      case 'customer_updated':
        return '✏️ تم تحديث بيانات العميل: $name';
      case 'customer_deleted':
        return '🗑️ تم حذف العميل: $name';
      case 'institution_updated':
        return '✏️ تم تحديث بيانات المؤسسة: $name';
      case 'institution_deleted':
        return '🗑️ تم حذف المؤسسة: $name';
      default:
        return description.isNotEmpty ? description : title;
    }
  }

  /// ✅ تنسيق العملة بالريال اليمني
  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M ر.ي';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K ر.ي';
    }
    return '${value.toStringAsFixed(0)} ر.ي';
  }

  /// ✅ الحصول على العنوان الافتراضي حسب النوع
  static String _getDefaultTitle(String type, String name) {
    switch (type) {
      case 'customer_registration':
      case 'customer_created':
        return 'عميل جديد';
      case 'institution_registration':
      case 'institution_created':
        return 'مؤسسة جديدة';
      case 'commission_paid':
        return 'دفع عمولة';
      case 'commission_created':
        return 'إنشاء عمولة';
      case 'renewal':
      case 'customer_renewed':
      case 'institution_renewed':
        return 'تجديد';
      case 'login':
        return 'تسجيل دخول';
      case 'logout':
        return 'تسجيل خروج';
      case 'discount_approved':
        return 'موافقة على خصم';
      case 'discount_rejected':
        return 'رفض خصم';
      case 'fingerprint_registered':
        return 'تسجيل بصمة';
      case 'password_changed':
        return 'تغيير كلمة مرور';
      case 'status_updated':
        return 'تحديث حالة';
      case 'payment_received':
        return 'استلام مبلغ';
      case 'payment_sent':
        return 'إرسال مبلغ';
      case 'agreement_signed':
        return 'توقيع اتفاقية';
      case 'agreement_expired':
        return 'انتهاء اتفاقية';
      case 'user_activated':
        return 'تفعيل حساب';
      case 'user_deactivated':
        return 'تعطيل حساب';
      case 'marketer_added':
        return 'إضافة مسوق';
      case 'marketer_updated':
        return 'تحديث مسوق';
      case 'marketer_deleted':
        return 'حذف مسوق';
      case 'customer_updated':
        return 'تحديث عميل';
      case 'customer_deleted':
        return 'حذف عميل';
      case 'institution_updated':
        return 'تحديث مؤسسة';
      case 'institution_deleted':
        return 'حذف مؤسسة';
      default:
        return 'نشاط جديد';
    }
  }

  /// ✅ الحصول على الأيقونة حسب النوع
  static String _getIconForType(String type) {
    switch (type) {
      case 'customer_registration':
      case 'customer_created':
        return 'person_add';
      case 'institution_registration':
      case 'institution_created':
        return 'business';
      case 'commission_paid':
        return 'paid';
      case 'commission_created':
        return 'receipt_long';
      case 'renewal':
      case 'customer_renewed':
      case 'institution_renewed':
        return 'autorenew';
      case 'login':
        return 'login';
      case 'logout':
        return 'logout';
      case 'discount_approved':
        return 'check_circle';
      case 'discount_rejected':
        return 'cancel';
      case 'fingerprint_registered':
        return 'fingerprint';
      case 'password_changed':
        return 'lock_reset';
      case 'status_updated':
        return 'update';
      case 'payment_received':
        return 'payments';
      case 'payment_sent':
        return 'send_money';
      case 'agreement_signed':
        return 'assignment';
      case 'agreement_expired':
        return 'timer_off';
      case 'user_activated':
        return 'verified';
      case 'user_deactivated':
        return 'block';
      case 'marketer_added':
        return 'person_add';
      case 'marketer_updated':
        return 'edit';
      case 'marketer_deleted':
        return 'delete_forever';
      case 'customer_updated':
        return 'edit';
      case 'customer_deleted':
        return 'delete_forever';
      case 'institution_updated':
        return 'edit';
      case 'institution_deleted':
        return 'delete_forever';
      default:
        return 'history';
    }
  }

  /// ✅ الحصول على اللون حسب النوع
  static String _getColorForType(String type) {
    switch (type) {
      case 'customer_registration':
      case 'customer_created':
      case 'user_activated':
      case 'discount_approved':
        return 'green';
      case 'institution_registration':
      case 'institution_created':
      case 'agreement_signed':
        return 'blue';
      case 'commission_paid':
      case 'payment_received':
        return 'green';
      case 'commission_created':
        return 'purple';
      case 'renewal':
      case 'customer_renewed':
      case 'institution_renewed':
        return 'teal';
      case 'login':
        return 'blue';
      case 'logout':
        return 'red';
      case 'discount_rejected':
      case 'agreement_expired':
      case 'user_deactivated':
        return 'red';
      case 'fingerprint_registered':
        return 'indigo';
      case 'password_changed':
        return 'orange';
      case 'status_updated':
        return 'amber';
      case 'payment_sent':
        return 'red';
      case 'marketer_added':
        return 'purple';
      case 'marketer_updated':
      case 'customer_updated':
      case 'institution_updated':
        return 'orange';
      case 'marketer_deleted':
      case 'customer_deleted':
      case 'institution_deleted':
        return 'red';
      default:
        return 'grey';
    }
  }

  /// ✅ الحصول على الأيقونة من الاسم
  static IconData _getIconFromString(String iconName) {
    switch (iconName) {
      case 'person_add':
        return Icons.person_add_rounded;
      case 'business':
        return Icons.business_rounded;
      case 'paid':
        return Icons.paid_rounded;
      case 'receipt_long':
        return Icons.receipt_long_rounded;
      case 'autorenew':
        return Icons.autorenew_rounded;
      case 'login':
        return Icons.login_rounded;
      case 'logout':
        return Icons.logout_rounded;
      case 'check_circle':
        return Icons.check_circle_rounded;
      case 'cancel':
        return Icons.cancel_rounded;
      case 'fingerprint':
        return Icons.fingerprint_rounded;
      case 'lock_reset':
        return Icons.lock_reset_rounded;
      case 'update':
        return Icons.update_rounded;
      case 'payments':
        return Icons.payments_rounded;
      // case 'send_money':
      //   return Icons.send_money_rounded;
      case 'assignment':
        return Icons.assignment_rounded;
      case 'timer_off':
        return Icons.timer_off_rounded;
      case 'verified':
        return Icons.verified_rounded;
      case 'block':
        return Icons.block_rounded;
      case 'edit':
        return Icons.edit_rounded;
      case 'delete_forever':
        return Icons.delete_forever_rounded;
      case 'add_circle':
        return Icons.add_circle_rounded;
      case 'visibility':
        return Icons.visibility_rounded;
      case 'history':
      default:
        return Icons.history_rounded;
    }
  }

  /// ✅ الحصول على اللون من الاسم
  static Color _getColorFromString(String colorName) {
    switch (colorName) {
      case 'green':
        return Colors.green.shade600;
      case 'blue':
        return Colors.blue.shade600;
      case 'red':
        return Colors.red.shade600;
      case 'teal':
        return Colors.teal.shade600;
      case 'orange':
        return Colors.orange.shade600;
      case 'purple':
        return Colors.purple.shade600;
      case 'amber':
        return Colors.amber.shade700;
      case 'indigo':
        return Colors.indigo.shade600;
      case 'pink':
        return Colors.pink.shade600;
      case 'cyan':
        return Colors.cyan.shade600;
      case 'grey':
      default:
        return Colors.grey.shade600;
    }
  }

  /// ✅ التحقق من أن النشاط حديث
  bool isRecent() {
    return timeAgo.contains('دقيقة') ||
        timeAgo.contains('ساعة') ||
        timeAgo.contains('اليوم') ||
        timeAgo.contains('الآن');
  }

  /// ✅ الحصول على النوع المختصر للعرض
  String getShortType() {
    switch (type) {
      case 'customer_registration':
      case 'customer_created':
        return 'عميل';
      case 'institution_registration':
      case 'institution_created':
        return 'مؤسسة';
      case 'commission_paid':
      case 'commission_created':
        return 'عمولة';
      case 'renewal':
        return 'تجديد';
      default:
        return 'نشاط';
    }
  }

  /// ✅ نسخ من JSON مع تخصيص
  ActivityModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? timeAgo,
    String? type,
    String? name,
    double? amount,
    IconData? icon,
    Color? iconColor,
    Map<String, dynamic>? metadata,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      timeAgo: timeAgo ?? this.timeAgo,
      type: type ?? this.type,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      metadata: metadata ?? this.metadata,
    );
  }

  /// ✅ تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'time_ago': timeAgo,
      'type': type,
      'name': name,
      'amount': amount,
      'icon_color': _getColorName(iconColor),
      'metadata': metadata,
    };
  }

  /// ✅ الحصول على اسم اللون من القيمة
  String _getColorName(Color color) {
    if (color == Colors.green.shade600) return 'green';
    if (color == Colors.blue.shade600) return 'blue';
    if (color == Colors.red.shade600) return 'red';
    if (color == Colors.teal.shade600) return 'teal';
    if (color == Colors.orange.shade600) return 'orange';
    if (color == Colors.purple.shade600) return 'purple';
    if (color == Colors.amber.shade700) return 'amber';
    if (color == Colors.indigo.shade600) return 'indigo';
    if (color == Colors.pink.shade600) return 'pink';
    if (color == Colors.cyan.shade600) return 'cyan';
    return 'grey';
  }

  /// ✅ الحصول على أيقونة للعرض المختصر
  IconData getSmallIcon() {
    if (type.contains('customer') || type.contains('user')) {
      return Icons.person_rounded;
    }
    if (type.contains('institution') || type.contains('business')) {
      return Icons.business_rounded;
    }
    if (type.contains('commission') || type.contains('payment')) {
      return Icons.money_rounded;
    }
    if (type.contains('renewal')) {
      return Icons.refresh_rounded;
    }
    return Icons.circle_rounded;
  }

  /// ✅ الحصول على لون خلفية خفيف
  Color getLightBackground() {
    return iconColor.withOpacity(0.1);
  }
}

/// ✅ قائمة ثابتة للأنشطة الحديثة (للاختبار)
class ActivityDummyData {
  static List<ActivityModel> getRecentActivities() {
    return [
      ActivityModel(
        title: 'عميل جديد',
        subtitle: 'تم تسجيل عميل جديد محمد أحمد',
        timeAgo: 'منذ 5 دقائق',
        type: 'customer_registration',
        name: 'محمد أحمد',
        icon: Icons.person_add_rounded,
        iconColor: Colors.green.shade600,
      ),
      ActivityModel(
        title: 'مؤسسة جديدة',
        subtitle: 'تم تسجيل مؤسسة مطعم النخبة',
        timeAgo: 'منذ 30 دقيقة',
        type: 'institution_registration',
        name: 'مطعم النخبة',
        icon: Icons.business_rounded,
        iconColor: Colors.blue.shade600,
      ),
      ActivityModel(
        title: 'دفع عمولة',
        subtitle: 'تم دفع عمولة 400 ريال للمسوق علي',
        timeAgo: 'منذ ساعتين',
        type: 'commission_paid',
        name: 'علي',
        amount: 400,
        icon: Icons.paid_rounded,
        iconColor: Colors.green.shade600,
      ),
      ActivityModel(
        title: 'تجديد عضوية',
        subtitle: 'تم تجديد عضوية العميل سارة',
        timeAgo: 'منذ 3 ساعات',
        type: 'renewal',
        name: 'سارة',
        icon: Icons.autorenew_rounded,
        iconColor: Colors.teal.shade600,
      ),
    ];
  }
}
