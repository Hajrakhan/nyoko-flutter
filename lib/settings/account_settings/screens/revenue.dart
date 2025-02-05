import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/settings/account_settings/payment/widgets/income/withdrawcard.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:shimmer/shimmer.dart';

class RevenueScreen extends StatelessWidget {
  const RevenueScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: SingleChildScrollView(
        child: Container(
            padding: const EdgeInsets.only(
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding),
            child: Column(
              children: [
                const SizedBox(
                  height: 20,
                ),
                RevenueScreenWidget(isWeb: false),
              ],
            )),
      ),
    );
  }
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

class RevenueScreenWidget extends StatefulWidget {
  RevenueScreenWidget({super.key, required this.isWeb});
  bool isWeb;

  @override
  State<RevenueScreenWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<RevenueScreenWidget> {
  ProfileController profileController = Get.put(ProfileController());

  @override
  void initState() {
    profileController.getTransactions();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!widget.isWeb)
            ReusedWidgets.headingWidget(
              'Revenue',
            ),
          profileController.isLoading.value == true
              ? Shimmer.fromColors(
                  direction: ShimmerDirection.ltr,
                  baseColor: Colors.black38,
                  highlightColor: Colors.white38,
                  child: Container(
                    height: 140,
                    // width: 200,
                    decoration: BoxDecoration(
                      color: ColorConsts.kCardsColor,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(6),
                      ),
                      border: Border.all(
                        color: ColorConsts.kCardsColor,
                        width: 0,
                      ),
                    ),
                  ),
                )
              : withdrawCard(
                  profileController.transactions.value.currency,
                  context,
                  profileController.transactions.value.total!,
                  widget.isWeb),
          const SizedBox(height: 22),
          profileController.isLoading.value == true
              ? Shimmer.fromColors(
                  direction: ShimmerDirection.ltr,
                  baseColor: Colors.black38,
                  highlightColor: Colors.white38,
                  child: Container(
                    height: 340,
                    // width: 200,
                    decoration: BoxDecoration(
                      color: ColorConsts.kCardsColor,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(6),
                      ),
                      border: Border.all(
                        color: ColorConsts.kCardsColor,
                        width: 0,
                      ),
                    ),
                  ),
                )
              : Container(
                  padding: const EdgeInsets.only(
                      left: 10, right: 10, bottom: 20, top: 12),
                  decoration: BoxDecoration(
                    color: ColorConsts.kCardsColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: profileController.transactions.value.data!.isEmpty
                      ? Container(
                          height: 300,
                          width: MediaQuery.of(context).size.width,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              //No Transactions
                              Text(
                                'No Transactions',
                                style: TextStyle(
                                  color: ColorConsts.kHeadingsAndLogosColor,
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
                                padding:
                                    const EdgeInsets.only(bottom: 12, left: 9),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 3, child: heading('Date')),
                                    Expanded(flex: 3, child: heading('Time')),
                                    Expanded(flex: 3, child: heading('Mode')),
                                    Expanded(flex: 2, child: heading('Amount')),
                                  ],
                                ),
                              );
                            }
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              padding: const EdgeInsets.only(
                                  top: 8, left: 9, bottom: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                                border:
                                    Border.all(color: ColorConsts.otherGrey),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: bodyText(
                                      dateConverterdMMMYY(profileController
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
                                        profileController.transactions.value
                                            .data![index - 1].created!,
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
                                        profileController.transactions.value
                                            .data![index - 1].amount
                                            .toString(),
                                        isPrice: true),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
          AlignmentConstants().bottomPaddingConst(context)
        ],
      ),
    );
  }
}
