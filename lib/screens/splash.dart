import 'package:flutter/material.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/widgets/bottombarnew.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  static const String routeName = '/splash';
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    if (mounted) {
      Provider.of<Authentication>(context, listen: false)
          .verifyToken()
          .then((value) => {
                if (value != 200)
                  {
                    Provider.of<Authentication>(context, listen: false)
                        .refreshToken()
                        .then((value) => {
                              if (value != 200)
                                {
                                  Provider.of<Authentication>(context,
                                          listen: false)
                                      .logout()
                                }
                              else
                                {
                                  Provider.of<Authentication>(context,
                                          listen: false)
                                      .logout()
                                }
                            })
                  }
              });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FutureBuilder(
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return FutureBuilder(
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      //redirect to home screen
                      return const Text('Home Screen');
                    } else {
                      return const CircularProgressIndicator(
                        color: Colors.green,
                      );
                    }
                  },
                  future: Provider.of<Authentication>(context, listen: false)
                      .refreshToken());
            } else {
              return const CircularProgressIndicator(
                color: Colors.blue,
              );
            }
          },
          future:
              Provider.of<Authentication>(context, listen: false).verifyToken(),
        ),
      ),
    );
  }
}
