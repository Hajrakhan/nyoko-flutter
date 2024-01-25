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
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/common_p.dart';
import 'package:nyoko/providers/explorep.dart';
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
import 'package:nyoko/screens/account/change_currency.dart';
import 'package:nyoko/screens/account/change_email.dart';
import 'package:nyoko/screens/account/change_password.dart';
import 'package:nyoko/screens/account/change_username.dart';
import 'package:nyoko/screens/account/delete_account.dart';
import 'package:nyoko/screens/account/payment.dart';
import 'package:nyoko/screens/account/revenue.dart';
import 'package:nyoko/screens/account/storage.dart';
import 'package:nyoko/screens/auth/forget_pass.dart';
import 'package:nyoko/screens/auth/invitation.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/auth/otp.dart';
import 'package:nyoko/screens/auth/reset_pass.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/becomeaph/becomePhotographer.dart';
import 'package:nyoko/screens/becomeaph/onboarding.dart';
import 'package:nyoko/screens/bookings/details.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:nyoko/screens/bookings/search.dart';
import 'package:nyoko/screens/calander/calander.dart';
import 'package:nyoko/screens/chat/chats.dart';
import 'package:nyoko/screens/chat/messaging.dart';
import 'package:nyoko/screens/checklist.dart';
import 'package:nyoko/screens/common/contact_us.dart';
import 'package:nyoko/screens/common/feedback.dart';
import 'package:nyoko/screens/common/invite.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/screens/explore.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/screens/leaderboard/leaderboard.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/packages/create.dart';
import 'package:nyoko/screens/packages/edit.dart';
import 'package:nyoko/screens/packages/view.dart';
import 'package:nyoko/screens/photoshootDetail/photoshootDetails.dart';
import 'package:nyoko/screens/photoshootDetail/shootDetail.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:nyoko/screens/photovault/upload.dart';
import 'package:nyoko/screens/photovault/viewPhotos.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/settings/account.dart';
import 'package:nyoko/screens/settings/bookmarkeduser.dart';
import 'package:nyoko/screens/settings/settings.dart';
import 'package:nyoko/screens/splash.dart';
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
          path: '/',
          pageBuilder: (context, GoRouterState state) => MaterialPage<void>(
            key: state.pageKey,
            child: const SplashScreen(),
          ),
          routes: [
            GoRoute(
              path: BottomBarNew.routeName,
              builder: (_, __) => BottomBarNew(
                selectedIndex: __.pathParameters['selectedIndex'] != null
                    ? int.parse(__.pathParameters['selectedIndex']!)
                    : 0,
              ),
            ),
            GoRoute(
              path: UploadManagerScreen.routeName,
              builder: (_, __) {
                Map map = __.extra as Map;
                return UploadManagerScreen(
                    showUploadButton: map['showUploadButton'],
                    folderName: map['folderName'] ?? '',
                    bookingId: map['bookingId']);
              },
            ),

            GoRoute(
              path: MessageScreen.routeName,
              builder: (context, __) => MessageScreen(
                args: __.extra as ScreenArguments,
              ),
            ),
            GoRoute(
              path: 'splash',
              builder: (context, __) => SplashScreen(),
            ),
            GoRoute(
                path: HomeScreen.routeName,
                builder: (_, __) => const HomeScreen()),
            GoRoute(
                path: LoginScreen.routeName,
                builder: (_, __) => const LoginScreen()),
            GoRoute(
                path: ViewPhotosScreen.routeName,
                builder: (_, __) => const ViewPhotosScreen()),

            GoRoute(
                path: OtpVerificationScreen.routeName,
                builder: (_, __) => const OtpVerificationScreen()),
            GoRoute(
                path: SignupInvitationCodeScreen.routeName,
                builder: (_, __) => const SignupInvitationCodeScreen()),

            GoRoute(
                path: MessagingScreen.routeName,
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
                      avatar = map["avator"];
                    }
                    return MessagingScreen(
                      id: id,
                      chatId: chatId,
                      name: name,
                      avatar: avatar,
                    );
                  } else {
                    return const NotificationsScreen();
                  }
                }),

            GoRoute(
                path: SettingsScreen.routeName,
                builder: (context, __) => SettingsScreen(
                    isPhotographer:
                        Provider.of<ProfileP>(context).isVerifiedPhotographer(),
                    isAbleToRequest:
                        Provider.of<ProfileP>(context).ableToRequest,
                    isLogedIn: Provider.of<Authentication>(context).isAuth)),

            GoRoute(
                path: SignUpScreen.routeName,
                builder: (_, __) => const SignUpScreen()),
            GoRoute(
                path: ForgotPassScreen.routeName,
                builder: (_, __) {
                  return ForgotPassScreen();
                }),
            // ignore: equal_keys_in_map
            GoRoute(
                path: SettingsScreen.routeName,
                builder: (context, __) => SettingsScreen(
                    isPhotographer:
                        Provider.of<ProfileP>(context).isVerifiedPhotographer(),
                    isAbleToRequest:
                        Provider.of<ProfileP>(context).ableToRequest,
                    isLogedIn: Provider.of<Authentication>(context).isAuth)),

            GoRoute(
                path: ProfileScreen.routeName,
                builder: (_, __) => ProfileScreen(
                    onPressed: () =>
                        GoRouter.of(_).push('/bottombarnew/${0}'))),
            GoRoute(
                path: AccountScreen.routeName,
                builder: (_, __) => const AccountScreen()),
            GoRoute(
                path: ContactUs.routeName,
                builder: (_, __) => ContactUs(
                      onPressed: () =>
                          GoRouter.of(_).push('/bottombarnew/${0}'),
                    )),
            GoRoute(
                path: FeedBackScreen.routeName,
                builder: (_, __) => const FeedBackScreen()),
            GoRoute(
                path: InviteScreen.routeName,
                builder: (_, __) => const InviteScreen()),

            //selectedIndex for dashboard is 0
            GoRoute(
                path: DashboardScreen.routeName,
                builder: (_, __) => BottomBarNew(
                      selectedIndex: 0,
                    )),
            GoRoute(
                path: PackagesScreen.routeName,
                builder: (_, __) => const PackagesScreen()),
            //index is 2 for photoshoots
            GoRoute(
                path: PhotoshootScreen.routeName,
                builder: (_, __) => BottomBarNew(
                      selectedIndex: 1,
                    )),
            GoRoute(
                path: NotificationsScreen.routeName,
                builder: (_, __) => const NotificationsScreen()),
            GoRoute(
                path: ChangeCurrency.routeName,
                builder: (_, __) => const ChangeCurrency()),
            GoRoute(
                path: ChangeUsername.routeName,
                builder: (_, __) => const ChangeUsername()),
            GoRoute(
                path: ChangePassword.routeName,
                builder: (_, __) => const ChangePassword()),
            GoRoute(
                path: ChangeEmail.routeName,
                builder: (_, __) => const ChangeEmail()),
            GoRoute(
                path: PaymentsScreen.routeName,
                builder: (_, __) => const PaymentsScreen()),
            GoRoute(
                path: RevenueScreen.routeName,
                builder: (_, __) => const RevenueScreen()),
            GoRoute(
                path: StorageScreen.routeName,
                builder: (_, __) => const StorageScreen()),
            GoRoute(
                path: DeleteAccount.routeName,
                builder: (_, __) => const DeleteAccount()),
            GoRoute(
                path: ViewPackage.routeName,
                builder: (_, __) => ViewPackage(
                      package: __.extra as PackageModel,
                    )),
            GoRoute(
                path: SearcedScreen.routeName,
                builder: (_, __) =>
                    SearcedScreen(__.pathParameters['searched'])),
            GoRoute(
                path: BookingDetailScreen.routeName,
                builder: (_, __) {
                  Map map = __.extra as Map<String, dynamic>;
                  return BookingDetailScreen(
                      id: map['id'],
                      packagesonSearch: map['packagesonSearch'],
                      startDateTime: map['startDateTime'],
                      endDateTime: map['endDateTime'],
                      reviewdata: map['reviewdata'],
                      photographerFUllProfile: map['photographerFUllProfile']);
                }),
            GoRoute(
                path: PhotographerProfile.routeName,
                builder: (context, __) {
                  if (__.pathParameters != null) {
                    int id = int.parse(__.pathParameters['id']!);
                    if (__.extra != null) {
                      Map map = __.extra as Map;
                      return PhotographerProfile(
                        id: id,
                        location: map['location'],
                        selectedsDate: map['selectedsDate'],
                        selectedeDate: map['selectedeDate'],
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
                path: EditPkgWidget.routeName,
                builder: (context, __) => EditPkgWidget(
                      pkg: __.extra as PackageModel,
                    )),
            GoRoute(
                path: ViewPictureScreen.routeName,
                builder: (context, __) {
                  Map map = __.extra as Map;
                  return ViewPictureScreen(
                    url: map["url"],
                    fromFile: map["fromFile"],
                  );
                }),
            GoRoute(
                path: SearcedScreen.routeName,
                builder: (context, __) => SearcedScreen(
                    ModalRoute.of(context)!.settings.arguments as String)),
            //explore page is on index 2 in bottom bar
            GoRoute(
                path: ExploreScreen.routeName,
                builder: (_, __) => BottomBarNew(selectedIndex: 2)),
            GoRoute(
                path: CreatePkgWidget.routeName,
                builder: (_, __) => const CreatePkgWidget()),
            GoRoute(
                path: BookMarkedUserScreen.routeName,
                builder: (_, __) => const BookMarkedUserScreen()),

            GoRoute(
                path: ViewPictureScreen.routeName,
                builder: (context, __) => ViewPictureScreen(
                      url: ModalRoute.of(context)!.settings.arguments as String,
                    )),
            GoRoute(
                path: ShootDetailScreen.routeName,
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
                path: PhotoshootDetailsScreen.routeName,
                builder: (context, __) {
                  if (__.pathParameters['id'] != null) {
                    return PhotoshootDetailsScreen(
                      booking:
                          __.extra != null ? __.extra as BookingModel : null,
                      bookingId: int.parse(__.pathParameters['id']!),
                      onPressed: __.extra == null
                          ? () {
                              GoRouter.of(context).push('/bottombarnew/${0}');
                            }
                          : () {
                              context.pop();
                            },
                    );
                  } else {
                    return PhotoshootDetailsScreen(
                      booking: null,
                      bookingId:
                          ModalRoute.of(context)!.settings.arguments as int,
                    );
                  }
                }),
            GoRoute(
                path: BecomePhotographerScreen.routeName,
                builder: (_, __) => BecomePhotographerScreen(
                    onPressed: () =>
                        GoRouter.of(_).push('/bottombarnew/${0}'))),

            GoRoute(
                path: LeaderBoardScreen.routeName,
                builder: (_, __) => LeaderBoardScreen()),
            GoRoute(
                path: ResetPassScreen.routeName,
                builder: (context, __) => ResetPassScreen(
                    code: __.pathParameters['code']!,
                    onPressed: () =>
                        GoRouter.of(context).push('/bottombarnew/${0}'))),
            GoRoute(
                path: CalenderScreen.routeName,
                builder: (_, __) => const CalenderScreen()),
            GoRoute(
                path: ChecklistScreen.routeName,
                builder: (_, __) => const ChecklistScreen()),
            GoRoute(
                path: OnboardasPhotographer.routeName,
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
      print(notificationResponse);
      if (notificationResponse.payload != null) {
        print('wqwq');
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
        ChangeNotifierProvider(create: (_) => ExploreProvider()),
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
