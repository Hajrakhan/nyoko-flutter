import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/bookings/dispute/dispute-controller.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';

class DisputeReusedWidgets {
  Widget getText({required String text, required Widget icon, context, width}) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(
            width: 10,
          ),
          SizedBox(
            width: width * 0.75,
            child: Text(text,
                maxLines: 2,
                style: AppStyles.smallBodySemiBold(
                    ColorConsts.kHeadingsAndLogosColor)),
          ),
        ],
      ),
    );
  }

  startADispute(context, Function onSubmit, bool? isWeb) {
    DisputeController disputeController = Get.find();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
          padding: const EdgeInsets.only(bottom: 5),
          child: Text("Why do you want to start a dispute?",
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor))),
      Text(
          "Your dispute is handled anonymously. If you're reporting an intellectual property infringement, your identity may be disclosed. For immediate danger, contact local emergency services—do not delay.",
          style: isWeb == true
              ? WebStyles.h9(ColorConsts.kBodyTextColor, letterspacing: 0.5)
              : AppStyles.h10(color: ColorConsts.kBodyTextColor)),
      const SizedBox(
        height: 15,
      ),
      disputeController.error.value != ""
          ? Container(
              padding: const EdgeInsets.only(bottom: 10),
              child: InfoWidget(
                content: disputeController.error.value,
                type: disputeController.isError.value == true
                    ? AppString.error
                    : AppString.success,
              ),
            )
          : const SizedBox.shrink(),
      Form(
        child: inputField(
          title: 'Please provide details of your dispute here',
          controller: disputeController.detailsController,
          inputType: TextInputType.text,
          obscureText: false,
          maxLines: 5,
          validator: Validators.detailValidation,
        ),
      ),
      const SizedBox(
        height: 20,
      ),
      SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: TextButton(
          onPressed: () => onSubmit(),
          style: ButtonStyle(
            backgroundColor:
                WidgetStateProperty.all(ColorConsts.kHeadingsAndLogosColor),
            shape: WidgetStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            padding: WidgetStateProperty.all(
              EdgeInsets.symmetric(
                  vertical: isWeb == true ? 20 : 10, horizontal: 25),
            ),
          ),
          child: const Text(
            'Submit',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
      SizedBox(height: isWeb == true ? 20 : 40),
    ]);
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
        SizedBox(height: isWeb == true ? 20 : 40),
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
    return showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
            backgroundColor: ColorConsts.kCardsColor,
            content: StatefulBuilder(builder: (context, setState) {
              return SizedBox(
                  width: width,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: 1,
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                WebReusedWidgets().backButton(context)
                              ],
                            ),
                            Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 0, vertical: 0),
                                child: widget)
                          ]);
                    },
                  ));
            })));
  }
}
