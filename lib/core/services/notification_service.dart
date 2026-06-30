import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../core/routes/app_router.dart';
import '../../core/theme/app_theme.dart';

// ✅ Notification Service
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NotificationService._internal();

  /// ✅ تهيئة الإشعارات
  Future<void> initialize() async {
    // إعدادات Android
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // إعدادات iOS
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    // ✅ دمج الإعدادات
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // ✅ التهيئة بشكل صحيح مع تمرير settings
    await _flutterLocalNotificationsPlugin.initialize(settings: settings);
  }

  /// ✅ إظهار إشعار فوري مع صوت
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    // إعدادات Android مع صوت
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'tam_channel',
          'إشعارات تام',
          channelDescription: 'إشعارات تطبيق تام',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          sound: RawResourceAndroidNotificationSound('notification'),
          icon: '@mipmap/ic_launcher',
          largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          styleInformation: const BigTextStyleInformation(''),
        );

    // إعدادات iOS مع صوت
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // ✅ عرض الإشعار بشكل صحيح مع تمرير id
    await _flutterLocalNotificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  /// ✅ إلغاء جميع الإشعارات
  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }
}

// ✅ الدالة الرئيسية
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ تهيئة الإشعارات عند بدء التطبيق
  try {
    await NotificationService().initialize();
    debugPrint('✅ Notification service initialized successfully');
  } catch (e) {
    debugPrint('❌ Failed to initialize notification service: $e');
  }

  runApp(const ProviderScope(child: TamApp()));
}

// ✅ تطبيق تام
class TamApp extends ConsumerWidget {
  const TamApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'تام - TAM',
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,

      // إعدادات اللغة العربية
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'SA'), // العربية
      ],
      locale: const Locale('ar', 'SA'), // اللغة العربية الافتراضية
    );
  }
}
