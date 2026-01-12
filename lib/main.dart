import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:meta_seo/meta_seo.dart';
import 'package:qap/Common/restart.dart';

import 'package:qap/app.dart';
import 'package:qap/backend/analytics.dart';
import 'package:qap/backend/notifications.dart';
import 'package:qap/screens/notifications/controller/chat_controller.dart';
import 'package:qap/screens/notifications/controller/notification_controller.dart';
import 'package:url_strategy/url_strategy.dart';

import 'package:qap/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:qap/Utils/functions/random.dart' as js;
import 'package:qap/splash/auth_controller.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
import 'package:zipy_flutter/zipy_flutter.dart';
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
  if (kIsWeb) {
    // MetaSEO().config();
  }
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    Zipy.init(key: '3a58b452');
    await storage.ready;

    // Initialize Analytics (non-blocking)
    Analytics.initialize().catchError((e) {
      print('Error initializing analytics: $e');
    });

    AuthController authController = Get.put(AuthController());
    try {
      await authController.tryAutoLogin();
    } catch (e) {
      print(e);
    }

    if (js.WebFunctions().isMobileBrowser()) {
      js.FocusOutDetector(
        onFocusOut: () {},
      );
    }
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
    if (kIsWeb) {
      MetaSEO().config();
    }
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
  final ChatControllerGetx chatControllerGetx = Get.find();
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
    authController.updateDeviceToken();

    Get.lazyPut(() => NotificationController());
    Notifications.initiateSocket();
    chatControllerGetx.getUnreadMessagesCount();
  }
}
