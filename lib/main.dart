import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/app.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:url_strategy/url_strategy.dart';
import 'package:nyoko/Utils/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/random.dart' as js;

import 'package:nyoko/splash/auth_controller.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:firebase_messaging/firebase_messaging.dart';

const fetchBackground = "fetchBackground";
// Mandatory if the App is obfuscated or using Flutter 3.1+

// firebase notifications
// used to pass messages from event handler to the UI

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  // Wrap everything in a single zone
  final LocalStorage storage = LocalStorage('nyoko');
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await storage.ready;
    AuthController authController = Get.put(AuthController());
    print('inside main');
    try {
      await authController.tryAutoLogin();
    } catch (e) {
      print(e);
    }
    print('inside main+${authController.isLoggedIn}');
    js.FocusOutDetector detector = js.FocusOutDetector(
      onFocusOut: () {
        print("Focus out detected");
      },
    );
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    tz.initializeTimeZones();
    await dotenv.load(fileName: '.env');

    await SentryFlutter.init(
      (options) {
        options.dsn =
            'https://bc688e6121a1d219127986b5addc77c8@o4504820317224960.ingest.us.sentry.io/4507892897349632';
        // Set tracesSampleRate to 1.0 to capture 100% of transactions for tracing.
        // We recommend adjusting this value in production.
        options.tracesSampleRate = 1.0;
        // The sampling rate for profiling is relative to tracesSampleRate
        // Setting to 1.0 will profile 100% of sampled transactions:
        options.profilesSampleRate = 1.0;
      },
    );
    setPathUrlStrategy();
    runApp(const RestartWidget(child: MyApp()));
  }, (error, stackTrace) {
    print('Error captured in web logs: $error, Stack Trace: $stackTrace');
    Sentry.captureException(
      error,
      stackTrace: stackTrace,
    );
  });
}

final AndroidNotificationDetails androidPlatformChannelSpecifics =
    // ignore: prefer_const_constructors
    AndroidNotificationDetails(
  'nyoko',
  'nyoko',
  importance: Importance.max,
  priority: Priority.high,
  ticker: 'ticker',
);

class InitializationController extends GetxController {
  final AuthController authController = Get.find();
  final NotificationController notificationController = Get.find();
  final PhotoshootController photoshootController = Get.find();
  final ChatControllerGetx chatControllerGetx = Get.find();
  final DashboardController dashboardController = Get.find();
  @override
  void onInit() {
    super.onInit();
    initializeApp();
  }

  Future<void> initializeApp() async {
    bool? isLoggedIn = await authController.tryAutoLogin();

    if (isLoggedIn == true) {
      refreshApp();
    }
  }

  refreshApp() {
    notificationController.getNotifications();
    chatControllerGetx.getChats();
    if (AuthController().isVerifiedPhotographer) {
      photoshootController.getBookingsBe();
      dashboardController.getDashboardData();
    } else {}
  }
}
