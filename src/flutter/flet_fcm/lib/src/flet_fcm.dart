import 'package:flet/flet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyABhp5O70qK2KdtlpZuzXe54Nyw2Vxnpyg",
      appId: "1:116032474233:android:80069e09d19dd1c54498a8",
      messagingSenderId: "116032474233",
      projectId: "fcbd-test",
      storageBucket: "fcbd-test.firebasestorage.app",
    ),
  );
  // Handled in background / terminated state
  FletFcmControl.showNotification(message);
}

class FletFcmControl extends StatefulWidget {
  final Control control;

  const FletFcmControl({
    super.key,
    required this.control,
  });

  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;

  @override
  State<FletFcmControl> createState() => _FletFcmControlState();

  static Future<void> initializeNotifications() async {
    if (_isInitialized) return;
    
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap when app opens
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

    if (notification != null && android != null) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            channelDescription: 'This channel is used for important notifications.',
            icon: android.smallIcon ?? '@mipmap/ic_launcher',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: message.data.toString(),
      );
    }
  }
}

class _FletFcmControlState extends State<FletFcmControl> {
  String? _token;

  @override
  void initState() {
    super.initState();
    _setupFCM();
  }

  Future<void> _setupFCM() async {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyABhp5O70qK2KdtlpZuzXe54Nyw2Vxnpyg",
        appId: "1:116032474233:android:80069e09d19dd1c54498a8",
        messagingSenderId: "116032474233",
        projectId: "fcbd-test",
        storageBucket: "fcbd-test.firebasestorage.app",
      ),
    );
    await FletFcmControl.initializeNotifications();

    // Request permission
    NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Get FCM token with retry logic for SERVICE_NOT_AVAILABLE
      String? token;
      int retries = 0;
      while (token == null && retries < 5) {
        try {
          token = await FirebaseMessaging.instance.getToken();
        } catch (e) {
          retries++;
          if (retries >= 5) rethrow;
          await Future.delayed(Duration(seconds: retries * 2));
        }
      }

      setState(() {
        _token = token;
      });

      // Send token to Python
      widget.control.triggerEvent("fcm_token", {
        "token": token ?? "",
      });

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        FletFcmControl.showNotification(message);
        
        RemoteNotification? notification = message.notification;
        widget.control.triggerEvent("fcm_message", {
          "title": notification?.title ?? "",
          "body": notification?.body ?? "",
          "data": message.data,
          "state": "foreground",
        });
      });

      // Handle background notification click (when app opened from background)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        RemoteNotification? notification = message.notification;
        widget.control.triggerEvent("fcm_message", {
          "title": notification?.title ?? "",
          "body": notification?.body ?? "",
          "data": message.data,
          "state": "background_opened",
        });
      });

      // Background / Terminated handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Check if app was opened from a terminated state via notification
      RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        RemoteNotification? notification = initialMessage.notification;
        widget.control.triggerEvent("fcm_message", {
          "title": notification?.title ?? "",
          "body": notification?.body ?? "",
          "data": initialMessage.data,
          "state": "terminated_opened",
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String statusText = widget.control.getString("value", "FCM Initialized")!;
    if (_token != null) {
      statusText = "FCM Token: ${_token!.substring(0, 15)}...";
    }

    Widget myControl = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.notifications_active, color: Colors.blue, size: 36),
          const SizedBox(height: 8),
          Text(
            statusText,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );

    return LayoutControl(control: widget.control, child: myControl);
  }
}
