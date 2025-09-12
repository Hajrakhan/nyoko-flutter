import 'package:flutter/material.dart';
import 'package:nyoko/screens/settings/screens/account/account-app.dart';
import 'package:nyoko/screens/settings/screens/account/account-web.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return AccountScreenWeb();
      } else {
        return AccountScreenApp();
      }
    });
  }
}
