import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/dispute/dispute-controller.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

class Dispute extends StatelessWidget {
  BookingDetailController controller = Get.find();
  DisputeController disputeController = Get.put(DisputeController());
  int? bookingId;
  @override
  Widget build(BuildContext context) {
    if (controller.selectedBooking!.value.bookingStatus!.name != 'Pending' &&
        controller.selectedBooking!.value.bookingStatus!.name != 'Cancelled' &&
        controller.selectedBooking!.value.bookingStatus!.name != 'Withdrawn') {
      return Obx(() => Container(
            padding: const EdgeInsets.all(5),
            child: controller.selectedBooking!.value.dispute == true
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.help_center,
                        size: 22,
                        color: ColorConsts.kBodyTextColor,
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      InkWell(
                        onTap: () {
                          disputeController.reset();
                          print('hi');
                          showModalBottomSheet(
                              // enableDrag: true,
                              // isDismissible: true,
                              isScrollControlled: true,
                              context: context,
                              backgroundColor: ColorConsts.kCardsColor,
                              constraints: const BoxConstraints(),
                              shape: const RoundedRectangleBorder(
                                // <-- SEE HERE
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                              ),
                              builder: (context) {
                                return Container(
                                  decoration: const BoxDecoration(
                                    color: ColorConsts.kCardsColor,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(20),
                                    ),
                                  ),
                                  padding: EdgeInsets.only(
                                      bottom: MediaQuery.of(context)
                                          .viewInsets
                                          .bottom,
                                      left: 20,
                                      right: 20),
                                  width: MediaQuery.of(context).size.width,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Center(
                                        child: Container(
                                          alignment: Alignment.center,
                                          padding: EdgeInsets.only(top: 7),
                                          width: 40,
                                          child: const Divider(
                                              thickness: 5,
                                              color: ColorConsts.other),
                                        ),
                                      ),
                                      Container(
                                          padding: const EdgeInsets.only(
                                              top: 20, bottom: 5),
                                          child: const Text(
                                            'Why do you want to start a dispute?',
                                            style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: kFontFamily),
                                          )),
                                      Text(
                                          "Your dispute is handled anonymously. If you're reporting an intellectual property infringement, your identity may be disclosed. For immediate danger, contact local emergency services—do not delay.",
                                          style: AppStyles.caption(
                                              color:
                                                  ColorConsts.kBodyTextColor)),
                                      const SizedBox(
                                        height: 15,
                                      ),
                                      disputeController.error.value != ""
                                          ? Container(
                                              padding: const EdgeInsets.only(
                                                  bottom: 10),
                                              child: InfoWidget(
                                                content: disputeController
                                                    .error.value,
                                                type: disputeController
                                                            .isError.value ==
                                                        true
                                                    ? AppString.error
                                                    : AppString.success,
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                      Form(
                                        child: SettingsReusedWidgets
                                            .inputFeildCommon(
                                                hintText:
                                                    'Please provide details of your dispute here',
                                                controller: disputeController
                                                    .detailsController,
                                                inputType: TextInputType.text,
                                                obscureText: false,
                                                maxLines: 5,
                                                validator:
                                                    Validators.detailValidation,
                                                borderColor:
                                                    ColorConsts.darkGrey),
                                      ),
                                      const SizedBox(
                                        height: 20,
                                      ),
                                      SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.9,
                                        child: TextButton(
                                          onPressed: () async {},
                                          style: ButtonStyle(
                                            backgroundColor:
                                                MaterialStateProperty.all(
                                                    ColorConsts
                                                        .kHeadingsAndLogosColor),
                                            shape: MaterialStateProperty.all<
                                                RoundedRectangleBorder>(
                                              RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(7),
                                              ),
                                            ),
                                            padding: MaterialStateProperty.all(
                                              const EdgeInsets.symmetric(
                                                  vertical: 10, horizontal: 25),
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
                                      const SizedBox(
                                        height: 40,
                                      ),
                                    ],
                                  ),
                                );
                              });
                        },
                        child: const Text(
                          'This booking is in dispute',
                          style: TextStyle(
                              color: ColorConsts.kTextColor,
                              fontSize: 15,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.help_center,
                        size: 22,
                        color: ColorConsts.kBodyTextColor,
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      InkWell(
                        onTap: () {
                          disputeController.reset();

                          showModalBottomSheet(
                              // enableDrag: true,
                              // isDismissible: true,
                              isScrollControlled: true,
                              context: context,
                              backgroundColor: ColorConsts.kCardsColor,
                              constraints: const BoxConstraints(),
                              shape: const RoundedRectangleBorder(
                                // <-- SEE HERE
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                              ),
                              builder: (context) {
                                return Container(
                                  decoration: const BoxDecoration(
                                    color: ColorConsts.kCardsColor,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(20),
                                    ),
                                  ),
                                  padding: EdgeInsets.only(
                                      bottom: MediaQuery.of(context)
                                          .viewInsets
                                          .bottom,
                                      left: 20,
                                      right: 20),
                                  width: MediaQuery.of(context).size.width,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Center(
                                        child: Container(
                                          alignment: Alignment.center,
                                          padding: EdgeInsets.only(top: 7),
                                          width: 40,
                                          child: const Divider(
                                              thickness: 5,
                                              color: ColorConsts.other),
                                        ),
                                      ),
                                      Container(
                                          padding: const EdgeInsets.only(
                                              top: 20, bottom: 5),
                                          child: const Text(
                                            'Why do you want to start a dispute?',
                                            style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: kFontFamily),
                                          )),
                                      Text(
                                          "Your dispute is handled anonymously. If you're reporting an intellectual property infringement, your identity may be disclosed. For immediate danger, contact local emergency services—do not delay.",
                                          style: AppStyles.caption(
                                              color:
                                                  ColorConsts.kBodyTextColor)),
                                      const SizedBox(
                                        height: 15,
                                      ),
                                      disputeController.error.value != ""
                                          ? Container(
                                              padding: const EdgeInsets.only(
                                                  bottom: 10),
                                              child: InfoWidget(
                                                content: disputeController
                                                    .error.value,
                                                type: disputeController
                                                            .isError.value ==
                                                        true
                                                    ? AppString.error
                                                    : AppString.success,
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                      Form(
                                        child: SettingsReusedWidgets
                                            .inputFeildCommon(
                                                hintText:
                                                    'Please provide details of your dispute here',
                                                controller: disputeController
                                                    .detailsController,
                                                inputType: TextInputType.text,
                                                obscureText: false,
                                                maxLines: 5,
                                                validator:
                                                    Validators.detailValidation,
                                                borderColor:
                                                    ColorConsts.darkGrey),
                                      ),
                                      const SizedBox(
                                        height: 20,
                                      ),
                                      SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.9,
                                        child: TextButton(
                                          onPressed: () async {
                                            bool? status =
                                                await disputeController
                                                    .startDispute(
                                                        context,
                                                        controller
                                                            .selectedBooking!
                                                            .value
                                                            .id);
                                            if (status == true) {
                                              Navigator.of(context).pop();
                                              controller.selectedBooking!.value
                                                  .dispute = true;
                                              controller.selectedBooking!
                                                  .refresh();
                                              return showModalBottomSheet(
                                                  context: context,
                                                  backgroundColor:
                                                      ColorConsts.kCardsColor,
                                                  shape:
                                                      const RoundedRectangleBorder(
                                                    // <-- SEE HERE
                                                    borderRadius:
                                                        BorderRadius.vertical(
                                                      top: Radius.circular(20),
                                                    ),
                                                  ),
                                                  builder: (context) {
                                                    return Container(
                                                      decoration:
                                                          const BoxDecoration(
                                                        color: ColorConsts
                                                            .kCardsColor,
                                                        borderRadius:
                                                            BorderRadius.all(
                                                          Radius.circular(20),
                                                        ),
                                                      ),
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 20),
                                                      width:
                                                          MediaQuery.of(context)
                                                              .size
                                                              .width,
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: <Widget>[
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    top: 7),
                                                            width: 40,
                                                            child: const Divider(
                                                                thickness: 5,
                                                                color:
                                                                    ColorConsts
                                                                        .other),
                                                          ),
                                                          const SizedBox(
                                                            height: 40,
                                                          ),
                                                          Lottie.asset(
                                                              'assets/success.json',
                                                              repeat: false),
                                                          const SizedBox(
                                                            height: 20,
                                                          ),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    top: 10,
                                                                    bottom: 5),
                                                            child: const Text(
                                                              "Dispute Submitted",
                                                              style: TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontFamily:
                                                                    kFontFamily,
                                                              ),
                                                            ),
                                                          ),
                                                          const Expanded(
                                                            child: Text(
                                                              "Your dispute has been successfully submitted. We will review your case and get back to you shortly.",
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                color: ColorConsts
                                                                    .kBodyTextColor,
                                                                fontFamily:
                                                                    kFontFamily,
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 40,
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  });
                                            } else if (status == false) {
                                              Navigator.of(context).pop();

                                              showSnackBar(
                                                  "You can't create a dispute on this booking. Try again later!",
                                                  false,
                                                  context);
                                            }
                                          },
                                          style: ButtonStyle(
                                            backgroundColor:
                                                MaterialStateProperty.all(
                                                    ColorConsts
                                                        .kHeadingsAndLogosColor),
                                            shape: MaterialStateProperty.all<
                                                RoundedRectangleBorder>(
                                              RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(7),
                                              ),
                                            ),
                                            padding: MaterialStateProperty.all(
                                              const EdgeInsets.symmetric(
                                                  vertical: 10, horizontal: 25),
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
                                      const SizedBox(
                                        height: 40,
                                      ),
                                    ],
                                  ),
                                );
                              });
                        },
                        child: const Text(
                          'Start a dispute',
                          style: TextStyle(
                              color: ColorConsts.kTextColor,
                              fontSize: 15,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
          ));
    } else {
      return SizedBox();
    }
  }

  showSnackBar(text, bool success, context) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          text,
          style: const TextStyle(
            fontFamily: 'lato',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color.fromARGB(255, 238, 238, 238),
          ),
        ),
        backgroundColor: success == true
            ? ColorConsts.kAcceptButtonColor
            : const Color.fromARGB(255, 255, 69, 58),
        dismissDirection: DismissDirection.up,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).size.height - 80,
            left: 10,
            right: 10),
      ));
}
