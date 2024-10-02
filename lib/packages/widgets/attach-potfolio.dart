import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/widgets/packages-photo-element.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';

attachPortfolio(context) {
  PortfolioController portfolioController = Get.find();
  PackagesController packagesController = Get.find();

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: ColorConsts.kBackgroundColor,
        insetPadding: const EdgeInsets.only(bottom: 69, left: 10, right: 10),
        child: StatefulBuilder(
          builder: (context, setState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              margin: const EdgeInsets.only(left: 10, right: 10),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 80),
                    child: GridView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemCount: portfolioController.portfolio.length,
                      padding: const EdgeInsets.only(top: 10),
                      gridDelegate: //auto increase the main axis count
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 170,
                        childAspectRatio: 1 / 0.8,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                      ),
                      itemBuilder: (context, index) {
                        return PackagesPortfolioElement(
                          index: index,
                          url: portfolioController.portfolio[index].file,
                          thumbnail:
                              portfolioController.portfolio[index].thumbnail ??
                                  '',
                          id: portfolioController.portfolio[index].id
                              .toString(),
                        );
                      },
                    ),
                  ),
                  // Positioned(
                  //   top: 75,
                  //   child: Container(
                  //       width: MediaQuery.of(context).size.width * 0.9,
                  //       height: 50,
                  //       alignment: Alignment.center,
                  //       decoration: BoxDecoration(
                  //         color: ColorConsts.kCardsColor,
                  //         borderRadius: BorderRadius.circular(
                  //             AlignmentConstants.borderRadius),
                  //       ),
                  //       child: InkWell(
                  //         onTap: () {},
                  //         child: const Row(
                  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //           children: [
                  //             Padding(
                  //               padding: EdgeInsets.only(left: 20),
                  //               child: Text(
                  //                 "Upload From Gallery",
                  //                 style: TextStyle(
                  //                   fontSize: 14,
                  //                   fontWeight: FontWeight.w400,
                  //                   color: ColorConsts.kHeadingsAndLogosColor,
                  //                 ),
                  //               ),
                  //             ),
                  //             Padding(
                  //                 padding: EdgeInsets.only(right: 20),
                  //                 child: Icon(
                  //                   Icons.open_in_new,
                  //                   color: ColorConsts.kHeadingsAndLogosColor,
                  //                 ))
                  //           ],
                  //         ),
                  //       )),
                  // ),

                  Positioned(
                      top: 15,
                      left: 5,
                      right: 5,
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                  onTap: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: Text(
                                    "Cancel",
                                    style: AppStyles.body(
                                        color: ColorConsts.kCancelButtonColor),
                                  )),
                              const Text("Select Images",
                                  style: TextStyle(
                                    fontFamily: kFontFamily,
                                    fontSize: 15,
                                    letterSpacing: -0.7,
                                    color: ColorConsts.kBodyTextColor,
                                    fontWeight: FontWeight.w700,
                                  )),
                              InkWell(
                                onTap: () {
                                  packagesController.portfolioIds.value = [];
                                  for (var element
                                      in portfolioController.portfolio) {
                                    if (element.isSelected == true) {
                                      packagesController.portfolioIds
                                          .add(element.id);
                                    }
                                  }

                                  Navigator.of(context).pop();
                                },
                                child: Text("Attach",
                                    style: AppStyles.body(
                                      color: ColorConsts.kAcceptButtonColor,
                                    )),
                              ),
                            ]),
                      )),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}
