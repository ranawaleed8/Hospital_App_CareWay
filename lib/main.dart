import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:g_project/features/auth/screens/welcome_screen.dart';
import 'package:g_project/features/auth/screens/EnableBiometricScreen.dart';
import 'package:g_project/features/home/layout.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:g_project/features/notification/notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("BACKGROUND MESSAGE ARRIVED");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await NotificationService.initialize();
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  FirebaseMessaging.instance.setAutoInitEnabled(true);

  String? token = await FirebaseMessaging.instance.getToken();
  print('''
------------------------------------------------------------
                    FCM TOKEN
------------------------------------------------------------
$token
------------------------------------------------------------
''');

  await FirebaseMessaging.instance.requestPermission();

  FirebaseMessaging.onMessage.listen((message) {
    NotificationService.showNotification(message);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print("تم فتح التطبيق من الإشعار: ${message.notification?.title}");
  });

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final storage = const FlutterSecureStorage();
  final authToken = await storage.read(key: "auth_token");
  await FirebaseMessaging.instance.subscribeToTopic('all');
  runApp(ProviderScope(child: MyApp(isLoggedIn: authToken != null)));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) {
        return MaterialApp(
          theme: ThemeData(
            primaryColor: const Color(0xFF11699C),
            scaffoldBackgroundColor: Colors.white,
          ),
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar', 'EG'),
          supportedLocales: const [Locale('ar', 'EG')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routes: {
            '/enable-biometric': (context) => const EnableBiometricScreen(),
          },
          home: isLoggedIn ? const HomeLayout() : const WelcomeScreen(),
        );
      },
    );
  }
}
