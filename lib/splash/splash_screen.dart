import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  AuthController controller = Get.find();

  @override
  void initState() {
    super.initState();
  }

  Future<int> _checkLoginStatus() async {
    bool? isloggedIn = await controller.tryAutoLogin();

    if (isloggedIn == true) {
      return 1;
    } else {
      Notifications.disconnect();
      return 0;
    }
  }

  Future<bool> _checkInternetConnection() async {
    bool result = await InternetConnectionChecker().hasConnection;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: _checkLoginStatus(),
        builder: (context, AsyncSnapshot<int> snapshot) {
          if (snapshot.hasData) {
            if (snapshot.data == 1) {
              FirebaseAnalytics.instance
                  .setUserId(id: controller.userId.toString());

              return BottomBarNew(
                selectedIndex: 0,
              );
            } else {
              return LoginScreen();
            }
          }
          if (snapshot.hasError) {
            return LoginScreen();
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
          return LoginScreen();
        });
  }

  @override
  void dispose() {
    super.dispose();
  }
}
