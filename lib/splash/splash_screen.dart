import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/notification_controller.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/search/controller/home_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';

class SplashScreen extends StatefulWidget {
  SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  DateTime? currentBackPressTime;
  PhotoshootController photoshootController = Get.put(PhotoshootController());
  ChatControllerGetx chatControllerGetx = Get.put(ChatControllerGetx());

  AuthController controller = Get.put(AuthController());
  HomeController homeController = Get.put(HomeController());

  NotificationController notificationController =
      Get.put(NotificationController());

  late DashboardController dashboardController;
  Timer? timer;

  late BottombarController bottombarController;

  @override
  void initState() {
    super.initState();
  }

  Future<int> _checkLoginStatus() async {
    bool? isloggedIn = await controller.tryAutoLogin();

    if (isloggedIn == true) {
      bottombarController = Get.put(BottombarController());
      notificationController.getNotifications();
      photoshootController.getBookingsBe();
      chatControllerGetx.getChats();
      Notifications.initiateSocket();
      timer = Timer.periodic(const Duration(seconds: 120), (Timer t) {
        Notifications.checkSockets().then((value) {
          if (value != "pong") {
            Notifications.disconnect();
            Notifications.initiateSocket();
          }
        });
      });

      if (ProfileController().isVerifiedPhotographer) {
        dashboardController = Get.put(DashboardController());
        dashboardController.getDashboardData();
        photoshootController.getBookingsBe();
      } else {
        // homeController.pagingController1.value.refresh();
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
              FirebaseAnalytics.instance
                  .setUserId(id: controller.userId.toString());
              // bottombarController.onUpdated(0);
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
    // TODO: implement dispose
    timer?.cancel();
    super.dispose();
  }
}
