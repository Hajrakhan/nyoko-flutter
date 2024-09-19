import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/main.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/splash/no_connection.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  AuthController controller = Get.find();
  InitializationController initializationController = Get.find();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await Future.delayed(
        const Duration(seconds: 2)); // Show splash for 2 seconds
    bool hasConnection = await _checkInternetConnection();
    if (hasConnection) {
      setState(() {
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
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

  Future<void> _retry() async {
    setState(() {
      isLoading = true;
    });
    initializationController.refreshApp();
    setState(() {
      isLoading = false;
    });
  }

  Future<bool> _checkInternetConnection() async {
    bool result = await InternetConnectionChecker().hasConnection;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? SplashScreenBody()
          : FutureBuilder(
              future: _checkInternetConnection(),
              builder: (context, AsyncSnapshot<bool> snapshot) {
                if (snapshot.hasData) {
                  if (snapshot.data == true) {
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
                        return SplashScreenBody();
                      },
                    );
                  } else {
                    return NoInternetPage(onRetry: _retry);
                  }
                }
                if (snapshot.hasError) {
                  return NoInternetPage(onRetry: _retry);
                }
                return SplashScreenBody();
              },
            ),
    );
  }

  // ignore: non_constant_identifier_names
  Widget SplashScreenBody() {
    return Container(
      height: Get.height,
      width: Get.width,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/splash.gif'),
          fit: BoxFit.fitWidth,
        ),
      ),
    );
  }
}
