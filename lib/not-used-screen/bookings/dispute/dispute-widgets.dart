import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/custom-dialogue.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-controller.dart';

class DisputeReusedWidgets {
  Widget getText(
      {required String text,
      String? underlineText,
      required Widget icon,
      context,
      width,
      required bool isWeb}) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, top: 10),
      child: Row(
        mainAxisAlignment:
            isWeb ? MainAxisAlignment.center : MainAxisAlignment.start,
        crossAxisAlignment:
            isWeb ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(
            width: 10,
          ),
          RichText(
            text: TextSpan(
                text: text,
                style: AppStyles.smallBodySemiBold(
                    ColorConsts.kHeadingsAndLogosColor),
                children: [
                  if (underlineText != null)
                    TextSpan(
                        text: underlineText,
                        style: const TextStyle(
                            fontSize: 14,
                            color: ColorConsts.kHeadingsAndLogosColor,
                            fontWeight: FontWeight.w600,
                            fontFamily: kFontFamily,
                            decoration: TextDecoration.underline))
                ]),
          )
          // Text(text,
          //     maxLines: 2,
          //     style: AppStyles.smallBodySemiBold(
          //         ColorConsts.kHeadingsAndLogosColor)),
        ],
      ),
    );
  }

  disputeSubmitted(isWeb) {
    return Column(
      children: [
        Lottie.asset('assets/success.json', repeat: false),
        const SizedBox(
          height: 20,
        ),
        Container(
          padding: const EdgeInsets.only(top: 10, bottom: 5),
          child: const Text(
            "Dispute Submitted",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: kFontFamily,
            ),
          ),
        ),
        const Text(
          "Your dispute has been successfully submitted. We will review your case and get back to you shortly.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: ColorConsts.kBodyTextColor,
            fontFamily: kFontFamily,
          ),
        ),
        SizedBox(height: isWeb == true ? 10 : 40),
      ],
    );
  }

  bookingInDispute(bool isWeb) {
    DisputeController disputeController = Get.find();
    return Obx(
      () => disputeController.isLoading.value == true
          ? const Center(
              child: CircularProgressIndicator(
              color: ColorConsts.kBodyTextColor,
            ))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                headingAndBody('Reason for the dispute',
                    disputeController.bookingDsipute.value.reason, isWeb),
                headingAndBody('Status of dispute',
                    disputeController.bookingDsipute.value.status, isWeb),
                SizedBox(height: isWeb == true ? 20 : 40),
              ],
            ),
    );
  }

  Widget headingAndBody(String? t1, String? t2, bool isWeb) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text(t1!,
                style: WebStyles.h6Bold(
                    color: ColorConsts.kHeadingsAndLogosColor))),
        Text(t2!,
            style: isWeb == true
                ? WebStyles.h9(ColorConsts.kBodyTextColor, letterspacing: 0.5)
                : AppStyles.h10SemiBold(color: ColorConsts.kBodyTextColor)),
      ],
    );
  }

  alertBox(context, Widget widget) {
    double width = MediaQuery.of(context).size.width * 0.33;
    final yourScrollController = ScrollController();

    return showDialog(
        context: context,
        builder: (
          context,
        ) {
          return CustomDialog(
            widget: Padding(
                padding: const EdgeInsets.only(top: 40.0),
                child: RawScrollbar(
                    thumbColor: ColorConsts.kCardsColor,
                    radius: const Radius.circular(20),
                    thumbVisibility: true,
                    controller: yourScrollController,
                    thickness: 10,
                    trackVisibility: true,
                    child: SingleChildScrollView(
                        controller: yourScrollController,
                        child: Padding(
                            padding: EdgeInsets.only(left: 15, right: 15),
                            child: widget)))),
            width: width,
          );
        });
  }
}
