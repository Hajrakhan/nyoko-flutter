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
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:workmanager/workmanager.dart';
//firebase notifications
import 'package:firebase_messaging/firebase_messaging.dart';

const fetchBackground = "fetchBackground";
// Mandatory if the App is obfuscated or using Flutter 3.1+
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == fetchBackground) {
      if (inputData != null && inputData.containsKey('bookingId')) {
        await PhotovaultController().downloadImagesIOSAndSaveToGallery(
            inputData['bookingId'], inputData['token']);
      } else {}
    }
    return Future.value(true);
  });
}

final LocalStorage storage = LocalStorage('nyoko');

// firebase notifications
// used to pass messages from event handler to the UI

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  // Wrap everything in a single zone
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);

    Workmanager().initialize(callbackDispatcher, isInDebugMode: true);

    Workmanager().registerPeriodicTask(
      "1",
      "simpleTask",
      frequency: const Duration(seconds: 15),
      initialDelay: const Duration(seconds: 10),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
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

    runApp(const RestartWidget(child: MyApp()));
  }, (error, stackTrace) {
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
  final SettingController settingController = Get.find();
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
    if (ProfileController().isVerifiedPhotographer) {
      photoshootController.getBookingsBe();
      dashboardController.getDashboardData();
    } else {}
  }
}
