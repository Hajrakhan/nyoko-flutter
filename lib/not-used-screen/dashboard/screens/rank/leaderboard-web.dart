import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/not-used-screen/dashboard/dashboard-controller.dart';
import 'package:nyoko/not-used-screen/dashboard/screens/rank/leader-board-widget.dart';
import '../../../../Utils/navigation/web-app-bar.dart';

class LeaderboardScreenWeb extends StatelessWidget {
  LeaderboardScreenWeb({super.key});

  DashboardController dashboardController = Get.put(DashboardController());
  final yourScrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    dashboardController.getTop10();

    return Scaffold(
        appBar: MyAppBar(),
        body: Obx(
          () => dashboardController.toptenLoading.value == true
              ? const SizedBox()
              : RawScrollbar(
                  thumbColor: ColorConsts.kCardsColor,
                  radius: Radius.circular(20),
                  thumbVisibility: true,
                  controller: yourScrollController,
                  thickness: 10,
                  trackVisibility: true,
                  child: SingleChildScrollView(
                      controller: yourScrollController,
                      child: Container(
                          margin: const EdgeInsets.only(top: 25),
                          padding: const EdgeInsets.symmetric(
                              horizontal: AlignmentConstants.horizontalPadding),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: MediaQuery.of(context).size.width * 0.5,
                                child: LeaderboardWidget(
                                  isWeb: true,
                                ),
                              ),
                            ],
                          )))),
        ));
  }
}
