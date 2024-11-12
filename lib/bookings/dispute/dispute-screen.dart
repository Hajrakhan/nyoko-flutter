import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/dispute/dispute-controller.dart';
import 'package:nyoko/bookings/dispute/dispute-widgets.dart';
import 'package:nyoko/settings/screens/feedback.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';
import 'package:nyoko/settings/setting-controller.dart';

class Dispute extends StatelessWidget {
  Dispute({this.isWeb});
  BookingDetailController controller = Get.find();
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
    if (kIsWeb) {
      return KeyboardVisibilityBuilder(builder: (context, isKeyboardVisible) {
        if (!isKeyboardVisible) {
          // When the keyboard closes, request focus back on the screen
          FocusScope.of(context).requestFocus(screenFocusNode);
        }
        return disputeScreenWidget(context);
      });
    } else {
      return disputeScreenWidget(context);
    }
  }

  Widget disputeScreenWidget(context) {
    double width = isWeb!
        ? MediaQuery.of(context).size.width * 0.3
        : MediaQuery.of(context).size.width;
    final bookingStatus = controller.selectedBooking!.value.bookingStatus!.name;

    return Column(children: [
      if (['Confirmed', 'Delivered', 'Cancelled'].contains(bookingStatus))
        Obx(() => InkWell(
              onTap: () {
                if (controller.dispute == true) {
                  disputeController.reset();
                  disputeController.getDisputeDetails(
                      context, controller.selectedBooking!.value.id);
                  if (isWeb == true) {
                    DisputeReusedWidgets().alertBox(
                        context, DisputeReusedWidgets().bookingInDispute(true));
                  } else {
                    bookingInDisputeBottomSheet(context, width);
                  }
                } else {
                  disputeController.reset();
                  if (isWeb == true) {
                    DisputeReusedWidgets().alertBox(
                        context,
                        DisputeReusedWidgets().startADispute(context,
                            () => onDisputeSubmit(context, true), true));
                  } else {
                    startADisputeBottomSheet(context, width);
                  }
                }
              },
              child: DisputeReusedWidgets().getText(
                  icon: const Icon(
                    Icons.help_center,
                    size: 20,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  text: controller.selectedBooking!.value.dispute == true
                      ? 'This booking is in dispute'
                      : 'Trouble With Booking? Start a Dispute',
                  context: context,
                  width: width),
            )),
      if (validStatuses
          .contains(controller.selectedBooking!.value.bookingStatus!.name))
        InkWell(
          onTap: () {
            if (isWeb! == true) {
              Navigator.of(context).pop();

              GoRouter.of(context).replace('/${AppRoutes.feedbackScreen}');
            } else {
              PersistentNavBarNavigator.pushNewScreen(context,
                  screen: FeedBackScreen());
            }
          },
          child: DisputeReusedWidgets().getText(
              icon: SvgPicture.asset(
                AppIcons.feedbackIcon,
                height: 20,
                fit: BoxFit.fitWidth,
                allowDrawingOutsideViewBox: true,
              ),
              text: "Got feedback? Click here",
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
                DisputeReusedWidgets().startADispute(
                    context, () => onDisputeSubmit(context, false), false)
              ],
            ),
          );
        });
  }

  onDisputeSubmit(context, isWeb) async {
    bool? status = await disputeController.startDispute(
        context, controller.selectedBooking!.value.id);
    if (status == true) {
      Navigator.of(context).pop();
      controller.selectedBooking!.value.dispute = true;
      controller.selectedBooking!.refresh();
      if (isWeb) {
        DisputeReusedWidgets()
            .alertBox(context, DisputeReusedWidgets().disputeSubmitted(isWeb));
      } else {
        return disputeSubmittedBottomSheet(context);
      }
    } else if (status == false) {
      Navigator.of(context).pop();

      showSnackBar(
          "You can't create a dispute on this booking. Try again later",
          false,
          context);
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
                    DisputeReusedWidgets().disputeSubmitted(isWeb)
                  ]));
        });
  }

  bookingInDisputeBottomSheet(context, width) {
    return showModalBottomSheet(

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
                DisputeReusedWidgets().bookingInDispute(false)
              ],
            ),
          );
        });
  }
}

void showSnackBar(String text, bool success, BuildContext context) {
  Flushbar(
    message: text,
    backgroundColor: success
        ? const Color.fromARGB(255, 52, 199, 89).withOpacity(0.70)
        : const Color.fromARGB(255, 255, 69, 58).withOpacity(0.70),
    margin: const EdgeInsets.all(10),
    borderRadius: BorderRadius.circular(8),
    duration: const Duration(seconds: 3),
    messageText: Text(
      text,
      style: const TextStyle(
        fontFamily: 'lato',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color.fromARGB(255, 238, 238, 238),
      ),
    ),
    flushbarPosition: FlushbarPosition.TOP, // Show at the top
  ).show(context);
}
