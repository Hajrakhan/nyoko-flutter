import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/backend/auth.dart';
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
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/becomePhotographer.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:nyoko/screens/bookings/search.dart';
import 'package:nyoko/screens/calander/calander.dart';
import 'package:nyoko/screens/checklist.dart';
import 'package:nyoko/screens/common/contact_us.dart';
import 'package:nyoko/screens/common/feedback.dart';
import 'package:nyoko/screens/common/invite.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/screens/explore.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/consts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:nyoko/screens/chat/chats.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/packages/create.dart';
import 'package:nyoko/screens/photoshootDetails.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:nyoko/screens/photovault/files.dart';
import 'package:nyoko/screens/photovault/folders.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/settings/account.dart';
import 'package:nyoko/screens/settings/bookmarkeduser.dart';
import 'package:nyoko/screens/settings/settings.dart';
import 'package:nyoko/screens/splash.dart';
import 'package:nyoko/widgets/bottombarnew.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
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
  flutterLocalNotificationsPlugin.initialize(
    // ignore: prefer_const_constructors
    InitializationSettings(
      // ignore: prefer_const_constructors
      android: AndroidInitializationSettings('app_icon'),
      iOS: initializationSettingsDarwin,
    ),
  );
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
  runApp(RestartWidget(child: MyApp()));
}

// ignore: must_be_immutable
class MyApp extends StatelessWidget {
  MyApp({super.key});
  LocalStorage storage = LocalStorage('nyoko');

