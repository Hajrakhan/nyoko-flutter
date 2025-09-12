import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-controller.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-widgets.dart';
import 'package:nyoko/screens/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/screens/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class Dispute extends StatelessWidget {
  Dispute({
    this.isWeb,
  });
  BookingDetailController controller = Get.find();
  final formKey = GlobalKey<FormState>();

  DisputeController disputeController = Get.put(DisputeController());
  int? bookingId;
  bool? isWeb;
  final FocusNode screenFocusNode = FocusNode();
  final validStatuses = {
    'Pending',
    'Confirmed',
    'Withdrawn',
    'Completed',
    'Delivered',
    'Cancelled',
    'Rejected',
    'Expired',
    'Discarded',
  };
  @override
  Widget build(BuildContext context) {
    double width = isWeb!
        ? MediaQuery.of(context).size.width * 0.3
        : MediaQuery.of(context).size.width;
    final bookingStatus = controller.selectedBooking!.value.bookingStatus!.name;
    final isPhotographer = AuthController().isVerifiedPhotographer;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (['Confirmed', 'Delivered', 'Cancelled'].contains(bookingStatus))
            Obx(() => InkWell(
                  onTap: () {
                    if (controller.dispute == true) {
                      disputeController.reset();
                      disputeController.getDisputeDetails(
                          context, controller.selectedBooking!.value.id);
                      if (isWeb == true) {
                        DisputeReusedWidgets().alertBox(context,
                            DisputeReusedWidgets().bookingInDispute(true));
                      } else {
                        bookingInDisputeBottomSheet(context, width);
                      }
                    } else {
                      disputeController.reset();
                      if (isWeb == true) {
                        DisputeReusedWidgets().alertBox(
                            context,
                            startADispute(context,
                                () => onDisputeSubmit(context, true), true));
                      } else {
                        startADisputeBottomSheet(context, width);
                      }
                    }
                  },
                  child: DisputeReusedWidgets().getText(
                      isWeb: isWeb!,
                      icon: const Icon(
                        Icons.help_center,
                        size: 20,
                        color: ColorConsts.kBodyTextColor,
                      ),
                      text: controller.selectedBooking!.value.dispute == true
                          ? 'This booking is in dispute'
                          : 'Trouble With Booking? ',
                      context: context,
                      width: width,
                      underlineText:
                          controller.selectedBooking!.value.dispute == true
                              ? null
                              : 'Start a Dispute'),
                )),
          if (validStatuses
              .contains(controller.selectedBooking!.value.bookingStatus!.name))
            InkWell(
              onTap: () {
                Get.delete<SettingController>();

                final currentPath = GoRouter.of(context)
                    .routerDelegate
                    .currentConfiguration
                    .fullPath
                    .replaceFirst(
                        ':id',
                        encodeBookingId(
                            controller.selectedBooking!.value.id.toString()));
                if (isWeb! == true) {
                  Navigator.of(context).pop();
                }
                GoRouter.of(context)
                    .go('$currentPath/${AppRoutes.feedbackScreen}');
              },
              child: DisputeReusedWidgets().getText(
                  isWeb: isWeb!,
                  icon: SvgPicture.asset(
                    AppIcons.feedbackIcon,
                    height: 20,
                    fit: BoxFit.fitWidth,
                    allowDrawingOutsideViewBox: true,
                  ),
                  text: "Got feedback? ",
                  underlineText: "Click here",
                  context: context,
                  width: width),
            )
        ]);
  }

  startADisputeBottomSheet(context, width) {
    return showModalBottomSheet(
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
          return StatefulBuilder(builder: (context, se) {
            return Container(
              decoration: const BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius: BorderRadius.all(
                  Radius.circular(20),
                ),
              ),
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 20,
                  right: 20),
              width: width,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Center(
                    child: Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.only(top: 7),
                      width: 40,
                      child:
                          const Divider(thickness: 5, color: ColorConsts.other),
                    ),
                  ),
                  const SizedBox(
                    height: 40,
                  ),
                  startADispute(
                      context, () => onDisputeSubmit(context, false), false)
                ],
              ),
            );
          });
        });
  }

  startADispute(context, Function onSubmit, bool? isWeb) {
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text("Why do you want to start a dispute?",
                  style: WebStyles.h6Bold(
                      color: ColorConsts.kHeadingsAndLogosColor))),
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
            key: formKey,
            child: inputField(
              context: context,
              title: 'Please provide details of your dispute here',
              controller: disputeController.detailsController,
              inputType: TextInputType.text,
              obscureText: false,
              maxLines: 5,
              validator: Validators.disputeValidation,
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
          SizedBox(height: 20),
          if (!isWeb!) AlignmentConstants().bottomPaddingConst(context)
        ]);
  }

  onDisputeSubmit(context, isWeb) async {
    if (formKey.currentState!.validate()) {
      bool? status = await disputeController.startDispute(
          context, controller.selectedBooking!.value.id);
      if (status == true) {
        Navigator.of(context).pop();
        controller.selectedBooking!.value.dispute = true;
        controller.selectedBooking!.refresh();
        if (isWeb) {
          DisputeReusedWidgets().alertBox(
              context, DisputeReusedWidgets().disputeSubmitted(isWeb));
        } else {
          return disputeSubmittedBottomSheet(context);
        }
      } else if (status == false) {
        Navigator.of(context).pop();

        showSnackBar(SystemErrorMessages.failedToCreateDispute, false, context);
      }
    }
  }

  disputeSubmittedBottomSheet(context) {
    return showModalBottomSheet(
        context: context,
        backgroundColor: ColorConsts.kCardsColor,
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
              padding: const EdgeInsets.symmetric(horizontal: 20),
              width: MediaQuery.of(context).size.width,
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.only(top: 7),
                      width: 40,
                      child:
                          const Divider(thickness: 5, color: ColorConsts.other),
                    ),
                    const SizedBox(
                      height: 40,
                    ),
                    DisputeReusedWidgets().disputeSubmitted(isWeb),
                    AlignmentConstants().bottomPaddingConst(context)
                  ]));
        });
  }

  bookingInDisputeBottomSheet(context, width) {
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
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20),
            width: width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Center(
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.only(top: 7, bottom: 10),
                    width: 40,
                    child:
                        const Divider(thickness: 5, color: ColorConsts.other),
                  ),
                ),
                DisputeReusedWidgets().bookingInDispute(false),
                AlignmentConstants().bottomPaddingConst(context)
              ],
            ),
          );
        });
  }
}

void showSnackBar(String text, bool success, BuildContext context,
    {bool info = false}) {
  Flushbar(
    message: text,
    backgroundColor: info == true
        ? ColorConsts.kCreateProposalButtonColor
        : success
            ? const Color.fromARGB(255, 52, 199, 89).withOpacity(0.70)
            : const Color.fromARGB(255, 255, 69, 58).withOpacity(0.70),
    margin: const EdgeInsets.all(10),
    borderRadius: BorderRadius.circular(8),
    duration: const Duration(seconds: 3),
    icon: success == false
        ? SvgPicture.asset(AppIcons.errorIcon)
        : SvgPicture.asset(
            AppIcons.successIcon,
          ),
    messageText: Text(
      text,
      style: const TextStyle(
          fontFamily: 'lato',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: ColorConsts.kHeadingsAndLogosColor),
    ),
    flushbarPosition: FlushbarPosition.TOP, // Show at the top
  ).show(context);
}
