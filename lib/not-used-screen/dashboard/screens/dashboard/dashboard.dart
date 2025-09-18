import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/not-used-screen/dashboard/dashboard-controller.dart';
import 'package:nyoko/not-used-screen/dashboard/screens/dashboard/dashboard-web.dart';
import 'package:nyoko/not-used-screen/dashboard/screens/dashboard/dashbaord-app.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardController dashboardCOntroller = Get.put(DashboardController());
  PhotoshootController photoshootController = Get.put(PhotoshootController());

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        dashboardCOntroller.getDashboardData();
        photoshootController.getBookingsBe();
      }
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        dashboardCOntroller.getDashboardData();
        photoshootController.getBookingsBe();
      }
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return DashboardWebScreen();
      } else {
        return DashboardScreenApp();
      }
    });
  }
}
