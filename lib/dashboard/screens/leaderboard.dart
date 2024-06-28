import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import '../dashboard-controller.dart';

class LeaderBoardScreen extends StatelessWidget {
  LeaderBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    DashboardController dashboardController = Get.put(DashboardController());

    dashboardController.getTop10();
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Obx(() => dashboardController.toptenLoading.value == true
            ? const SizedBox()
            : Container(
                margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ColorConsts.kCardsColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(right: 8, top: 8, bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: Text(
                              'RANK',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              'NAME',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Photoshoots',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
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
                            itemCount: dashboardController
                                .topTenModel.value!.data!.length,
                            itemBuilder: (context, index) {
                              return Container(
                                margin:
                                    const EdgeInsets.only(bottom: 8, right: 5),
                                padding:
                                    const EdgeInsets.only(top: 8, bottom: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                  color: index == 0
                                      ? ColorConsts.kAcceptButtonColor
                                          .withOpacity(0.22)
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
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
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
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(right: 10),
                                        child: Text(
                                          '${dashboardController.topTenModel.value.data![index].completedBookings.toString()}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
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
              )),
      ),
    );
  }
}
