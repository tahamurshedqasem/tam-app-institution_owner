import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../core/models/user_model.dart';

class InstitutionOwnerLoginScreen extends StatefulWidget {
  const InstitutionOwnerLoginScreen({super.key});

  @override
  State<InstitutionOwnerLoginScreen> createState() =>
      _InstitutionOwnerLoginScreenState();
}

class _InstitutionOwnerLoginScreenState
    extends State<InstitutionOwnerLoginScreen>
    with SingleTickerProviderStateMixin {
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool isLoading = false;
  bool isPasswordVisible = false;
  bool rememberMe = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isBiometricAvailable = false;
  bool _isBiometricEnabled = false;

  final ApiService _apiService = ApiService();
  final SecureStorageService _secureStorage = SecureStorageService();

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
    _setupAnimations();
    _loadSavedCredentials();
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      final isDeviceSupported = await _localAuth.isDeviceSupported();

      if (!isDeviceSupported) {
        setState(() {
          _isBiometricAvailable = false;
        });
        return;
      }

      final isAvailable = await _localAuth.canCheckBiometrics;
      setState(() {
        _isBiometricAvailable = isAvailable;
      });

      if (_isBiometricAvailable) {
        _checkBiometricEnabled();
      }
    } catch (e) {
      debugPrint('Biometric availability error: $e');
      setState(() {
        _isBiometricAvailable = false;
      });
    }
  }

  Future<void> _checkBiometricEnabled() async {
    try {
      final enabled = await _secureStorage.getBiometricEnabled();
      setState(() {
        _isBiometricEnabled = enabled;
      });
    } catch (e) {
      debugPrint('Check biometric enabled error: $e');
    }
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
  }

  Future<void> _loadSavedCredentials() async {
    try {
      final phone = await _secureStorage.getSavedPhone();
      final password = await _secureStorage.getSavedPassword();
      final remember = await _secureStorage.getRememberMe();

      if (remember && phone != null && password != null) {
        setState(() {
          phoneController.text = phone;
          passwordController.text = password;
          rememberMe = true;
        });
      }
    } catch (e) {
      debugPrint('Error loading credentials: $e');
    }
  }

  Future<void> _saveCredentials() async {
    if (rememberMe) {
      await _secureStorage.saveCredentials(
        phoneController.text.trim(),
        passwordController.text,
      );
      await _secureStorage.setRememberMe(true);
    } else {
      await _secureStorage.clearCredentials();
      await _secureStorage.setRememberMe(false);
    }
  }

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      final response = await _apiService.login(
        phone: phoneController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      if (response['success'] == true) {
        final userData = response['data']['user'];
        final token = response['data']['token'];
        final role = response['data']['role'];

        // Check if the user is an institution owner
        if (role != 'institution_owner') {
          // Security: Don't reveal why login failed
          _showErrorSnackBar('رقم الهاتف أو كلمة المرور خاطئة حاول مرة أخرى');
          setState(() {
            isLoading = false;
          });
          return;
        }

        final user = UserModel.fromJson(userData);
        await _secureStorage.saveUserData(user, token);

        await _saveCredentials();

        if (_isBiometricAvailable && rememberMe) {
          await _secureStorage.setBiometricEnabled(true);
        }

        if (mounted) {
          context.go('/institution-owner');
        }
      } else {
        // Generic error message for security
        _showErrorSnackBar('رقم الهاتف أو كلمة المرور خاطئة حاول مرة أخرى');
      }
    } catch (e) {
      debugPrint('Login error: $e');
      // Don't expose server errors to the user
      _showErrorSnackBar('رقم الهاتف أو كلمة المرور خاطئة حاول مرة أخرى');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> loginWithBiometrics() async {
    if (!_isBiometricAvailable) {
      _showErrorSnackBar('المصادقة البيومترية غير متوفرة');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'سجل دخولك باستخدام بصمة الإصبع أو التعرف على الوجه',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (isAuthenticated && mounted) {
        final phone = await _secureStorage.getSavedPhone();
        final password = await _secureStorage.getSavedPassword();

        if (phone != null && password != null) {
          phoneController.text = phone;
          passwordController.text = password;
          await login();
        } else {
          _showErrorSnackBar('لا توجد بيانات محفوظة. يرجى تسجيل الدخول أولاً');
          setState(() {
            isLoading = false;
          });
        }
      } else {
        setState(() {
          isLoading = false;
        });
        if (mounted) {
          _showErrorSnackBar('فشل المصادقة البيومترية');
        }
      }
    } catch (e) {
      debugPrint('Biometric error: $e');
      setState(() {
        isLoading = false;
      });

      if (e.toString().contains('Lockout')) {
        _showErrorSnackBar('تم قفل المصادقة - حاول مرة أخرى لاحقاً');
      } else if (e.toString().contains('NotEnrolled')) {
        _showErrorSnackBar('الرجاء إضافة بصمة في إعدادات الجهاز أولاً');
      } else {
        _showErrorSnackBar('فشل المصادقة البيومترية');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 360;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary.withOpacity(0.15),
                Colors.white,
                AppColors.primary.withOpacity(0.08),
                AppColors.primary.withOpacity(0.12),
              ],
              stops: const [0.0, 0.3, 0.7, 1.0],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: isSmallScreen ? 16 : 24,
              ),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),

                      // Logo Section
                      SlideTransition(
                        position: _slideAnimation,
                        child: Center(
                          child: Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.25),
                                  blurRadius: 40,
                                  spreadRadius: 8,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(100),
                              child: Image.asset(
                                'assets/images/tam_logo.png',
                                width: isSmallScreen ? 110 : 140,
                                height: isSmallScreen ? 110 : 140,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: isSmallScreen ? 110 : 140,
                                    height: isSmallScreen ? 110 : 140,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(
                                        0.15,
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.primary.withOpacity(
                                          0.3,
                                        ),
                                        width: 3,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.storefront,
                                      size: isSmallScreen ? 55 : 75,
                                      color: AppColors.primary,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Welcome Text
                      SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          children: [
                            Text(
                              'أهلاً بعودتك 👋',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 26 : 30,
                                fontWeight: FontWeight.bold,
                                color: AppColors.dark,
                                letterSpacing: -0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '     قم بتسجيل الدخولللاستمرار',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Form Fields
                      SlideTransition(
                        position: _slideAnimation,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.05),
                                blurRadius: 20,
                                spreadRadius: 5,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Phone Field
                              CustomTextField(
                                controller: phoneController,
                                hintText: 'رقم الهاتف',
                                icon: Icons.phone_android,
                                keyboardType: TextInputType.phone,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'الرجاء إدخال رقم الهاتف';
                                  }
                                  if (value.length < 10) {
                                    return 'رقم الهاتف غير صالح';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),

                              // Password Field with toggle visibility
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.05),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: TextFormField(
                                  controller: passwordController,
                                  obscureText: !isPasswordVisible,
                                  keyboardType: TextInputType.visiblePassword,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: AppColors.dark,
                                  ),
                                  textAlign: TextAlign.right,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'الرجاء إدخال كلمة المرور';
                                    }
                                    if (value.length < 6) {
                                      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'كلمة المرور',
                                    hintStyle: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 15,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.lock_outline,
                                      color: AppColors.primary,
                                      size: 22,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        isPasswordVisible
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                        color: Colors.grey.shade600,
                                        size: 22,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          isPasswordVisible =
                                              !isPasswordVisible;
                                          HapticFeedback.lightImpact();
                                        });
                                      },
                                      splashRadius: 24,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                      horizontal: 16,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade300,
                                        width: 1.5,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: AppColors.primary,
                                        width: 2,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: Colors.red.shade400,
                                        width: 1.5,
                                      ),
                                    ),
                                    focusedErrorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: Colors.red.shade400,
                                        width: 2,
                                      ),
                                    ),
                                    fillColor: Colors.white,
                                    filled: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Remember Me & Forgot Password
                      SlideTransition(
                        position: _slideAnimation,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: rememberMe,
                                    onChanged: (value) {
                                      setState(() {
                                        rememberMe = value ?? false;
                                      });
                                    },
                                    activeColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    side: BorderSide(
                                      color: AppColors.primary.withOpacity(0.3),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'تذكرني',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.dark,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () {
                                _showForgotPasswordDialog();
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              child: const Text(
                                'نسيت كلمة المرور؟',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Login Button
                      SlideTransition(
                        position: _slideAnimation,
                        child: CustomButton(
                          text: 'تسجيل الدخول',
                          onPressed: login,
                          icon: Icons.arrow_forward,
                          isLoading: isLoading,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Biometric Login Button
                      if (_isBiometricAvailable && _isBiometricEnabled)
                        SlideTransition(
                          position: _slideAnimation,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.primary.withOpacity(0.1),
                                ),
                              ),
                              child: TextButton.icon(
                                onPressed: loginWithBiometrics,
                                icon: Icon(
                                  Icons.fingerprint,
                                  color: AppColors.primary,
                                  size: 26,
                                ),
                                label: Text(
                                  'تسجيل الدخول باستخدام البصمة',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 16),

                      // Version or footer text
                      SlideTransition(
                        position: _slideAnimation,
                        child: Center(
                          child: Text(
                            'تطبيق تام v1.0.0',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showForgotPasswordDialog() {
    final forgotPhoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_reset,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'استعادة كلمة المرور',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'سيتم إرسال طلب استعادة كلمة المرور إلى الدعم الفني عبر واتساب',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: forgotPhoneController,
                hintText: 'رقم الهاتف',
                icon: Icons.phone_android,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        'إلغاء',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final phone = forgotPhoneController.text.trim();
                        if (phone.isEmpty) {
                          _showErrorSnackBar('الرجاء إدخال رقم الهاتف');
                          return;
                        }
                        if (phone.length < 10) {
                          _showErrorSnackBar('رقم الهاتف غير صالح');
                          return;
                        }

                        Navigator.pop(context);
                        await _sendWhatsAppMessage(phone);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.message, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'إرسال عبر واتساب',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'سيتم توجيهك إلى واتساب للتواصل مع الدعم',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendWhatsAppMessage(String phone) async {
    const String supportPhone = '967737674123';

    final String message =
        '📱 طلب استعادة كلمة المرور - مالك مؤسسة\n'
        '══════════════════════════════\n'
        '📞 رقم الهاتف: $phone\n'
        '📅 التاريخ: ${DateTime.now().toLocal().toString().split(' ')[0]}\n'
        '⏰ الوقت: ${DateTime.now().toLocal().toString().split(' ')[1].substring(0, 5)}\n'
        '══════════════════════════════\n'
        '🔹 يرجى إعادة تعيين كلمة المرور لهذا المستخدم\n'
        '🔹 شكراً لك';

    final encodedMessage = Uri.encodeFull(message);
    final String whatsappUrl =
        'https://wa.me/$supportPhone?text=$encodedMessage';

    try {
      final Uri url = Uri.parse(whatsappUrl);
      final bool canLaunch = await canLaunchUrl(url);

      if (canLaunch) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
        _showSuccessSnackBar('تم فتح واتساب لإرسال طلبك');
      } else {
        await launchUrl(url, mode: LaunchMode.platformDefault);
        _showSuccessSnackBar('تم فتح الرابط لإرسال طلبك');
      }
    } catch (e) {
      debugPrint('WhatsApp error: $e');
      _showErrorSnackBar('حدث خطأ في فتح واتساب');
    }
  }
}
