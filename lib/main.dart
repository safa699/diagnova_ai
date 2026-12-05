
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import 'firebase_options.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';

// Local notification plugin
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

// Android notification channel
const AndroidNotificationChannel notificationChannel =
AndroidNotificationChannel(
  'diagnova_notifications',
  'Diagnova Notifications',
  description: 'Appointment and important health notifications',
  importance: Importance.high,
);

// Background message handler
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

// Initialize local notifications
Future<void> initializeLocalNotifications() async {
  const AndroidInitializationSettings androidSettings =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings =
  InitializationSettings(
    android: androidSettings,
  );

  // FIX: settings is now a named parameter
  await flutterLocalNotificationsPlugin.initialize(
    settings: initializationSettings,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(notificationChannel);
}

// Show notification when app is open
Future<void> showForegroundNotification(RemoteMessage message) async {
  final notification = message.notification;

  if (notification == null) return;

  const AndroidNotificationDetails androidDetails =
  AndroidNotificationDetails(
    'diagnova_notifications',
    'Diagnova Notifications',
    channelDescription: 'Appointment and important health notifications',
    importance: Importance.max,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
  );

  const NotificationDetails notificationDetails =
  NotificationDetails(
    android: androidDetails,
  );

  await flutterLocalNotificationsPlugin.show(
    id: message.hashCode,
    title: notification.title ?? 'Diagnova AI',
    body: notification.body ?? 'You have a new notification.',
    notificationDetails: notificationDetails,
  );
}

// Save FCM token for logged-in user
Future<void> saveFCMTokenForUser(User user) async {
  try {
    final token = await FirebaseMessaging.instance.getToken();

    if (token == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'fcmToken': token,
      'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    debugPrint('FCM token saved successfully');
  } catch (e) {
    debugPrint('FCM token save error: $e');
  }
}

// Initialize Firebase Messaging
Future<void> initializeFirebaseMessaging() async {
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  await initializeLocalNotifications();

  // Save token after login
  FirebaseAuth.instance.authStateChanges().listen((user) {
    if (user != null) {
      saveFCMTokenForUser(user);
    }
  });

  // Update token when refreshed
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'fcmToken': newToken,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  });

  // Foreground notification
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    showForegroundNotification(message);
  });

  // Notification tapped while app is in background
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    debugPrint('Notification opened: ${message.data}');
  });

  // Notification tapped when app was terminated
  final initialMessage =
  await FirebaseMessaging.instance.getInitialMessage();

  if (initialMessage != null) {
    debugPrint('App opened from notification: ${initialMessage.data}');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase initialization
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Register background handler
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  // Supabase initialization
  await Supabase.initialize(
    url: 'https://wxnvctmekjufdqorishh.supabase.co',
    publishableKey: 'sb_publishable_wHjyrKEgKX80RYDjdA24Yw_eRCqaB-F',
  );

  // Firebase Messaging setup
  await initializeFirebaseMessaging();

  runApp(const DiagnovaApp());
}

class DiagnovaApp extends StatelessWidget {
  const DiagnovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Diagnova AI',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F9FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087E8B),
        ),
      ),
      home: SplashScreen(
        nextScreen: const LoginScreen(),
      ),
    );
  }
}
