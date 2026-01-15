import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/backend/notifications.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:qap/splash/no_connection.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  AuthController controller = Get.find();
  late Stopwatch _stopwatch;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    print('⏱ Splash started');
    _navigateAfterDelay();
  }

  void _navigateAfterDelay() async {
    print(
        '⏱ navigateAfterDelay called at ${_stopwatch.elapsedMilliseconds} ms');
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    print('🌐 Checking internet... ${_stopwatch.elapsedMilliseconds} ms');

    // Use a shorter timeout (2 seconds) instead of default 5 seconds
    final checker = InternetConnectionChecker.createInstance(
      checkTimeout: const Duration(seconds: 2),
    );
    bool result = await checker.hasConnection;

    print(
        '🌐 Internet result: $result at ${_stopwatch.elapsedMilliseconds} ms');

    if (!result) {
      print(
          '❌ No internet – navigating to NoInternetPage at ${_stopwatch.elapsedMilliseconds} ms');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NoInternetPage(
            onRetry: () => retryInternetConnection(context),
          ),
        ),
      );
    } else {
      print('🔐 Trying auto login... ${_stopwatch.elapsedMilliseconds} ms');

      bool? isLoggedIn = await controller.tryAutoLogin();

      print(
          '🔐 Auto login result: $isLoggedIn at ${_stopwatch.elapsedMilliseconds} ms');

      if (isLoggedIn == true) {
        print('➡️ Going to Home at ${_stopwatch.elapsedMilliseconds} ms');
        GoRouter.of(context).go('/${AppRoutes.homeScreen}');
      } else {
        print(
            '➡️ Not logged in, still going Home at ${_stopwatch.elapsedMilliseconds} ms');
        GoRouter.of(context).go('/${AppRoutes.homeScreen}');
        Notifications.disconnect();
      }
    }

    _stopwatch.stop();
    print('⏹ Splash finished at ${_stopwatch.elapsedMilliseconds} ms');
  }

  void retryInternetConnection(BuildContext context) async {
    final checker = InternetConnectionChecker.createInstance(
      checkTimeout: const Duration(seconds: 2),
    );
    bool result = await checker.hasConnection;
    if (result) {
      Navigator.push(context,
          MaterialPageRoute(builder: (context) => const SplashScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return splashScreenWeb(context);
      } else {
        return splashScreen();
      }
    });
  }

  Widget splashScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: false,
      body: Center(
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/icons/qap_splash_screen.gif'),
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ),
    );
  }

  Widget splashScreenWeb(context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        body: Center(
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.3,
            child: const Image(
              fit: BoxFit.fill,
              image: AssetImage('assets/icons/qap_splash_screen.gif'),
            ),
          ),
        ));
  }
}
