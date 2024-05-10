import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/account_settings/screens/change_password_screen.dart';
import 'package:nyoko/account_settings/screens/change_username_screen.dart';
import 'package:nyoko/auth/screens/forget_password_screen.dart';
import 'package:nyoko/photogrpaher_profile.dart/photographer.dart';
import 'package:nyoko/search_screen/screens/home_screen.dart';
import 'package:nyoko/search_screen/screens/search_screen.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/notifications/notification_screen.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/common_p.dart';
import 'package:nyoko/providers/leaderboard.dart';
import 'package:nyoko/providers/location.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/photographer.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/account_settings/screens/blocked_users_screen.dart';
import 'package:nyoko/screens/account/change_currency.dart';
import 'package:nyoko/account_settings/screens/change_email_screen.dart';
import 'package:nyoko/screens/account/delete_account.dart';
import 'package:nyoko/screens/account/payment.dart';
import 'package:nyoko/screens/account/revenue.dart';
import 'package:nyoko/auth/screens/invitation_screen.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/auth/screens/otp_verification_screen.dart';
import 'package:nyoko/auth/screens/reset_password_screen.dart';
import 'package:nyoko/auth/screens/signup_screen.dart';
import 'package:nyoko/screens/becomeaph/becomePhotographer.dart';
import 'package:nyoko/screens/becomeaph/onboarding.dart';
import 'package:nyoko/screens/bookings/details.dart';
import 'package:nyoko/screens/calander/calander.dart';
import 'package:nyoko/screens/chat/messaging.dart';
import 'package:nyoko/screens/checklist.dart';
import 'package:nyoko/screens/common/aboutus.screen.dart';
import 'package:nyoko/screens/common/contact_us.dart';
import 'package:nyoko/screens/common/feedback.dart';
import 'package:nyoko/screens/common/invite.dart';
import 'package:nyoko/screens/common/privacypolicy.dart';
import 'package:nyoko/screens/leaderboard/leaderboard.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/packages/create.dart';
import 'package:nyoko/screens/packages/edit.dart';
import 'package:nyoko/screens/packages/view.dart';
import 'package:nyoko/screens/photoshootDetail/shootDetail.dart';
import 'package:nyoko/screens/photovault/upload.dart';
import 'package:nyoko/screens/photovault/viewPhotos.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/settings/account.dart';
import 'package:nyoko/screens/settings/bookmarkeduser.dart';
import 'package:nyoko/screens/settings/settings.dart';
import 'package:nyoko/splash/splash_screen.dart';
import 'package:nyoko/widgets/bottombarnew.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:timezone/data/latest.dart' as tz;
import 'package:workmanager/workmanager.dart';

