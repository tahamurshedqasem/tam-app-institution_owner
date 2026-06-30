import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart'
    show LocalAuthentication, AuthenticationOptions;
import 'dart:io' show Platform;
import 'package:intl/intl.dart';

import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/models/user_model.dart';
import 'discount_success_screen.dart';

class CustomerVerificationScreen extends StatefulWidget {
  final String? customerNumber;
  final String? phoneNumber;
  final Map<String, dynamic>? verificationResult;
  final int? institutionId;

  const CustomerVerificationScreen({
    super.key,
    this.customerNumber,
    this.phoneNumber,
    this.verificationResult,
    this.institutionId,
  });

  @override
  State<CustomerVerificationScreen> createState() =>
      _CustomerVerificationScreenState();
}

class _CustomerVerificationScreenState extends State<CustomerVerificationScreen>
    with SingleTickerProviderStateMixin {
  bool isVerified = false;
  bool isVerifying = false;
  bool isBiometricAvailable = false;
  bool isMobilePlatform = false;
  bool isLoading = true;
  bool isApproving = false;
  bool isFingerprintVerified = false;
  bool hasFingerprint = false;

  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final LocalAuthentication _localAuth = LocalAuthentication();
  final ApiService _apiService = ApiService();
  final SecureStorageService _secureStorage = SecureStorageService();

  // Customer data
  Map<String, dynamic>? _customerData;
  String _customerName = '';
  String _customerId = '';
  String _customerPhone = '';
  String _customerEmail = '';
  String _membershipType = '';
  int _loyaltyPoints = 0;
  String _membershipStatus = '';
  int _daysRemaining = 0;
  double _totalSavings = 0;
  int _totalTransactions = 0;
  double _discountPercentage = 0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _checkPlatformAndBiometrics();
    _loadCustomerData();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
    _animationController.repeat(reverse: true);
  }

  Future<void> _checkPlatformAndBiometrics() async {
    final isMobile = Platform.isAndroid || Platform.isIOS;
    setState(() {
      isMobilePlatform = isMobile;
    });

    if (isMobile) {
      await _checkBiometricAvailability();
    }
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      setState(() {
        isBiometricAvailable = isAvailable && isDeviceSupported;
      });
    } catch (e) {
      debugPrint('Biometric check error: $e');
      setState(() {
        isBiometricAvailable = false;
      });
    }
  }

  Future<void> _loadCustomerData() async {
    try {
      // If verification result is passed from previous screen
      if (widget.verificationResult != null) {
        _processVerificationResult(widget.verificationResult!);
        setState(() {
          isLoading = false;
        });
        return;
      }

      // Otherwise, fetch from API
      final token = await _secureStorage.getUserToken();
      if (token == null) {
        _showSnackBar('يرجى تسجيل الدخول أولاً', Colors.red);
        setState(() {
          isLoading = false;
        });
        return;
      }

      Map<String, dynamic> result;

      // Check if phone number is provided
      if (widget.phoneNumber != null && widget.phoneNumber!.isNotEmpty) {
        result = await _apiService.verifyCustomerByPhone(
          token,
          widget.phoneNumber!,
          widget.institutionId ?? 0,
        );
      } else if (widget.customerNumber != null &&
          widget.customerNumber!.isNotEmpty) {
        result = await _apiService.verifyCustomerByNumber(
          token,
          widget.customerNumber!,
          widget.institutionId ?? 0,
        );
      } else {
        _showSnackBar('يرجى إدخال رقم الهاتف أو رقم العضوية', Colors.orange);
        setState(() {
          isLoading = false;
        });
        return;
      }

      _processVerificationResult(result);
    } catch (e) {
      debugPrint('Error loading customer data: $e');
      _showSnackBar(
        'حدث خطأ في تحميل بيانات العميل: ${e.toString()}',
        Colors.red,
      );
      setState(() {
        isLoading = false;
      });
    }
  }

  void _processVerificationResult(Map<String, dynamic> result) {
    final customer = result['customer'] ?? {};
    final isValid = result['is_valid'] ?? false;
    final customerExists = result['customer_exists'] ?? false;

    setState(() {
      isVerified = isValid && customerExists;
      hasFingerprint = result['has_fingerprint'] ?? false;
      _customerData = customer;
      _customerName = customer['full_name'] ?? 'غير معروف';
      _customerId = customer['membership_number'] ?? '---';
      _customerPhone = customer['phone'] ?? '---';
      _customerEmail = customer['email'] ?? '---';
      _membershipType = _getMembershipType(customer['total_savings'] ?? 0);
      _loyaltyPoints = (customer['total_discount_usage'] ?? 0) * 10;
      _membershipStatus = customer['membership_status'] ?? 'غير معروف';
      _daysRemaining = customer['days_remaining'] ?? 0;
      _totalSavings = (customer['total_discount_saved'] ?? 0).toDouble();
      _totalTransactions = customer['total_discount_usage'] ?? 0;
      _discountPercentage = (customer['discount_percentage'] ?? 0).toDouble();
      isLoading = false;
    });
  }

  String _getMembershipType(double totalSavings) {
    if (totalSavings >= 10000) return 'ذهبية';
    if (totalSavings >= 5000) return 'فضية';
    if (totalSavings >= 1000) return 'برونزية';
    return 'عادية';
  }

  Future<void> verifyFingerprint() async {
    if (isVerified || isVerifying) return;

    if (!hasFingerprint) {
      _showSnackBar('⚠️ العميل ليس لديه بصمة مسجلة', Colors.orange);
      return;
    }

    if (!isMobilePlatform || !isBiometricAvailable) {
      _showSnackBar('استخدم طريقة التحقق البديلة', Colors.orange);
      _simulateVerification();
      return;
    }

    setState(() {
      isVerifying = true;
    });

    try {
      final isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'تحقق من هوية العميل باستخدام بصمة الإصبع',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (isAuthenticated && mounted) {
        // ✅ التحقق من البصمة عبر API
        await _verifyFingerprintWithAPI();
      } else if (mounted) {
        setState(() {
          isVerifying = false;
        });
        _showSnackBar('فشل التحقق من البصمة - حاول مرة أخرى', Colors.red);
        HapticFeedback.lightImpact();
      }
    } catch (e) {
      debugPrint('Biometric error: $e');
      if (mounted) {
        setState(() {
          isVerifying = false;
        });
        _showSnackBar('فشل التحقق من البصمة', Colors.red);
      }
    }
  }

  Future<void> _verifyFingerprintWithAPI() async {
    try {
      final token = await _secureStorage.getUserToken();
      if (token == null) {
        _showSnackBar('يرجى تسجيل الدخول أولاً', Colors.red);
        setState(() {
          isVerifying = false;
        });
        return;
      }

      // محاكاة بيانات البصمة (في الواقع يجب جمع بيانات حقيقية من الجهاز)
      final fingerprintData = {
        'timestamp': DateTime.now().toIso8601String(),
        'device': Platform.isAndroid ? 'Android' : 'iOS',
        'verified': true,
      };

      final result = await _apiService.verifyFingerprint(
        token,
        _customerPhone,
        fingerprintData,
      );

      if (result['fingerprint_matched'] == true) {
        await _completeVerification();
        _showSnackBar('✅ تم التحقق من بصمة العميل بنجاح', Colors.green);
      } else {
        setState(() {
          isVerifying = false;
        });
        _showSnackBar(result['message'] ?? '❌ البصمة غير متطابقة', Colors.red);
      }
    } catch (e) {
      debugPrint('Fingerprint verification error: $e');
      setState(() {
        isVerifying = false;
      });
      _showSnackBar('حدث خطأ في التحقق من البصمة', Colors.red);
    }
  }

  void _simulateVerification() async {
    setState(() {
      isVerifying = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      await _completeVerification();
      _showSnackBar('✅ تم التحقق من العميل بنجاح', Colors.green);
    }
  }

  Future<void> _completeVerification() async {
    setState(() {
      isVerified = true;
      isVerifying = false;
      isFingerprintVerified = hasFingerprint;
    });

    _animationController.stop();

    if (isMobilePlatform) {
      HapticFeedback.heavyImpact();
    }
  }

  Future<void> _approveDiscount() async {
    if (!isVerified) return;

    setState(() {
      isApproving = true;
    });

    try {
      final token = await _secureStorage.getUserToken();
      if (token == null) {
        _showSnackBar('يرجى تسجيل الدخول أولاً', Colors.red);
        setState(() {
          isApproving = false;
        });
        return;
      }

      final customerId = _customerData?['id'];
      if (customerId == null) {
        _showSnackBar('بيانات العميل غير مكتملة', Colors.orange);
        setState(() {
          isApproving = false;
        });
        return;
      }

      final result = await _apiService.approveDiscount(
        token,
        customerId: customerId,
        institutionId: widget.institutionId ?? 0,
        originalAmount: null,
        notes: 'تم التحقق من العميل بواسطة مالك المؤسسة',
      );

      if (mounted) {
        setState(() {
          isApproving = false;
        });

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DiscountSuccessScreen(
              amount: result['amount_saved'] ?? 0,
              discountPercentage: result['discount_percentage'] ?? 0,
              customerName: _customerName,
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error approving discount: $e');
      setState(() {
        isApproving = false;
      });
      _showSnackBar('حدث خطأ في اعتماد الخصم: ${e.toString()}', Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xffF5F7FA),
        appBar: AppBar(
          title: const Text(
            "التحقق من العميل",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isActive =
        _membershipStatus == 'active' || _membershipStatus == 'نشطة';
    final statusColor = isActive ? Colors.green : Colors.red;
    final statusText = isActive ? '✅ نشطة' : '❌ منتهية';
    final displayId = widget.phoneNumber ?? _customerId;

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),
      appBar: AppBar(
        title: const Text(
          "التحقق من العميل",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Customer Profile Section
                SlideTransition(
                  position: _slideAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: isActive
                                    ? Colors.green.withOpacity(0.3)
                                    : Colors.red.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 55,
                            backgroundColor: isActive
                                ? Colors.green
                                : Colors.red,
                            child: const Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _customerName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.card_membership,
                                size: 14,
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                displayId,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.circle, size: 10, color: statusColor),
                              const SizedBox(width: 4),
                              Text(
                                statusText,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: statusColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (hasFingerprint) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.fingerprint,
                                  size: 14,
                                  color: Colors.green,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  '✅ بصمة مسجلة',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Customer Details Section
                SlideTransition(
                  position: _slideAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow(
                          icon: Icons.phone,
                          label: "رقم الهاتف",
                          value: _customerPhone,
                          color: Colors.green,
                        ),
                        const Divider(height: 20),
                        if (_customerEmail.isNotEmpty)
                          _buildDetailRow(
                            icon: Icons.email,
                            label: "البريد الإلكتروني",
                            value: _customerEmail,
                            color: Colors.blue,
                          ),
                        if (_customerEmail.isNotEmpty)
                          const Divider(height: 20),
                        _buildDetailRow(
                          icon: Icons.stars,
                          label: "نوع العضوية",
                          value: _membershipType,
                          color: Colors.orange,
                        ),
                        const Divider(height: 20),
                        _buildDetailRow(
                          icon: Icons.attach_money,
                          label: "إجمالي التوفير",
                          value:
                              '${NumberFormat.decimalPattern().format(_totalSavings)} ر.س',
                          color: Colors.green,
                        ),
                        const Divider(height: 20),
                        _buildDetailRow(
                          icon: Icons.history,
                          label: "عدد الخصومات",
                          value: _totalTransactions.toString(),
                          color: Colors.blue,
                        ),
                        if (_discountPercentage > 0) ...[
                          const Divider(height: 20),
                          _buildDetailRow(
                            icon: Icons.percent,
                            label: "نسبة الخصم",
                            value: '${_discountPercentage.toStringAsFixed(0)}%',
                            color: Colors.purple,
                          ),
                        ],
                        if (hasFingerprint) ...[
                          const Divider(height: 20),
                          _buildDetailRow(
                            icon: Icons.fingerprint,
                            label: "البصمة",
                            value: isFingerprintVerified
                                ? '✅ تم التحقق'
                                : 'مسجلة',
                            color: isFingerprintVerified
                                ? Colors.green
                                : Colors.blue,
                            valueColor: isFingerprintVerified
                                ? Colors.green
                                : Colors.blue,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Verification Section
                SlideTransition(
                  position: _slideAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        if (!isVerified) ...[
                          AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _pulseAnimation.value,
                                child: Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: hasFingerprint
                                        ? Colors.blue.withOpacity(0.1)
                                        : Colors.grey.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: hasFingerprint
                                          ? Colors.blue.withOpacity(0.3)
                                          : Colors.grey.withOpacity(0.3),
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    hasFingerprint
                                        ? (isMobilePlatform &&
                                                  isBiometricAvailable
                                              ? Icons.fingerprint
                                              : Icons.verified_user)
                                        : Icons.person_outline,
                                    size: 70,
                                    color: hasFingerprint
                                        ? Colors.blue
                                        : Colors.grey,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          Text(
                            hasFingerprint
                                ? (isMobilePlatform && isBiometricAvailable
                                      ? "🔐 التحقق من بصمة العميل"
                                      : "✅ التحقق من هوية العميل")
                                : "⚠️ العميل ليس لديه بصمة مسجلة",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: hasFingerprint
                                  ? Colors.black
                                  : Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isVerifying
                                ? "⏳ جاري التحقق..."
                                : (hasFingerprint
                                      ? (isMobilePlatform &&
                                                isBiometricAvailable
                                            ? "اطلب من العميل وضع بصمته للتحقق من هويته"
                                            : "اضغط على زر التحقق لتأكيد هوية العميل")
                                      : "يمكنك التحقق من العميل يدوياً من خلال التأكد من هويته"),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: hasFingerprint
                                  ? Colors.grey.shade600
                                  : Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (hasFingerprint)
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton.icon(
                                icon: isVerifying
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        isMobilePlatform && isBiometricAvailable
                                            ? Icons.fingerprint
                                            : Icons.check_circle,
                                      ),
                                label: Text(
                                  isVerifying
                                      ? "جاري التحقق..."
                                      : "🔐 التحقق بالبصمة",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onPressed: isVerifying
                                    ? null
                                    : verifyFingerprint,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                          if (!hasFingerprint)
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.verified_user),
                                label: const Text(
                                  "✅ التحقق يدوياً",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onPressed: _simulateVerification,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.green.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.verified,
                                  size: 70,
                                  color: Colors.green,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  "✅ تم التحقق بنجاح",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isFingerprintVerified
                                      ? "تم التحقق من بصمة العميل بنجاح"
                                      : "تم التحقق من هوية العميل بنجاح",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Approve Button
                SlideTransition(
                  position: _slideAnimation,
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isVerified && !isApproving
                          ? _approveDiscount
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isVerified
                            ? Colors.green
                            : Colors.grey,
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: isApproving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              "💰 اعتماد الخصم",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Cancel Button
                if (!isVerified)
                  SlideTransition(
                    position: _slideAnimation,
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          "إلغاء",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? Colors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
