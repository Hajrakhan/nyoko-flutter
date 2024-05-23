import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/account_settings/payment/widgets/income/withdrawcard.dart';
import 'package:nyoko/settings/profile/profile-controller.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class RevenueScreen extends StatelessWidget {
  const RevenueScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ProfileController profileController = Get.put(ProfileController());
    profileController.getTransactions();
    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Obx(() => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 20,
                  ),
                  ReusedWidgets.headingWidget(
                    'Revenue',
                  ),
                  profileController.isLoading.value == true
                      ? Shimmer.fromColors(
                          baseColor: Colors.black38,
                          highlightColor: Colors.grey[700]!,
                          child: Container(
                            width: MediaQuery.of(context).size.width,
                            margin: const EdgeInsets.only(top: 20),
                            // padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(15),
                              //kCardsColor border
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 200,
                                  height: 41,
                                  color: Colors.white,
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                Container(
                                  width: 200,
                                  height: 30,
                                  color: Colors.white,
                                ),
                                const SizedBox(
                                  height: 30,
                                ),
                                //full width rounded corner white button
                              ],
                            ),
                          ),
                        )
                      : withdrawCard(
                          '', context, profileController.getTotalAmount()),
                  const SizedBox(height: 22),
                  // table for transactions
                  Container(
                    padding: const EdgeInsets.only(
                        left: 10, right: 10, bottom: 20, top: 12),
                    decoration: BoxDecoration(
                      color: ColorConsts.kCardsColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: profileController.isLoading.value == true
                        ? ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 8,
                            itemBuilder: (context, index) {
                              return Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: ColorConsts.kCardsColor,
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  child: Shimmer.fromColors(
                                      baseColor: Colors.black38,
                                      highlightColor: Colors.grey[700]!,
                                      child: Container(
                                        width:
                                            MediaQuery.of(context).size.width,
                                        decoration: BoxDecoration(
                                          color: Colors.black,
                                          borderRadius:
                                              BorderRadius.circular(15),
                                          //kCardsColor border
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              width: 80,
                                              height: 30,
                                              color: Colors.black38,
                                            ),
                                          ],
                                        ),
                                      )));
                            })
                        : profileController.transactions.value.data!.isEmpty
                            ? Container(
                                height: 300,
                                width: MediaQuery.of(context).size.width,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    //No Transactions
                                    Text(
                                      'No Transactions',
                                      style: TextStyle(
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        fontFamily: kFontFamily,
                                      ),
                                    ),

                                    SizedBox(
                                      height: 10,
                                    ),

                                    //No Transactions
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: profileController
                                        .transactions.value.data!.length +
                                    1,
                                itemBuilder: (context, index) {
                                  if (index == 0) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                          bottom: 12, left: 9),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Expanded(
                                              flex: 3, child: heading('Date')),
                                          Expanded(
                                              flex: 3, child: heading('Time')),
                                          Expanded(
                                              flex: 3, child: heading('Mode')),
                                          Expanded(
                                              flex: 2,
                                              child: heading('Amount')),
                                        ],
                                      ),
                                    );
                                  }
                                  return Container(
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 5),
                                    padding: const EdgeInsets.only(
                                        top: 8, left: 9, bottom: 8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          AlignmentConstants.borderRadius),
                                      border: Border.all(
                                          color: ColorConsts.otherGrey),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: bodyText(
                                            dateConverterdMMMYY(
                                                profileController
                                                    .transactions
                                                    .value!
                                                    .data![index - 1]
                                                    .created!),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: bodyText(
                                            dateTimeConverterWhole(
                                              profileController
                                                  .transactions
                                                  .value
                                                  .data![index - 1]
                                                  .created!,
                                              timeOnly: true,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: bodyText(
                                            'Cash',
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: bodyText(
                                              profileController.transactions
                                                  .value.data![index - 1].amount
                                                  .toString(),
                                              isPrice: true),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),

                    //if we have no data
                  ),
                ],
              )),
        ),
      ),
    );
  }

  Widget heading(heading) => Text(
        heading,
        style: const TextStyle(
          color: ColorConsts.kBodyTextColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          fontFamily: kFontFamily,
        ),
      );

  Widget bodyText(heading, {bool? isPrice}) => Text(
        heading,
        style: TextStyle(
          color: ColorConsts.kHeadingsAndLogosColor,
          fontSize: 12,
          fontWeight: isPrice == true ? FontWeight.w600 : FontWeight.w400,
          fontFamily: kFontFamily,
        ),
      );
}