// Mandatory if the App is obfuscated or using Flutter 3.1+
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    //simpleTask will be emitted here.

    return Future.value(true);
  });
}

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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Workmanager().initialize(
    callbackDispatcher,
  );
  Workmanager().registerPeriodicTask(
    "1",
    "simpleTask",
    frequency: const Duration(seconds: 15),
    initialDelay: const Duration(seconds: 10),
    constraints: Constraints(
      networkType: NetworkType.connected,
    ),
  );

  // await FlutterDownloader.initialize(
  //     debug: false // optional: set false to disable printing logs to console
  //     );
  // await FlutterDownloader.registerCallback(downloadCallback);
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
            child: const SplashScreen(),
          ),
          routes: [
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
                builder: (_, __) => HomeScreen()),
            GoRoute(
                path: AppRoutes.loginScreen, builder: (_, __) => LoginScreen()),
            GoRoute(
                path: AppRoutes.viewPhotosScreen,
                builder: (_, __) => const ViewPhotosScreen()),

            GoRoute(
                path: AppRoutes.otpScreen,
                builder: (_, __) => OtpVerificationScreen()),
            GoRoute(
                path: AppRoutes.inviteScreen,
                builder: (_, __) => SignupInvitationScreen()),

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
                    return NotificationsScreen();
                  }
                }),

            GoRoute(
                path: AppRoutes.settingsScreen,
                builder: (context, __) => SettingsScreen(
                    isPhotographer:
                        Provider.of<ProfileP>(context).isVerifiedPhotographer(),
                    isAbleToRequest:
                        Provider.of<ProfileP>(context).ableToRequest,
                    isLogedIn: Provider.of<Authentication>(context).isAuth)),

            GoRoute(
                path: AppRoutes.signupScreen,
                builder: (_, __) => SignupScreen()),
            GoRoute(
                path: AppRoutes.forgotPassword,
                builder: (_, __) {
                  return ForgotPasswordScreen();
                }),
            // ignore: equal_keys_in_map
            GoRoute(
                path: AppRoutes.settingsScreen,
                builder: (context, __) => SettingsScreen(
                    isPhotographer:
                        Provider.of<ProfileP>(context).isVerifiedPhotographer(),
                    isAbleToRequest:
                        Provider.of<ProfileP>(context).ableToRequest,
                    isLogedIn: Provider.of<Authentication>(context).isAuth)),

            GoRoute(
                path: AppRoutes.profileScreen,
                builder: (_, __) => ProfileScreen(
                    onPressed: () =>
                        GoRouter.of(_).push('/bottombarnew/${0}'))),
            GoRoute(
                path: AppRoutes.accountScreen,
                builder: (_, __) => const AccountScreen()),
            GoRoute(
                path: AppRoutes.contactUsScreen,
                builder: (_, __) => ContactUs(
                      onPressed: () =>
                          GoRouter.of(_).push('/bottombarnew/${0}'),
                    )),
            GoRoute(
                path: AppRoutes.feedbackScreen,
                builder: (_, __) => const FeedBackScreen()),
            GoRoute(
                path: AppRoutes.inviteScreen,
                builder: (_, __) => const InviteScreen()),

            //selectedIndex for dashboard is 0
            GoRoute(
                path: AppRoutes.homeScreenPhotographer,
                builder: (_, __) => BottomBarNew(
                      selectedIndex: 0,
                    )),
            GoRoute(
                path: AppRoutes.packagesScreen,
                builder: (_, __) => const PackagesScreen()),
            //index is 2 for photoshoots
            GoRoute(
                path: AppRoutes.photoshootsScreen,
                builder: (_, __) => BottomBarNew(
                      selectedIndex: 1,
                    )),
            GoRoute(
                path: AppRoutes.chatsScreen,
                builder: (_, __) => NotificationsScreen()),
            GoRoute(
                path: AppRoutes.changeCurrencyScreen,
                builder: (_, __) => const ChangeCurrency()),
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
                builder: (_, __) => const DeleteAccount()),
            GoRoute(
                path: AppRoutes.viewPackageScreen,
                builder: (_, __) => ViewPackage(
                      package: __.extra as PackageModel,
                    )),
            GoRoute(
                path: AppRoutes.searchScreen,
                builder: (_, __) =>
                    SearchedScreen(search: __.pathParameters['searched'])),
            GoRoute(
                path: AppRoutes.bookingDetailsScreen,
                builder: (_, __) {
                  Map map = __.extra as Map<String, dynamic>;
                  return BookingDetailScreen(
                      photographerFUllProfile: map['photographerFUllProfile']);
                }),
            GoRoute(
                path: AppRoutes.photographerProfileScreen,
                builder: (context, __) {
                  if (__.pathParameters != null) {
                    int id = int.parse(__.pathParameters['id']!);
                    if (__.extra != null) {
                      Map map = __.extra as Map;
                      return PhotographerProfile(
                        id: id,
                        packagesonSearch: map['packagesonSearch'],
                      );
                    } else {
                      return PhotographerProfile(
                        id: id,
                      );
                    }
                  } else {
                    return PhotographerProfile(
                        id: ModalRoute.of(context)!.settings.arguments as int);
                  }
                }),
            GoRoute(
                path: AppRoutes.editPackageScreen,
                builder: (context, __) => EditPkgWidget(
                      pkg: __.extra as PackageModel,
                    )),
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
                path: AppRoutes.searchScreen,
                builder: (context, __) => SearchedScreen(
                    search:
                        ModalRoute.of(context)!.settings.arguments as String)),
            //explore page is on index 2 in bottom bar
            GoRoute(
                path: AppRoutes.exploreScreen,
                builder: (_, __) => BottomBarNew(selectedIndex: 2)),
            GoRoute(
                path: AppRoutes.createPackageScreen,
                builder: (_, __) => const CreatePkgWidget()),
            GoRoute(
                path: AppRoutes.bookmarkedUserScreen,
                builder: (_, __) => const BookMarkedUserScreen()),
            GoRoute(
                path: AppRoutes.termsAndConditions,
                builder: (_, __) => const TermsAndConditions()),
            GoRoute(
                path: AppRoutes.privacyPolicyScreen,
                builder: (_, __) => const PrivacyPolicy()),

            GoRoute(
                path: AppRoutes.viewPictureScreen,
                builder: (context, __) => ViewPictureScreen(
                      url: ModalRoute.of(context)!.settings.arguments as String,
                    )),

            GoRoute(
                path: AppRoutes.photoshootDetailScreen,
                builder: (context, __) {
                  return ShootDetailScreen(
                    bookingId: int.parse(__.pathParameters['id']!),
                    onPressed: __.extra == null
                        ? () {
                            GoRouter.of(context).push('/bottombarnew/${0}');
                          }
                        : () {
                            context.pop();
                          },
                  );
                }),
            GoRoute(
                path: AppRoutes.becomePhotographerScreen,
                builder: (_, __) => BecomePhotographerScreen(
                    onPressed: () =>
                        GoRouter.of(_).push('/bottombarnew/${0}'))),

            GoRoute(
                path: AppRoutes.leaderBoardScreen,
                builder: (_, __) => LeaderBoardScreen()),
            GoRoute(
                path: AppRoutes.resetPasswordScreen,
                builder: (context, __) => ResetPassScreen(
                    code: __.pathParameters['code']!,
                    onPressed: () =>
                        GoRouter.of(context).push('/bottombarnew/${0}'))),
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
        String url = notificationResponse.payload!
            .replaceFirst('https://api.nyoko.com', "");
        GoRouter.of(navigatorKey.currentContext!).push(url);
      }
    });
    super.initState();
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
      ..errorWidget = const Icon(
        Icons.close_rounded,
        color: Colors.red,
        size: 100.0,
      )
      ..dismissOnTap = false;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => Authentication()),
        ChangeNotifierProvider(create: (_) => ProfileP()),
        ChangeNotifierProvider(create: (_) => Portfolio_P()),
        ChangeNotifierProvider(create: (_) => Common_P()),
        ChangeNotifierProvider(create: (_) => BookingP()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => SearchP()),
        ChangeNotifierProvider(create: (_) => PhotographerProfilrProvider()),
        ChangeNotifierProvider(create: (_) => ReviewsProvider()),
        ChangeNotifierProvider(create: (_) => PackageProvider()),
        ChangeNotifierProvider(create: (_) => LocationP()),
        ChangeNotifierProvider(create: (_) => UserP()),
        ChangeNotifierProvider(create: (_) => PhotoVaultP()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => LeaderboardProvider()),
        ChangeNotifierProvider(create: (_) => FileUploadProvider()),
      ],
      child: GetMaterialApp.router(
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        // key: navigatorKey,
        title: 'NYOKO',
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
            todayBorder:
                const BorderSide(color: ColorConsts.kCardsColor, width: 1),
            headerBackgroundColor: Colors.black,
            headerForegroundColor: ColorConsts.kHeadingsAndLogosColor,
            elevation: 20,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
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
