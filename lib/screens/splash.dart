import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  static const String routeName = 'splash';

  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  DateTime? currentBackPressTime;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    final isLogedIn = await Provider.of<Authentication>(context, listen: false)
        .tryAutoLogin();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigate(isLogedIn);
    });
  }

  void _navigate(bool? isLogedIn) async {
    if (mounted) {
      if (isLogedIn == true) {
        await GoRouter.of(context).replace('/bottombarnew/${0}');
        setState(() {});
      } else {
        await GoRouter.of(context).replace('/login');
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        DateTime now = DateTime.now();
        if (currentBackPressTime == null ||
            now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
          currentBackPressTime = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Press back again to exit'),
            ),
          );
          return false;
        }
        return true;
      },
      child: Scaffold(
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
      ),
    );
  }
}
