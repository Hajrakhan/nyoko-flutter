import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/auth/controller/invite_controller.dart';
import 'package:nyoko/becomeaph/become-photographer-web.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings-screen-web.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/dashboard/screens/dashboard.dart';
import 'package:nyoko/homescreen/screens/web_home_screeb.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer_web.dart';
import 'package:nyoko/notifications/screens/chats_screen.dart';
import 'package:nyoko/notifications/screens/notification_screen.dart';
import 'package:nyoko/settings/account_settings/account-web.dart';
import 'package:nyoko/settings/account_settings/screens/change_password_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_username_screen.dart';
import 'package:nyoko/auth/screens/forget_password_screen.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/homescreen/screens/home_screen.dart';
import 'package:nyoko/notifications/screens/notification_screen_photographer.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/account_settings/screens/blocked_users_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/account_settings/screens/change_email_screen.dart';
import 'package:nyoko/settings/account_settings/payment/payment.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';
import 'package:nyoko/settings/account_settings/screens/revenue.dart';
import 'package:nyoko/auth/screens/invitation_screen.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/auth/screens/otp_verification_screen.dart';
import 'package:nyoko/auth/screens/reset_password_screen.dart';
import 'package:nyoko/auth/screens/signup_screen.dart';
import 'package:nyoko/becomeaph/becomePhotographer.dart';
import 'package:nyoko/becomeaph/onboarding.dart';
import 'package:nyoko/bookings/calender/calander.dart';
import 'package:nyoko/notifications/messages/messaging.dart';
import 'package:nyoko/dashboard/screens/checklist.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/profile-screen-web.dart';
import 'package:nyoko/settings/screens/terms-and-conditions-screen.dart';
import 'package:nyoko/settings/screens/feedback.dart';
import 'package:nyoko/settings/screens/invite.dart';
import 'package:nyoko/settings/screens/privacypolicy.dart';
import 'package:nyoko/dashboard/screens/leaderboard.dart';
import 'package:nyoko/packages/screens/packages-screen.dart';
import 'package:nyoko/packages/screens/create-package.dart';
import 'package:nyoko/packages/screens/edit-package.dart';
import 'package:nyoko/packages/screens/view-package.dart';
import 'package:nyoko/bookings/photovault/screens/upload.dart';
import 'package:nyoko/bookings/photovault/screens/viewPhotos.dart';
import 'package:nyoko/bookings/photovault/viewPicture.dart';
import 'package:nyoko/settings/profile/profile-screen.dart';
import 'package:nyoko/settings/screens/account-screen.dart';
import 'package:nyoko/settings/screens/bookmarkeduser-screen.dart';
import 'package:nyoko/settings/screens/settings-screen.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/splash/lifecycle-controller.dart';
import 'package:nyoko/splash/splash_screen.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:open_file_manager/open_file_manager.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
import 'package:url_launcher/url_launcher.dart';
import 'firebase_options.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:workmanager/workmanager.dart';
//firebase notifications
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:rxdart/rxdart.dart';

const fetchBackground = "fetchBackground";
// Mandatory if the App is obfuscated or using Flutter 3.1+
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    print(task);
    if (task == fetchBackground) {
      if (inputData != null && inputData.containsKey('bookingId')) {
        await PhotovaultController().downloadImagesIOSAndSaveToGallery(
            inputData['bookingId'], inputData['token']);
      } else {
        print('BookingId not found in inputData');
      }
    }
    return Future.value(true);
  });
}

final LocalStorage storage = LocalStorage('nyoko');

const DarwinInitializationSettings initializationSettingsDarwin =
    DarwinInitializationSettings(notificationCategories: [
  DarwinNotificationCategory(
    "MESSAGE_CATEGORY",
    options: <DarwinNotificationCategoryOption>{
      DarwinNotificationCategoryOption.hiddenPreviewShowTitle,
    },
  ),
]);
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// firebase notifications
// used to pass messages from event handler to the UI
final _messageStreamController = BehaviorSubject<RemoteMessage>();
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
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
          'https://c780748584d67e194713c67eb3151474@o4504820317224960.ingest.sentry.io/4506215563264000';
      // Set tracesSampleRate to 1.0 to capture 100% of transactions for performance monitoring.
      // We recommend adjusting this value in production.
      options.tracesSampleRate = 1.0;
    },
    appRunner: () => runApp(const RestartWidget(child: MyApp())),
  );
}

