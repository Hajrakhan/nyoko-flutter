import 'package:flutter/material.dart';
import 'package:nyoko/admin/screens/home-screen-web.dart';
import 'package:nyoko/admin/screens/aproval-request-app.dart';

class AdminHomeScreen extends StatefulWidget {
  AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<AdminHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return AdmingHomeWebScreen();
      } else {
        return AdmingHomeAppScreen();
      }
    });
  }
}
