import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/photoshoot_detail_action_text.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/action_widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card_web.dart';
import 'package:nyoko/splash/auth_controller.dart';
import '../../dispute/dispute-screen.dart';
import 'package:flutter/foundation.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import '../../../../Utils/consts/alignment_consts.dart';

class BookingDetailWeb extends StatelessWidget {
  final int bookingId;
  final BookingModel? bookingModel;

  BookingDetailWeb({super.key, required this.bookingId, this.bookingModel});

  @override
  Widget build(BuildContext context) {
    BookingDetailController bookingDetailController = Get.find();

    return Scaffold(
        resizeToAvoidBottomInset: kIsWeb ? false : true,
        appBar: MyAppBar(),
        body: RawScrollbar(
            thumbColor: ColorConsts.kCardsColor,
            radius: Radius.circular(20),
            thumbVisibility: true,
            controller: bookingDetailController.yourScrollController,
            thickness: 10,
            trackVisibility: true,
            child: SingleChildScrollView(
              controller: bookingDetailController.yourScrollController,
              child: Container(
                width: MediaQuery.of(context).size.width,
                margin: EdgeInsets.symmetric(
                  horizontal:
                      AlignmentConstants.getHorizontalPaddingWeb(context),
                ),
                child: Obx(() => bookingDetailController.isLoading.value == true
                    ? const SizedBox()
                    : bookingDetailController.selectedBooking == null
                        ? notFound(context)
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  WebReusedWidgets.headingWidget(
                                      "Booking Details"),
                                  if (bookingDetailController.selectedBooking
                                          ?.value.bookingStatus!.name !=
                                      "Discarded")
                                    if (bookingDetailController.selectedBooking
                                            ?.value.revisedForm !=
                                        null)
                                      InkWell(
                                        onTap: () {
                                          PhotoshootController
                                              photoshootController =
                                              Get.put(PhotoshootController());

                                          photoshootController
                                              .discardedBookings.value = [];
                                          photoshootController
                                              .setDiscardedBookings(
                                                  bookingDetailController
                                                      .selectedBooking!
                                                      .value
                                                      .revisedForm);
                                          final currentPath = GoRouter.of(
                                                  context)
                                              .routerDelegate
                                              .currentConfiguration
                                              .fullPath
                                              .replaceFirst(
                                                  ':id',
                                                  encodeBookingId(
                                                      bookingId.toString()));

                                          GoRouter.of(context).go(
                                              '$currentPath/${AppRoutes.bookingsHistory}');
                                        },
                                        child: Container(
                                            padding: const EdgeInsets.only(
                                                right: 20, top: 10, bottom: 10),
                                            child: Container(
                                                height: 20,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 5),
                                                child: const Icon(
                                                  Icons.history,
                                                  size: 35,
                                                  color: ColorConsts
                                                      .kHeadingsAndLogosColor,
                                                ))),
                                      ),
                                ],
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Center(
                                child: Container(
                                  alignment: Alignment.center,
                                  width:
                                      MediaQuery.of(context).size.width * 0.28,
                                  child: BookingDetailWidgets.errorCard(),
                                ),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  bookingDetailController.profilePicture == ''
                                      ? defaultUserIcon(size: 90, square: true)
                                      : InkWell(
                                          onTap: () => BookingDetailWidgets()
                                              .openPhotogrpapherProfile(
                                                  bookingDetailController
                                                      .userId!
                                                      .toString(),
                                                  context,
                                                  photoshootdetailId:
                                                      bookingDetailController
                                                          .selectedBooking!
                                                          .value
                                                          .id!),
                                          child: Container(
                                            height: 130,
                                            width: 130,
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AlignmentConstants
                                                          .borderRadius),
                                              child: CachedNetworkImage(
                                                imageUrl:
                                                    bookingDetailController
                                                        .profilePicture!,
                                                fit: BoxFit.cover,
                                                height: 130,
                                                width: 130,
                                              ),
                                            ),
                                          ),
                                        ),
                                  SizedBox(
                                    width: 20,
                                  ),
                                  BookingDetailWidgets()
                                      .bookingDetailHeader(context),
                                ],
                              ),
                              space(),
                              BookingDetailWidgets.dateTimeDurationCard(context,
                                  true, MediaQuery.of(context).size.width),
                              space(),
                              BookingDetailWidgets.locationWidget(
                                  context, true),
                              space(),
                              BookingDetailWidgets.description(true, context),
                              space(),
                              BookingDetailWidgets.paymentMethod(true, context),
                              space(),
                              BookingDetailCommonWidgets.headingAndText(
                                isWeb: true,
                                heading: 'BOOKING STATUS',
                                context: context,
                                icon: null,
                                bodyText: AuthController()
                                        .isVerifiedPhotographer
                                    ? '${statusGuidesPhotographer.firstWhere((element) => element['status'] == bookingDetailController.selectedBooking!.value.bookingStatus?.name)['description']}'
                                    : '${statusGuidesUser.firstWhere((element) => element['status'] == bookingDetailController.selectedBooking!.value.bookingStatus?.name)['description']}',
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                width: 180,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: ColorConsts.kCardsColor,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      statusWidget(bookingDetailController
                                          .selectedBooking!
                                          .value
                                          .bookingStatus!
                                          .name),
                                    ]),
                              ),
                              space(),
                              bookingDetailController.dispute == true
                                  ? const SizedBox.shrink()
                                  : ActionButtons().show(context, true),
                              BookingDetailWidgets.reviewWidget()!,
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 40),
                                    child: Dispute(
                                      isWeb: true,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 80,
                              )
                            ],
                          )),
              ),
            )));
  }

  space() => const SizedBox(
        height: 35,
      );

  Widget notFound(context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(
            height: 20,
          ),
          Text("Booking Not Found",
              style: AppStyles.bodySemiBold(
                color: ColorConsts.kHeadingsAndLogosColor,
              )),
          const SizedBox(
            height: 10,
          ),
          Text(
              "This booking may have been deleted or cancelled. Please contact support for further queries.",
              textAlign: TextAlign.center,
              style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
        ],
      ),
    );
  }
}