// ignore: must_be_immutable
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey(debugLabel: "Main Navigator");

class _MyAppState extends State<MyApp> {
  final GoRouter routes = GoRouter(
      navigatorKey: navigatorKey,
      debugLogDiagnostics: true,
      routerNeglect: true,
      onException:
          (BuildContext context, GoRouterState state, dynamic exception) {},
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          pageBuilder: (context, GoRouterState state) => MaterialPage<void>(
            key: state.pageKey,
            child: SplashScreen(),
          ),
          routes: [
            //WEB ROUTES
            GoRoute(
                path: AppRoutes.photographerProfileWeb,
                builder: (_, __) {
                  int id = int.parse(__.pathParameters['id']!);
                  bool fromChat = __.pathParameters['fromChat']! == 'true';

                  return PhotographerProfileWeb(
                    id: id,
                    fromChat: fromChat,
                  );
                }),
            GoRoute(
              path: AppRoutes.bookingsWeb,
              builder: (context, __) => PhotoshootScreenWeb(),
            ),
            //////////////
            GoRoute(
              path: AppRoutes.bottomBarNew,
              builder: (_, __) => BottomBarNew(
                selectedIndex: __.pathParameters['selectedIndex'] != null
                    ? int.parse(__.pathParameters['selectedIndex']!)
                    : 0,
              ),
            ),
            GoRoute(
              path: AppRoutes.uploadPhotosScreen,
              builder: (_, __) {
                Map map = __.extra as Map;
                return UploadManagerScreen(
                    bookingStatus: map['bookingStatus'],
                    folderName: map['folderName'] ?? '',
                    bookingId: map['bookingId']);
              },
            ),

            GoRoute(
              path: AppRoutes.successMessageScreen,
              builder: (context, __) => SuccessMessageScreen(
                args: __.extra as ScreenArguments,
              ),
            ),
            GoRoute(
              path: AppRoutes.splashScreen,
              builder: (context, __) => SplashScreen(),
            ),
            GoRoute(
                path: AppRoutes.homeScreenUser,
                builder: (_, __) => HomeScreenApp()),

            GoRoute(
                path: AppRoutes.homeScreenWeb,
                builder: (_, __) => HomeScreenWeb()),
            GoRoute(
                path: AppRoutes.loginScreen, builder: (_, __) => LoginScreen()),
            GoRoute(
                path: AppRoutes.viewPhotosScreen,
                builder: (_, __) => ViewPhotosScreen()),

            GoRoute(
                path: AppRoutes.otpScreen,
                builder: (_, __) => OtpVerificationScreen()),

            GoRoute(
                path: AppRoutes.inboxScreen, builder: (_, __) => ChatsScreen()),

            GoRoute(
                path: AppRoutes.signupinviteScreen,
                builder: (_, __) {
                  Get.delete<SignupInviteController>();

                  return SignupInvitationScreen();
                }),

            GoRoute(
                path: AppRoutes.messageDetailScreen,
                builder: (_, __) {
                  int? id;
                  int? chatId;
                  String? name;
                  String? avatar;

                  if (__.pathParameters['id'] != null) {
                    id = int.parse(__.pathParameters['id']!);
                    chatId = int.parse(__.pathParameters['chatId']!);
                    if (__.extra != null) {
                      Map map = __.extra as Map;
                      name = map["name"];
                      avatar = map["avatar"];
                    }
                    return MessagingScreen(
                      id: id,
                      chatId: chatId,
                      name: name,
                      avatar: avatar,
                    );
                  } else {
                    return NotificationsScreenPhotographer();
                  }
                }),

            GoRoute(
                path: AppRoutes.settingsScreen,
                builder: (context, __) => SettingScreen()),

            GoRoute(
                path: AppRoutes.signupScreen,
                builder: (_, __) => SignupScreen()),
            GoRoute(
                path: AppRoutes.forgotPassword,
                builder: (_, __) {
                  return ForgotPasswordScreen();
                }),
            GoRoute(
                path: AppRoutes.savedPhotographerWeb,
                builder: (_, __) => BookMarkedUserScreen()),

            GoRoute(
                path: AppRoutes.profileScreenWeb,
                builder: (_, __) => ProfileScreenWeb()),
            GoRoute(
                path: AppRoutes.profileScreenWebId,
                builder: (_, __) {
                  Map map = __.pathParameters as Map;

                  if (map.isNotEmpty) {
                    int id = int.parse(map['id']!);
                    return ProfileScreenWeb(
                      currentIndex: id,
                    );
                  } else {
                    return ProfileScreenWeb();
                  }
                }),
            GoRoute(
                path: AppRoutes.profileScreen,
                builder: (_, __) => ProfileScreen(
                    onPressed: () =>
                        GoRouter.of(_).push('/bottombarnew/${0}'))),
            GoRoute(
                path: AppRoutes.accountScreen,
                builder: (_, __) => AccountScreen()),

            GoRoute(
                path: AppRoutes.accountScreenWeb,
                builder: (_, __) => AccountScreenWeb()),

            GoRoute(
                path: AppRoutes.feedbackScreen,
                builder: (_, __) {
                  Get.put(SettingController());
                  return FeedBackScreen();
                }),
            GoRoute(
                path: AppRoutes.inviteScreen,
                builder: (_, __) => InviteScreen()),

            //selectedIndex for dashboard is 0
            GoRoute(
                path: AppRoutes.homeScreenPhotographer,
                builder: (_, __) => BottomBarNew(
                      selectedIndex: 0,
                    )),

            GoRoute(
                path: AppRoutes.dashbaordScreen,
                builder: (_, __) => DashboardScreen()),
            GoRoute(
                path: AppRoutes.packagesScreen,
                builder: (_, __) => PackagesScreen()),
            //index is 2 for photoshoots
            GoRoute(
                path: AppRoutes.photoshootsScreen,
                builder: (_, __) => BottomBarNew(
                      selectedIndex: 1,
                    )),
            GoRoute(
                path: AppRoutes.chatsScreen,
                builder: (_, __) => NotificationsScreenPhotographer()),
            GoRoute(
                path: AppRoutes.notificationUser,
                builder: (_, __) => NotificationsScreenUser()),
            GoRoute(
                path: AppRoutes.changeCurrencyScreen,
                builder: (_, __) => ChangeCurrency()),
            GoRoute(
                path: AppRoutes.blockedUsersScreen,
                builder: (_, __) => BlockedUsersScreen()),
            GoRoute(
                path: AppRoutes.changeUsernameScreen,
                builder: (_, __) => ChangeUsernameScreen()),
            GoRoute(
                path: AppRoutes.changepasswordScreen,
                builder: (_, __) => ChangePassword()),
            GoRoute(
                path: AppRoutes.changeEmailScreen,
                builder: (_, __) => ChangeEmailScreen()),
            GoRoute(
                path: AppRoutes.addPaymentScreen,
                builder: (_, __) => const PaymentsScreen()),
            GoRoute(
                path: AppRoutes.revenueScreenScreen,
                builder: (_, __) => const RevenueScreen()),
            GoRoute(
                path: AppRoutes.deleteAccountScreen,
                builder: (_, __) => DeleteAccount()),
            GoRoute(
                path: AppRoutes.viewPackageScreen,
                builder: (_, __) => ViewPackage(
                      index: 0,
                    )),

            GoRoute(
                path: AppRoutes.photographerProfileScreen,
                builder: (context, __) {
                  if (__.pathParameters != null) {
                    int id = int.parse(__.pathParameters['id']!);
                    if (__.extra != null) {
                      Map map = __.extra as Map;
                      return PhotographerProfile(
                        fromChat: false,
                        id: id,
                      );
                    } else {
                      return PhotographerProfile(
                        fromChat: false,
                        id: id,
                      );
                    }
                  } else {
                    return PhotographerProfile(
                        fromChat: false,
                        id: ModalRoute.of(context)!.settings.arguments as int);
                  }
                }),
            GoRoute(
                path: AppRoutes.editPackageScreen,
                builder: (context, __) => EditPkgWidget(index: 0)),
            GoRoute(
                path: AppRoutes.viewPictureScreen,
                builder: (context, __) {
                  Map map = __.extra as Map;
                  return ViewPictureScreen(
                    url: map["url"],
                    fromFile: map["fromFile"],
                  );
                }),
            GoRoute(
                path: AppRoutes.exploreScreen,
                builder: (_, __) => BottomBarNew(selectedIndex: 2)),
            GoRoute(
                path: AppRoutes.createPackageScreen,
                builder: (_, __) => CreatePkgWidget()),
            GoRoute(
                path: AppRoutes.bookmarkedUserScreen,
                builder: (_, __) => BookMarkedUserScreen()),
            GoRoute(
                path: AppRoutes.termsAndConditions,
                builder: (_, __) => TermsAndConditions()),
            GoRoute(
                path: AppRoutes.privacyPolicyScreen,
                builder: (_, __) => PrivacyPolicy()),

            GoRoute(
                path: AppRoutes.viewPictureScreen,
                builder: (context, __) => ViewPictureScreen(
                      url: ModalRoute.of(context)!.settings.arguments as String,
                    )),

            GoRoute(
                path: AppRoutes.photoshootDetailScreen,
                builder: (context, __) {
                  try {
                    int bookingId = int.parse(__.pathParameters['id']!);
                    Get.delete<BookingDetailController>();
                    BookingDetailController photoshootController =
                        Get.put(BookingDetailController());
                    photoshootController.selectedBooking == null;
                    photoshootController.getBookingByIdBe(bookingId);
                    print(__.extra);
                    return ViewBookingDetailScreen(
                      bookingId: bookingId,
                      onPressed: __.extra == null
                          ? () {
                              GoRouter.of(context).pop();

                              // BottombarController bottomBarController =
                              //     Get.find();
                              // bottomBarController.onreset();
                              // PersistentNavBarNavigator.pushNewScreen(context,
                              //     screen: BottomBarNew());
                            }
                          : () {
                              GoRouter.of(context).pop();
                            },
                    );
                  } catch (e) {
                    return SplashScreen();
                  }
                }),
            GoRoute(
                path: AppRoutes.becomePhotographerScreen,
                builder: (_, __) => BecomePhotographerScreen(
                    onPressed: () =>
                        GoRouter.of(_).push('/bottombarnew/${0}'))),

            GoRoute(
                path: AppRoutes.becomePhotographerScreenWeb,
                builder: (_, __) => BecomePhotographerScreenWeb(
                    onPressed: () =>
                        GoRouter.of(_).push('/bottombarnew/${0}'))),

            GoRoute(
                path: AppRoutes.leaderBoardScreen,
                builder: (_, __) => LeaderBoardScreen()),
            GoRoute(
                path: AppRoutes.resetPasswordScreen,
                builder: (context, __) => ResetPassScreen(
                      code: __.pathParameters['code']!,
                    )),
            GoRoute(
                path: AppRoutes.calenderScreen,
                builder: (_, __) => const CalenderScreen()),
            GoRoute(
                path: AppRoutes.checklistScreen,
                builder: (_, __) => const ChecklistScreen()),
            GoRoute(
                path: AppRoutes.onBoardAsPhotographerScreen,
                builder: (_, __) => const OnboardasPhotographer()),
          ],
        ),
      ]);

  @override
  void initState() {
    flutterLocalNotificationsPlugin.initialize(
        // ignore: prefer_const_constructors
        InitializationSettings(
          // ignore: prefer_const_constructors
          android: AndroidInitializationSettings('app_icon'),
          iOS: initializationSettingsDarwin,
        ), onDidReceiveNotificationResponse:
            (NotificationResponse notificationResponse) async {
      if (notificationResponse.payload != null) {
        print(notificationResponse.payload);

        /// if payload is file path or not

        print("Massage clicked local notification");
        if (await isFilePath(notificationResponse.payload!)) {
          openFileManager(
            androidConfig: AndroidConfig(
              folderType: FolderType.recent,
            ),
            iosConfig: IosConfig(
              // Path is case-sensitive here.
              subFolderPath: notificationResponse.payload!,
            ),
          );
        } else if (notificationResponse.payload == 'photos-redirect://') {
          String _url = "photos-redirect://";
          launchUrl(Uri.parse(_url));
        } else if (isAppLink(notificationResponse.payload!)) {
          print("Massage clicked local notification isAppLink");
          String url = notificationResponse.payload!
              .replaceFirst('https://api.nyoko.com', "");
          print(url);
          GoRouter.of(navigatorKey.currentContext!).push(url);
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
        .then((NotificationSettings settings) {
      debugPrint('User granted permission: ${settings.authorizationStatus}');
    });
    FirebaseMessaging.instance.getToken().then((String? token) {
      assert(token != null);
      debugPrint("FCM Token: $token");
      // Store the token or send it to your server
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _messageStreamController.sink.add(message);
    });
    _messageStreamController.stream.listen((RemoteMessage message) {
      if (message.data['type'] != null) {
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
            payload: message.data['uri'] ?? '/',
          );
        }
      }
    });

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    //on tap notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("Massage clicked");
      if (message.data['uri'] != null) {
        if (isAppLink(message.data['uri'])) {
          String url =
              message.data['uri'].replaceFirst('https://api.nyoko.com', "");
          GoRouter.of(navigatorKey.currentContext!).push(url);
        } else {
          openFileManager(
            androidConfig: AndroidConfig(
              folderType: FolderType.recent,
            ),
            iosConfig: IosConfig(
              // Path is case-sensitive here.
              subFolderPath: message.data['uri'],
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
      ..boxShadow = <BoxShadow>[]
      ..textColor = ColorConsts.kHeadingsAndLogosColor
      ..maskColor = Colors.black.withOpacity(0.5)
      ..userInteractions = false
      ..progressWidth = 20.0
      ..indicatorColor = Colors.white
      ..infoWidget = const Icon(
        Icons.close_rounded,
        color: Colors.red,
        size: 100.0,
      )
      ..dismissOnTap = false;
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
        // key: navigatorKey,
        title: 'NYOKO',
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
                  MaterialStateProperty.all(ColorConsts.kCardsColor),
              foregroundColor:
                  MaterialStateProperty.all(ColorConsts.kCardsColor),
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
            todayBorder: const BorderSide(color: Color(0xFF201F1F), width: 1),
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
                MaterialStateProperty.all(ColorConsts.kCardsColor),
            todayBackgroundColor:
                MaterialStateProperty.all(ColorConsts.kHeadingsAndLogosColor),
            yearStyle: const TextStyle(
              color: ColorConsts.kHeadingsAndLogosColor,
              fontWeight: FontWeight.w500,
              fontFamily: kFontFamily,
            ),
            dayForegroundColor:
                MaterialStateProperty.all(ColorConsts.kHeadingsAndLogosColor),
          ),
          dialogTheme: DialogTheme(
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
        routeInformationParser: routes.routeInformationParser,
        routerDelegate: routes.routerDelegate,
        routeInformationProvider: routes.routeInformationProvider,
        builder: EasyLoading.init(
          builder: (context, child) => child!,
        ),
      ),
    );
  }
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

class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
    Get.lazyPut<SettingController>(() => SettingController());

    Get.lazyPut<PhotoshootController>(() => PhotoshootController());
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<NotificationController>(() => NotificationController());
    Get.lazyPut<DashboardController>(() => DashboardController());
    Get.lazyPut<BottombarController>(() => BottombarController());
    Get.lazyPut<ChatControllerGetx>(() => ChatControllerGetx());

    Get.put(InitializationController());
    Get.put(LifecycleController());
  }
}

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

  @override
  void onClose() {
    super.onClose();
  }
}
