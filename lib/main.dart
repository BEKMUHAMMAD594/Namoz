import 'package:appmetrica_plugin/appmetrica_plugin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:namoz/firebase_options.dart';
import 'package:namoz/home_page.dart';
import 'package:namoz/providers/light_dark_mode.dart';
import 'package:yandex_mobileads/mobile_ads.dart';
import 'dart:io';

AppMetricaConfig get _config => AppMetricaConfig(
      Platform.isAndroid
          ? "ab77aa15-9050-466e-9031-16cd2b06722b"
          : "ce0f360e-5fd0-4508-836e-389fb8f5f2d8",
      logs: true,
    );

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  AppMetrica.activate(_config);
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  @override
  void initState() {
    super.initState();
    MobileAds.initialize();
    _initFCM(); // Инициализация Firebase Messaging
  }

  void _initFCM() async {
    // Дархости иҷозат барои огоҳиномаҳо
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('Notification permission granted.');

      // Барои iOS: гирифтани APNS token
      if (Platform.isIOS) {
        String? apnsToken = await _messaging.getAPNSToken();
        print('APNS Token: $apnsToken');
      }

      // Гирифтани FCM token
      String? fcmToken = await _messaging.getToken();
      print('FCM Token: $fcmToken');

      // Subscribe ба мавзӯъ пас аз гирифтани token
      if (fcmToken != null) {
        FirebaseMessaging.instance.subscribeToTopic('yosin');
      }

      // Гӯш кардани паёмҳо дар фронтграунд
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('Message received in foreground: ${message.notification?.title}');
        print('Body: ${message.notification?.body}');
      });

      // Гӯш кардани паёмҳо вақте барнома аз notification кушода мешавад
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('App opened from notification: ${message.notification?.title}');
      });
    } else {
      print('Notification permission denied.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _mapThemeToMode(theme),
      home: HomePage(),
    );
  }

  ThemeMode _mapThemeToMode(AppTheme theme) {
    switch (theme) {
      case AppTheme.light:
        return ThemeMode.light;
      case AppTheme.dark:
        return ThemeMode.dark;
      case AppTheme.system:
        return ThemeMode.system;
    }
  }
}
