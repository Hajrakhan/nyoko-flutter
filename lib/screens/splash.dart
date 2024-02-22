import 'package:flutter/material.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/widgets/bottombarnew.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  static const String routeName = '/';

  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  DateTime? currentBackPressTime;

  @override
  void initState() {
    _checkLoginStatus();
    super.initState();
  }

  Future<int> _checkLoginStatus() async {
    final isLogedIn = await Provider.of<Authentication>(context, listen: false)
        .tryAutoLogin();
    if (isLogedIn) {
      Provider.of<ChatProvider>(context, listen: false).getChats();
      Provider.of<NotificationProvider>(context, listen: false)
          .getNotifications();
      return 1;
    } else {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: _checkLoginStatus(),
        builder: (context, AsyncSnapshot<int> snapshot) {
          if (snapshot.hasData) {
            if (snapshot.data == 1) {
              return BottomBarNew(
                selectedIndex: 0,
              );
            } else {
              return const LoginScreen();
            }
          }
          if (snapshot.hasError) {
            return const LoginScreen();
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/splash.gif'),
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                ),
              ),
            );
          }
          return const LoginScreen();
        });
  }
}
