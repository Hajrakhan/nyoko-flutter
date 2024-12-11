import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:nyoko/Utils/bottombarnew1.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/dashboard/screens/dashboard/dashboard-web.dart';
import 'package:nyoko/homescreen/screens/home-screen-web.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'package:nyoko/Utils/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/random.dart' as js;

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
      if (AuthController().isVerifiedPhotographer) {
        GoRouter.of(context).go('/${AppRoutes.dashbaordScreen}');
      } else {
        GoRouter.of(context).go('/${AppRoutes.homeScreen}');
      }
      return 1;
    } else {
      Notifications.disconnect();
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
              return LayoutBuilder(builder: (context, constraints) {
                if (constraints.maxWidth > 600) {
                  if (AuthController().isVerifiedPhotographer) {
                    return DashboardWebScreen();
                  } else {
                    return HomeScreenWeb();
                  }
                } else {
                  return Scaffold(
                    resizeToAvoidBottomInset: false,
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
              });
            } else {
              return LoginScreen();
            }
          }
          if (snapshot.hasError) {
            return LoginScreen();
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return LayoutBuilder(builder: (context, constraints) {
              if (constraints.maxWidth > 600) {
                return Scaffold(
                  resizeToAvoidBottomInset: false,
                  body: Center(
                    child: Container(
                      decoration: const BoxDecoration(),
                    ),
                  ),
                );
              } else {
                return Scaffold(
                  resizeToAvoidBottomInset: false,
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
            });
          }
          return LoginScreen();
        });
  }

  @override
  void dispose() {
    super.dispose();
  }
}
