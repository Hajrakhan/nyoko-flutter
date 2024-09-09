import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings-screen-web.dart';
import 'package:nyoko/homescreen/screens/web_home_screeb.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';

class SplashScreen extends StatefulWidget {
  SplashScreen({Key? key}) : super(key: key);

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

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: _checkLoginStatus(),
        builder: (context, AsyncSnapshot<int> snapshot) {
          if (snapshot.hasData) {
            if (snapshot.data == 1) {
              // FirebaseAnalytics.instance
              //     .setUserId(id: controller.userId.toString());

              return LayoutBuilder(builder: (context, constraints) {
                if (constraints.maxWidth > 600) {
                  if (ProfileController().isVerifiedPhotographer) {
                    // return BottomBarNew();
                    return HomeScreenWeb();
                    // PhotoshootController photoshootController = Get.find();
                    // photoshootController.getBookingsBe();

                    return PhotoshootScreenWeb();
                  } else {
                    return HomeScreenWeb();
                    // PhotoshootController photoshootController = Get.find();
                    // photoshootController.getBookingsBe();

                    return PhotoshootScreenWeb();
                  }
                } else {
                  if (ProfileController().isVerifiedPhotographer) {
                    return BottomBarNew();
                  } else {
                    return BottomBarNew();
                  }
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
                  body: Center(
                    child: Container(
                      decoration: const BoxDecoration(),
                    ),
                  ),
                );
              } else {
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
            });
          }
          return LoginScreen();
        });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }
}
