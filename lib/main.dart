import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/common_p.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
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
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:nyoko/screens/bookings/search.dart';
import 'package:nyoko/screens/common/contact_us.dart';
import 'package:nyoko/screens/common/feedback.dart';
import 'package:nyoko/screens/common/invite.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/consts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:nyoko/screens/chat/chats.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/settings/account.dart';
import 'package:nyoko/screens/settings/settings.dart';
import 'package:nyoko/screens/splash.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:workmanager/workmanager.dart';

// Mandatory if the App is obfuscated or using Flutter 3.1+
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    print(
        "Native called background task: $task"); //simpleTask will be emitted here.
    final channel = WebSocketWrapper.connect('/ws/notifications/');

    return Future.value(true);
  });
}

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  flutterLocalNotificationsPlugin.initialize(
    // ignore: prefer_const_constructors
    InitializationSettings(
      // ignore: prefer_const_constructors
      android: AndroidInitializationSettings('app_icon'),
    ),
  );
  Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: true,
  );
  Workmanager().registerPeriodicTask(
    "1",
    "simpleTask",
    frequency: Duration(minutes: 15),
    initialDelay: Duration(seconds: 10),
    constraints: Constraints(
      networkType: NetworkType.connected,
    ),
  );

  tz.initializeTimeZones();
  await dotenv.load(fileName: '.env');
  runApp(RestartWidget(child: MyApp()));
}

class MyApp extends StatelessWidget {
  MyApp({super.key});
  LocalStorage storage = LocalStorage('nyoko');
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => Authentication()),
        ChangeNotifierProvider(create: (_) => ProfileP()),
        ChangeNotifierProvider(create: (_) => Portfolio_P()),
        ChangeNotifierProvider(create: (_) => Common_P()),
        ChangeNotifierProvider(create: (_) => BookingP()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => SearchP()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'NYOKO',
        theme: ThemeData(
          primaryColor: kPrimaryColor,
          scaffoldBackgroundColor: kBackgroundColor,
          textTheme: Theme.of(context).textTheme.apply(bodyColor: kTextColor),
          appBarTheme: AppBarTheme(
            color: kBackgroundColor,
            elevation: 0,
            iconTheme: const IconThemeData(color: kTextColor),
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            toolbarTextStyle: Theme.of(context)
                .textTheme
                .apply(bodyColor: kTextColor)
                .copyWith(
                    headline6: Theme.of(context)
                        .textTheme
                        .headline6!
                        .copyWith(color: kTextColor))
                .bodyText2,
            titleTextStyle: Theme.of(context)
                .textTheme
                .apply(bodyColor: kTextColor)
                .copyWith(
                    headline6: Theme.of(context)
                        .textTheme
                        .headline6!
                        .copyWith(color: kTextColor))
                .headline6,
          ),
        ),
        home: FutureBuilder(
          future: storage.ready,
          builder: (context, snapshot) {
            if (snapshot.data == null) {
              return const Scaffold(
                body: Center(child: SplashScreen()),
              );
            } else {
              if (storage.getItem('token') == null) {
                return const LoginScreen();
              } else {
                return const HomeScreen();
              }
            }
          },
        ),
        onGenerateRoute: (settings) {
          if (settings.name == SearcedScreen.routeName) {
            return PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  SearcedScreen(
                settings.arguments as String,
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return //slide side
                    SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                );
              },
              transitionDuration: Duration(milliseconds: 500),
            );
          }
        },
        routes: {
          HomeScreen.routeName: (context) => const HomeScreen(),
          LoginScreen.routeName: (context) => const LoginScreen(),
          SettingsScreen.routeName: (context) => const SettingsScreen(),
          SignUpScreen.routeName: (context) => const SignUpScreen(),
          ForgotPassScreen.routeName: (context) => const ForgotPassScreen(),
          SettingsScreen.routeName: (context) => const SettingsScreen(),
          ProfileScreen.routeName: (context) => ProfileScreen(),
          AccountScreen.routeName: (context) => const AccountScreen(),
          ContactUs.routeName: (context) => const ContactUs(),
          FeedBackScreen.routeName: (context) => const FeedBackScreen(),
          InviteScreen.routeName: (context) => const InviteScreen(),
          DashboardScreen.routeName: (context) => const DashboardScreen(),
          PackagesScreen.routeName: (context) => const PackagesScreen(),
          PhotoshootScreen.routeName: (context) => const PhotoshootScreen(),
          NotificationsScreen.routeName: (context) =>
              const NotificationsScreen(),
          ChangeCurrency.routeName: (context) => const ChangeCurrency(),
          ChangeUsername.routeName: (context) => const ChangeUsername(),
          ChangePassword.routeName: (context) => const ChangePassword(),
          ChangeEmail.routeName: (context) => const ChangeEmail(),
          PaymentsScreen.routeName: (context) => const PaymentsScreen(),
          RevenueScreen.routeName: (context) => const RevenueScreen(),
          StorageScreen.routeName: (context) => const StorageScreen(),
          DeleteAccount.routeName: (context) => const DeleteAccount(),
          PhotographerProfile.routeName: (context) =>
              const PhotographerProfile(),
          SearcedScreen.routeName: (context) => SearcedScreen(
              ModalRoute.of(context)!.settings.arguments as String),
        },
      ),
    );
  }
}

class NoAnimationMaterialPageRoute<T> extends MaterialPageRoute<T> {
  NoAnimationMaterialPageRoute({
    required WidgetBuilder builder,
    RouteSettings? settings,
    bool maintainState = true,
    bool fullscreenDialog = false,
  }) : super(
            builder: builder,
            maintainState: maintainState,
            settings: settings,
            fullscreenDialog: fullscreenDialog);

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    return child;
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
