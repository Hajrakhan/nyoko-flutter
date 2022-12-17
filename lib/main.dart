import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/common_p.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/forget_pass.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/common/contact_us.dart';
import 'package:nyoko/screens/common/feedback.dart';
import 'package:nyoko/screens/common/invite.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/consts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/settings/account.dart';
import 'package:nyoko/screens/settings/settings.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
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
        home: storage.getItem('data_verified') != null &&
                storage.getItem('role') != 'photographer'
            ? const HomeScreen()
            : const DashboardScreen(),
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
