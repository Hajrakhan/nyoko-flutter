import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/splash/no_connection.dart';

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
    _navigateAfterDelay();
  }

  void _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 3));
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    bool result = await InternetConnectionChecker.instance.hasConnection;
    if (!result) {
      // Show no connection page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => NoInternetPage(
                onRetry: () => retryInternetConnection(context))),
      );
    } else {
      bool? isLoggedIn = await controller.tryAutoLogin();
      if (isLoggedIn == true) {
        print(AuthController().isVerifiedPhotographer);
        if (AuthController().isVerifiedPhotographer) {
          GoRouter.of(context).go('/${AppRoutes.dashbaordScreen}');
        } else {
          GoRouter.of(context).go('/${AppRoutes.homeScreen}');
        }
      } else {
        GoRouter.of(context).go('/${AppRoutes.loginScreen}');
        Notifications.disconnect();
      }
    }
  }

  void retryInternetConnection(BuildContext context) async {
    bool result = await InternetConnectionChecker.instance.hasConnection;
    if (result) {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (context) => const SplashScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreenView();
  }
}

class SplashScreenView extends StatelessWidget {
  const SplashScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return splashScreenWeb();
      } else {
        return splashScreen();
      }
    });
  }

  Widget splashScreen() {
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

  Widget splashScreenWeb() {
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
}