  @override
  Widget build(BuildContext context) {
    EasyLoading.instance
      ..displayDuration = const Duration(milliseconds: 1000)
      ..indicatorType = EasyLoadingIndicatorType.wave
      // ..loadingStyle = EasyLoadingStyle.dark
      ..loadingStyle = EasyLoadingStyle.custom
      ..maskType = EasyLoadingMaskType.custom
      ..animationStyle = EasyLoadingAnimationStyle.scale
      ..indicatorSize = 80.0
      ..radius = 6.0
      ..progressColor = kSecondaryColor
      ..backgroundColor = Colors.transparent
      ..boxShadow = <BoxShadow>[]
      ..textColor = kSecondaryColor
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
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        title: 'NYOKO',
        checkerboardRasterCacheImages: false,
        theme: ThemeData(
          primaryColor: Colors.white,
          backgroundColor: Colors.white,
        ),
        darkTheme: ThemeData(
          useMaterial3: false,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          primaryColor: kPrimaryColor,
          cupertinoOverrideTheme: const NoDefaultCupertinoThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: kPrimaryColor,
            barBackgroundColor: kPrimaryColor,
            applyThemeToAll: true,
            primaryColor: kPrimaryColor,
            primaryContrastingColor: kSecondaryColor,
          ),
          dialogBackgroundColor: kPrimaryColor,
          timePickerTheme: TimePickerThemeData(
            backgroundColor: kPrimaryColor,
            dialHandColor: kPrimaryColor,
            dialTextColor: kSecondaryColor,
            entryModeIconColor: kSecondaryColor,
            hourMinuteTextColor: kAccentColor,
            dayPeriodTextColor: kAccentColor,
            hourMinuteColor: kSecondaryColor,
            dayPeriodColor: kSecondaryColor,
            cancelButtonStyle: ButtonStyle(
              backgroundColor: MaterialStateProperty.all(kAccentColor),
              foregroundColor: MaterialStateProperty.all(kPrimaryColor),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            dialBackgroundColor: kAccentColor,
            dayPeriodBorderSide:
                const BorderSide(color: kAccentColor, width: 1),
          ),
          datePickerTheme: DatePickerThemeData(
            backgroundColor: kPrimaryColor,
            todayBorder: const BorderSide(color: kPrimaryColor, width: 1),
            headerBackgroundColor: Colors.black,
            headerForegroundColor: kSecondaryColor,
            elevation: 20,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            weekdayStyle: const TextStyle(
              color: kSecondaryColor,
              fontWeight: FontWeight.w500,
              fontFamily: kFontFamily,
            ),
            headerHeadlineStyle: Theme.of(context)
                .textTheme
                .apply(bodyColor: kTextColor)
                .titleLarge,
            headerHelpStyle: const TextStyle(color: kSecondaryColor),
            dayStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontFamily: kFontFamily,
            ),
            todayForegroundColor: MaterialStateProperty.all(kPrimaryColor),
            todayBackgroundColor: MaterialStateProperty.all(kSecondaryColor),
            yearStyle: const TextStyle(
              color: kSecondaryColor,
              fontWeight: FontWeight.w500,
              fontFamily: kFontFamily,
            ),
            dayForegroundColor: MaterialStateProperty.all(kSecondaryColor),
          ),
          dialogTheme: DialogTheme(
            backgroundColor: kSecondaryColor,
            elevation: 10,
            titleTextStyle: Theme.of(context)
                .textTheme
                .apply(bodyColor: kTextColor)
                .titleLarge,
            contentTextStyle: Theme.of(context)
                .textTheme
                .apply(bodyColor: Colors.white)
                .bodyMedium,
          ),
          scaffoldBackgroundColor: kBackgroundColor,
          textTheme: Theme.of(context).textTheme.apply(bodyColor: kTextColor),
          appBarTheme: AppBarTheme(
            color: kBackgroundColor,
            elevation: 0,
            iconTheme: const IconThemeData(color: kTextColor),
            systemOverlayStyle: SystemUiOverlayStyle.light,
            toolbarTextStyle: Theme.of(context)
                .textTheme
                .apply(bodyColor: kTextColor)
                .copyWith(
                    titleLarge: Theme.of(context)
                        .textTheme
                        .titleLarge!
                        .copyWith(color: kTextColor))
                .bodyMedium,
            titleTextStyle: Theme.of(context)
                .textTheme
                .apply(bodyColor: kTextColor)
                .copyWith(
                    titleLarge: Theme.of(context)
                        .textTheme
                        .titleLarge!
                        .copyWith(color: kTextColor))
                .titleLarge,
          ),
          colorScheme: ColorScheme.fromSwatch()
              .copyWith(secondary: kPrimaryColor)
              .copyWith(secondary: Colors.white),
        ),
        home: FutureBuilder(
          future: storage.ready,
          builder: (context, snapshot) {
            if (snapshot.data == null) {
              return const Scaffold(
                body: Center(child: SplashScreen()),
              );
            } else {
              return const BottomBarNew();
            }
          },
        ),
        routes: {
          BottomBarNew.routeName: (context) => const BottomBarNew(),
          SplashScreen.routeName: (context) => const SplashScreen(),
          HomeScreen.routeName: (context) => HomeScreen(),
          LoginScreen.routeName: (context) => const LoginScreen(),
          SettingsScreen.routeName: (context) => SettingsScreen(
              isPhotographer:
                  Provider.of<ProfileP>(context).isVerifiedPhotographer(),
              isAbleToRequest: Provider.of<ProfileP>(context).ableToRequest,
              isLogedIn: Provider.of<Authentication>(context).isAuth),

          SignUpScreen.routeName: (context) => const SignUpScreen(),
          ForgotPassScreen.routeName: (context) => const ForgotPassScreen(),
          // ignore: equal_keys_in_map
          SettingsScreen.routeName: (context) => SettingsScreen(
              isPhotographer:
                  Provider.of<ProfileP>(context).isVerifiedPhotographer(),
              isAbleToRequest: Provider.of<ProfileP>(context).ableToRequest,
              isLogedIn: Provider.of<Authentication>(context).isAuth),

          ProfileScreen.routeName: (context) => ProfileScreen(),
          AccountScreen.routeName: (context) => const AccountScreen(),
          ContactUs.routeName: (context) => const ContactUs(),
          FeedBackScreen.routeName: (context) => const FeedBackScreen(),
          InviteScreen.routeName: (context) => const InviteScreen(),
          DashboardScreen.routeName: (context) => const DashboardScreen(),
          PackagesScreen.routeName: (context) => const PackagesScreen(),
          PhotoshootScreen.routeName: (context) => const PhotoshootScreen(),
          NotificationsScreen.routeName: (context) => NotificationsScreen(),
          ChangeCurrency.routeName: (context) => const ChangeCurrency(),
          ChangeUsername.routeName: (context) => const ChangeUsername(),
          ChangePassword.routeName: (context) => const ChangePassword(),
          ChangeEmail.routeName: (context) => const ChangeEmail(),
          PaymentsScreen.routeName: (context) => const PaymentsScreen(),
          RevenueScreen.routeName: (context) => const RevenueScreen(),
          StorageScreen.routeName: (context) => const StorageScreen(),
          DeleteAccount.routeName: (context) => const DeleteAccount(),
          PhotographerProfile.routeName: (context) => PhotographerProfile(
              id: ModalRoute.of(context)!.settings.arguments as int),
          SearcedScreen.routeName: (context) => SearcedScreen(
              ModalRoute.of(context)!.settings.arguments as String),
          ExploreScreen.routeName: (context) => const ExploreScreen(),
          CreatePkgWidget.routeName: (context) => const CreatePkgWidget(),
          BookMarkedUserScreen.routeName: (context) =>
              const BookMarkedUserScreen(),
          FoldersScreen.routeName: (context) => const FoldersScreen(),
          FilesScreen.routeName: (context) => FilesScreen(
                folderName:
                    ModalRoute.of(context)!.settings.arguments as String,
              ),
          ViewPictureScreen.routeName: (context) => ViewPictureScreen(
                url: ModalRoute.of(context)!.settings.arguments as String,
              ),
          PhotoshootDetailsScreen.routeName: (context) =>
              PhotoshootDetailsScreen(
                bookingId: ModalRoute.of(context)!.settings.arguments as int,
              ),
          BecomePhotographerScreen.routeName: (context) =>
              const BecomePhotographerScreen(),
          CalanderScreen.routeName: (context) => const CalanderScreen(),
          ChecklistScreen.routeName: (context) => const ChecklistScreen(),
        },
        builder: EasyLoading.init(),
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
