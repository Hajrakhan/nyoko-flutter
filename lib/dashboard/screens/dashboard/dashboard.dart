import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/dashboard/screens/dashboard/dashboard-web.dart';
import 'package:nyoko/dashboard/screens/dashboard/dashbaord-app.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    DashboardController dashboardCOntroller = Get.put(DashboardController());
    PhotoshootController photoshootController = Get.put(PhotoshootController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        print("hey");
        dashboardCOntroller.getDashboardData();
        photoshootController.getBookingsBe();
      }
    });

    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return DashboardWebScreen();
      } else {
        return DashboardScreenApp();
      }
    });
  }
}
