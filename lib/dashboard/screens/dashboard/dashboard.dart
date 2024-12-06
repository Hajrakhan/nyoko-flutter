import 'package:flutter/material.dart';
import 'package:nyoko/dashboard/screens/dashboard/dashboard-web.dart';
import 'package:nyoko/dashboard/screens/dashboard/dashbaord-app.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    print("dashboard");
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return DashboardWebScreen();
      } else {
        return DashboardScreenApp();
      }
    });
  }
}
