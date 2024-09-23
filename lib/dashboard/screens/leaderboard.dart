import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/main.dart';
import '../dashboard-controller.dart';

class LeaderBoardScreen extends StatelessWidget {
  DashboardController dashboardController = Get.put(DashboardController());

  LeaderBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    dashboardController.getTop10();
    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            // Use a wider layout for larger screens
            return web(context);
          } else {
            // Use a narrower layout for smaller screens
            return app(context);
          }
        }));
  }

  Widget web(context) {
    return Scaffold(
      appBar: MyAppBar(),
      body: Obx(() => dashboardController.toptenLoading.value == true
          ? const SizedBox()
          : Container(
              margin: const EdgeInsets.only(top: 25),
              padding: const EdgeInsets.symmetric(
                  horizontal: AlignmentConstants.horizontalPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: widget(true),
                  ),
                ],
              ))),
    );
  }

  Widget app(context) {
    return Scaffold(
        appBar: AppBar(),
        body: SingleChildScrollView(
          child: Obx(() => dashboardController.toptenLoading.value == true
              ? const SizedBox()
              : widget(false)),
        ));
  }

  Widget widget(isWeb) {
    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
        padding: isWeb
            ? const EdgeInsets.symmetric(vertical: 20, horizontal: 20)
            : const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: isWeb
                  ? const EdgeInsets.only(bottom: 6)
                  : const EdgeInsets.only(right: 8, top: 8, bottom: 8),
              child: Row(
                children: [
                  heading('RANK', 1),
                  heading('NAME', 3),
                  heading('Photoshoots', 2),
                ],
              ),
            ),
            const SizedBox(height: 10),
            dashboardController.topTenModel.value.data!.isEmpty
                ? const Center(
                    child: SizedBox(
                      height: 100,
                      width: 100,
                      child: Text(
                        'No data',
                        style: TextStyle(
                          color: ColorConsts.kBodyTextColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount:
                        dashboardController.topTenModel.value!.data!.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8, right: 5),
                        padding: const EdgeInsets.only(top: 8, bottom: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                              AlignmentConstants.borderRadius),
                          color: index == 0
                              ? ColorConsts.kAcceptButtonColor.withOpacity(0.22)
                              : index == 1
                                  ? ColorConsts.kPendingButtonColor
                                      .withOpacity(0.22)
                                  : index == 2
                                      ? ColorConsts.kExtraColor
                                          .withOpacity(0.22)
                                      : Colors.transparent,
                          border: Border.all(
                            color: index == 0
                                ? ColorConsts.kAcceptButtonColor
                                : index == 1
                                    ? ColorConsts.kPendingButtonColor
                                    : index == 2
                                        ? ColorConsts.kExtraColor
                                        : ColorConsts.kBodyTextColor,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 1,
                              child: Text(
                                '${dashboardController.topTenModel.value.data![index].rank}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                '${dashboardController.topTenModel.value!.data![index].photographerFirstName!.trim()} ${dashboardController.topTenModel.value!.data![index].photographerLastName!.trim()}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: Text(
                                  '${dashboardController.topTenModel.value.data![index].completedBookings.toString()}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget heading(text, flex) {
    return Expanded(
      flex: flex,
      child: Text(text,
          textAlign: TextAlign.center,
          style: AppStyles.smallBodySemiBold(
            ColorConsts.kBodyTextColor,
          )),
    );
  }
}
