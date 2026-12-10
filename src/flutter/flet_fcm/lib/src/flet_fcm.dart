import 'package:flet/flet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyABhp5O70qK2KdtlpZuzXe54Nyw2Vxnpyg",
        appId: "1:116032474233:android:80069e09d19dd1c54498a8",
        messagingSenderId: "116032474233",
        projectId: "fcbd-test",
        storageBucket: "fcbd-test.firebasestorage.app",
      ),
    );
  } catch (_) {}
  FletFCMService.showNotification(message);
}

class FletFCMService extends FletService {
  final Control control;

  FletFCMService({required this.control}) : super(control: control) {
    _initializeFCM();
  }

  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;

  FirebaseOptions _getFirebaseOptions() {
    final apiKey = control.getString("api_key");
    final appId = control.getString("app_id");
    final messagingSenderId = control.getString("messaging_sender_id");
    final projectId = control.getString("project_id");
    final storageBucket = control.getString("storage_bucket");

    if (apiKey != null && appId != null && messagingSenderId != null && projectId != null) {
      return FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        storageBucket: storageBucket,
      );
    }

    return const FirebaseOptions(
      apiKey: "AIzaSyABhp5O70qK2KdtlpZuzXe54Nyw2Vxnpyg",
      appId: "1:116032474233:android:80069e09d19dd1c54498a8",
      messagingSenderId: "116032474233",
      projectId: "fcbd-test",
      storageBucket: "fcbd-test.firebasestorage.app",
    );
  }

  static Future<void> initializeNotifications() async {
    if (_isInitialized) return;

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification click if needed
      },
    );

    // Create high importance notification channel on Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.high,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    _isInitialized = true;
  }

  static void showNotification(RemoteMessage message) {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title ?? message.data['title'] ?? 'Notification',
        notification.body ?? message.data['body'] ?? '',
        NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            channelDescription: 'This channel is used for important notifications.',
            icon: android?.smallIcon ?? '@mipmap/ic_launcher',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: message.data.toString(),
      );
    }
  }

  Future<void> _initializeFCM() async {
    try {
      await Firebase.initializeApp(options: _getFirebaseOptions());
      await initializeNotifications();

      // Setup background handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Foreground message listener -> show notification in tray
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        showNotification(message);
      });
    } catch (e) {
      // initialization error handled gracefully
    }
  }

  @override
  Future<dynamic> invokeMethod(String method, Map<String, dynamic> arguments) async {
    if (method == "get_fcm_token") {
      try {
        await Firebase.initializeApp(options: _getFirebaseOptions());
        
        // Request permission
        NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );

        if (settings.authorizationStatus != AuthorizationStatus.authorized &&
            settings.authorizationStatus != AuthorizationStatus.provisional) {
          return {
            "success": false,
            "token": null,
            "detail": "Notification permission not granted",
          };
        }

        // Get FCM token with retry logic for SERVICE_NOT_AVAILABLE
        String? token;
        int retries = 0;
        while (token == null && retries < 5) {
          try {
            token = await FirebaseMessaging.instance.getToken();
          } catch (e) {
            retries++;
            if (retries >= 5) {
              return {
                "success": false,
                "token": null,
                "detail": "Failed to obtain FCM token after retries: $e",
              };
            }
            await Future.delayed(Duration(seconds: retries * 2));
          }
        }

        if (token != null && token.isNotEmpty) {
          return {
            "success": true,
            "token": token,
            "detail": "Token obtaining successfully",
          };
        } else {
          return {
            "success": false,
            "token": null,
            "detail": "Received empty FCM token",
          };
        }
      } catch (e) {
        return {
          "success": false,
          "token": null,
          "detail": e.toString(),
        };
      }
    }
    return super.invokeMethod(method, arguments);
  }
}
