import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class SplashScreen extends StatefulWidget {
  static const String routeName = 'splash';

  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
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

  void _navigate(bool? isLogedIn) {
    if (mounted) {
      if (isLogedIn == true) {
        GoRouter.of(context).replace('/bottombarnew');
      } else {
        GoRouter.of(context).replace('/login');
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.black.withOpacity(0.5),
          child: const Text(
            'NYOKO',
            style: TextStyle(
              fontSize: 70,
              fontFamily: 'Pacifico',
              fontWeight: FontWeight.w800,
              shadows: [
                Shadow(
                  color: Colors.black,
                  offset: Offset(0, 0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
