// ignore: must_be_immutable
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qpc/Utils/consts/alignment_consts.dart';
import 'package:qpc/Utils/consts/app_styles.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/Utils/consts/routes.dart';
import 'package:qpc/Utils/functions/common_functions.dart';
import 'package:qpc/Utils/navigation/bottombarnew.dart';
import 'package:qpc/Utils/routes/app_routes.dart';
import 'package:qpc/backend/profile_provider.dart';
import 'package:qpc/main.dart';
import 'package:qpc/screens/notifications/controller/chat_controller.dart';
import 'package:qpc/screens/saved-locations/controller/saved_locations_controller.dart';
import 'package:qpc/screens/settings/setting-controller.dart';
import 'package:qpc/splash/auth_controller.dart';
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';

const DarwinInitializationSettings initializationSettingsDarwin =
    DarwinInitializationSettings(notificationCategories: [
  DarwinNotificationCategory(
    "MESSAGE_CATEGORY",
    options: <DarwinNotificationCategoryOption>{
      DarwinNotificationCategoryOption.hiddenPreviewShowTitle,
    },
  ),
]);
final _messageStreamController = BehaviorSubject<RemoteMessage>();

class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
    Get.lazyPut<SettingController>(() => SettingController());
    Get.lazyPut<BottombarController>(() => BottombarController());
    Get.lazyPut<ChatControllerGetx>(() => ChatControllerGetx());
    Get.lazyPut<SavedLocationsController>(() => SavedLocationsController(),
        fenix: true);
    Get.put(InitializationController());
    // Get.put(LifecycleController());
  }
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    flutterLocalNotificationsPlugin.initialize(
        // ignore: prefer_const_constructors
        InitializationSettings(
          // ignore: prefer_const_constructors
          android: AndroidInitializationSettings('app_icon'),
          iOS: initializationSettingsDarwin,
        ), onDidReceiveNotificationResponse:
            (NotificationResponse notificationResponse) async {
      if (notificationResponse.payload != null) {
        Map<String, dynamic> data =
            jsonDecode(notificationResponse.payload!); // Decode JSON

        String type = data["type"] ?? "";
        String uri = data["uri"] ?? "";

        if (notificationResponse.payload != null) {
          /// if payload is file path or not

          if (uri == 'photos-redirect://') {
            String url0 = "photos-redirect://";
            launchUrl(Uri.parse(url0));
          } else if (type == 'approval_request_approved') {
            SettingController settingController = Get.put(SettingController());
            if (AuthController().isVerifiedPhotographer) {
              GoRouter.of(context).replace('/${AppRoutes.dashbaordScreen}');
            } else {
              AuthController().setDataVerified();
              settingController.switchProfile(
                  rootNavigatorKey.currentContext!, false);
            }
          } else if (isAppLink(uri)) {
            String url = uri.replaceFirst('https://qpcdoha.com', "");

            GoRouter.of(
              rootNavigatorKey.currentContext!,
            ).go('/${AppRoutes.notificationScreen}$url');
          }
        }
      }
    });
    super.initState();
    FirebaseMessaging.instance
        .requestPermission(
          alert: true,
          badge: true,
          sound: true,
        )
        .then((NotificationSettings settings) {});
    FirebaseMessaging.instance.getToken().then((String? token) {
      assert(token != null);
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _messageStreamController.sink.add(message);
    });
    _messageStreamController.stream.listen((RemoteMessage message) {
      debugPrint(' FirebaseMessaging.onMessage.listen');
      debugPrint(message.data.toString());

      if (message.data['type'] != null) {
        if (message.data['type'] == 'approval_request_approved') {
          message.data['uri'] = 'approval_request_approved';
        }
        if (message.data['type'] == 'new_message') {
          Get.snackbar(
            'New Message',
            message.notification!.body!,
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 5),
            backgroundColor: ColorConsts.kHeadingsAndLogosColor,
            colorText: Colors.white,
          );
        } else {
          flutterLocalNotificationsPlugin.show(
              message.messageId.hashCode,
              message.notification!.title,
              message.notification!.body,
              const NotificationDetails(
                android: AndroidNotificationDetails(
                  'channel id',
                  'channel name',
                  largeIcon: DrawableResourceAndroidBitmap('app_icon'),
                  importance: Importance.max,
                  priority: Priority.high,
                  ongoing: false,
                  autoCancel: true,
                  playSound: true,
                  enableVibration: true,
                  icon: 'app_icon',
                  styleInformation: BigTextStyleInformation(''),
                ),
              ),
              payload: jsonEncode(message.data));
        }
      }
    });

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    //on tap notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint(message.data.toString());

      debugPrint('onMessageOpenedApp.listen');
      if (message.data['uri'] != null) {
        if (message.data['uri'] == 'photos-redirect://') {
          String url0 = "photos-redirect://";
          launchUrl(Uri.parse(url0));
        } else if (isAppLink(message.data['uri'])) {
          if (message.data['type'] == 'approval_request_approved') {
            SettingController settingController = Get.put(SettingController());
            if (AuthController().isVerifiedPhotographer) {
              GoRouter.of(context).replace('/${AppRoutes.dashbaordScreen}');
            } else {
              AuthController().setDataVerified();
              settingController.switchProfile(
                  rootNavigatorKey.currentContext!, false);
            }
          } else {
            String url =
                message.data['uri'].replaceFirst('https://qpcdoha.com', "");
            GoRouter.of(rootNavigatorKey.currentContext!)
                .push('/${AppRoutes.notificationScreen}$url');
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // if (!kIsWeb) {
    //   FlutterUxcam
    //       .optIntoSchematicRecordings(); // Confirm that you have user permission for screen recording
    //   FlutterUxConfig config = FlutterUxConfig(
    //     userAppKey: dotenv.env['UX_CAM_APP_KEY'] ?? '',
    //     enableAutomaticScreenNameTagging: true,
    //     enableCrashHandling: true,
    //     enableNetworkLogging: true,
    //   );
    //   FlutterUxcam.setUserIdentity(
    //     LocalStorage('nyoko').getItem('username') ?? '',
    //   );

    //   FlutterUxcam.startWithConfiguration(config);
    // }
    EasyLoading.instance
      ..displayDuration = const Duration(milliseconds: 2000)
      ..indicatorType = EasyLoadingIndicatorType.wave
      // ..loadingStyle = EasyLoadingStyle.dark
      ..loadingStyle = EasyLoadingStyle.custom
      ..maskType = EasyLoadingMaskType.custom
      ..animationStyle = EasyLoadingAnimationStyle.scale
      ..indicatorSize = 80.0
      ..radius = 6.0
      ..progressColor = ColorConsts.kHeadingsAndLogosColor
      ..backgroundColor = Colors.transparent
      // ..boxShadow = <BoxShadow>[]
      ..textColor = ColorConsts.kHeadingsAndLogosColor
      ..maskColor = Colors.black.withValues(alpha: 0.5)
      ..userInteractions = false
      ..progressWidth = 20.0
      ..indicatorColor = Colors.white
      ..infoWidget = const Icon(
        Icons.close_rounded,
        color: Colors.red,
        size: 100.0,
      )
      ..dismissOnTap = false;

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
          ],
          child: GetMaterialApp.router(
            key: Get.key,
            initialBinding: InitialBindings(),
            debugShowCheckedModeBanner: false,
            navigatorObservers: [NavigatorObserver()],
            themeMode: ThemeMode.dark,
            title: 'QPC',
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              // Locale('en', 'GB'), // English, UK
              Locale('en', 'IN'), // English, India
            ],
            checkerboardRasterCacheImages: false,
            theme: ThemeData(
              primaryColor: Colors.white,
              colorScheme: ColorScheme.fromSwatch()
                  .copyWith(secondary: ColorConsts.kCardsColor)
                  .copyWith(secondary: Colors.white),
            ),
            darkTheme: ThemeData(
              useMaterial3: false,
              visualDensity: VisualDensity.adaptivePlatformDensity,
              primaryColor: ColorConsts.kCardsColor,
              cupertinoOverrideTheme: const NoDefaultCupertinoThemeData(
                brightness: Brightness.dark,
                scaffoldBackgroundColor: ColorConsts.kCardsColor,
                barBackgroundColor: ColorConsts.kCardsColor,
                applyThemeToAll: true,
                primaryColor: ColorConsts.kCardsColor,
                primaryContrastingColor: ColorConsts.kHeadingsAndLogosColor,
              ),
              dialogBackgroundColor: ColorConsts.kCardsColor,
              timePickerTheme: TimePickerThemeData(
                backgroundColor: ColorConsts.kCardsColor,
                dialHandColor: ColorConsts.kCardsColor,
                dialTextColor: ColorConsts.kHeadingsAndLogosColor,
                entryModeIconColor: ColorConsts.kHeadingsAndLogosColor,
                hourMinuteTextColor: ColorConsts.kCardsColor,
                dayPeriodTextColor: ColorConsts.kCardsColor,
                hourMinuteColor: ColorConsts.kHeadingsAndLogosColor,
                dayPeriodColor: ColorConsts.kHeadingsAndLogosColor,
                cancelButtonStyle: ButtonStyle(
                  backgroundColor:
                      WidgetStateProperty.all(ColorConsts.kCardsColor),
                  foregroundColor:
                      WidgetStateProperty.all(ColorConsts.kCardsColor),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                dialBackgroundColor: ColorConsts.kCardsColor,
                dayPeriodBorderSide:
                    const BorderSide(color: ColorConsts.kCardsColor, width: 1),
              ),
              datePickerTheme: DatePickerThemeData(
                backgroundColor: ColorConsts.kCardsColor,
                todayBorder:
                    const BorderSide(color: Color(0xFF201F1F), width: 1),
                headerBackgroundColor: ColorConsts.kCardsColor,
                headerForegroundColor: ColorConsts.kHeadingsAndLogosColor,
                elevation: 20,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                ),
                weekdayStyle: const TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontWeight: FontWeight.w500,
                  fontFamily: kFontFamily,
                ),
                headerHeadlineStyle: Theme.of(context)
                    .textTheme
                    .apply(bodyColor: ColorConsts.kTextColor)
                    .titleLarge,
                headerHelpStyle:
                    const TextStyle(color: ColorConsts.kHeadingsAndLogosColor),
                dayStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontFamily: kFontFamily,
                ),
                todayForegroundColor:
                    WidgetStateProperty.all(ColorConsts.kCardsColor),
                todayBackgroundColor:
                    WidgetStateProperty.all(ColorConsts.kHeadingsAndLogosColor),
                yearStyle: const TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontWeight: FontWeight.w500,
                  fontFamily: kFontFamily,
                ),
                dayForegroundColor:
                    WidgetStateProperty.all(ColorConsts.kHeadingsAndLogosColor),
              ),
              dialogTheme: DialogThemeData(
                backgroundColor: ColorConsts.kHeadingsAndLogosColor,
                elevation: 10,
                titleTextStyle: Theme.of(context)
                    .textTheme
                    .apply(bodyColor: ColorConsts.kTextColor)
                    .titleLarge,
                contentTextStyle: Theme.of(context)
                    .textTheme
                    .apply(bodyColor: Colors.white)
                    .bodyMedium,
              ),
              scaffoldBackgroundColor: ColorConsts.kBackgroundColor,
              textTheme: Theme.of(context)
                  .textTheme
                  .apply(bodyColor: ColorConsts.kTextColor),
              appBarTheme: AppBarTheme(
                color: ColorConsts.kBackgroundColor,
                elevation: 0,
                iconTheme: const IconThemeData(color: ColorConsts.kTextColor),
                systemOverlayStyle: SystemUiOverlayStyle.light,
                toolbarTextStyle: Theme.of(context)
                    .textTheme
                    .apply(bodyColor: ColorConsts.kTextColor)
                    .copyWith(
                        titleLarge: Theme.of(context)
                            .textTheme
                            .titleLarge!
                            .copyWith(color: ColorConsts.kTextColor))
                    .bodyMedium,
                titleTextStyle: Theme.of(context)
                    .textTheme
                    .apply(bodyColor: ColorConsts.kTextColor)
                    .copyWith(
                        titleLarge: Theme.of(context)
                            .textTheme
                            .titleLarge!
                            .copyWith(color: ColorConsts.kTextColor))
                    .titleLarge,
              ),
              colorScheme: ColorScheme.fromSwatch()
                  .copyWith(secondary: ColorConsts.kCardsColor)
                  .copyWith(secondary: Colors.white),
            ),
            // routerConfig: routes,
            routeInformationParser: appRoutes.routeInformationParser,

            routerDelegate: appRoutes.routerDelegate,
            routeInformationProvider: appRoutes.routeInformationProvider,
            builder: EasyLoading.init(
                builder: (context, child) => UpgradeAlert(
                      child: child!,
                    )),
          ),
        );
      },
    );
  }
}
