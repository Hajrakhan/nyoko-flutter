import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/notifications/notification_controller.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/widgets/bottombarnew.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  DateTime? currentBackPressTime;
  AuthController controller = Get.put(AuthController());
  NotificationController notificationController =
      Get.put(NotificationController());
  @override
  void initState() {
    _checkLoginStatus();
    super.initState();
  }

  Future<int> _checkLoginStatus() async {
    bool? isloggedIn = await controller.tryAutoLogin();
    if (isloggedIn == true) {
      // Provider.of<ChatProvider>(context, listen: false).getChats();
      notificationController.fetchAllNotifications();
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
}
