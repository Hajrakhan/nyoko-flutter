import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/not-used-screen/dashboard/dashboard-controller.dart';
import 'package:nyoko/not-used-screen/dashboard/screens/rank/leader-board-widget.dart';

class LeaderboardAppScreen extends StatelessWidget {
  LeaderboardAppScreen({super.key});
  DashboardController dashboardController = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    dashboardController.getTop10();
    return Scaffold(
        appBar: AppBar(),
        body: SingleChildScrollView(
          child: Obx(() => dashboardController.toptenLoading.value == true
              ? const SizedBox()
              : LeaderboardWidget(isWeb: false)),
        ));
  }
}
