import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/photoshoot_detail_action_text.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card_web.dart';
import 'package:nyoko/splash/auth_controller.dart';
import '../../dispute/dispute-screen.dart';
// ignore: must_be_immutable
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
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
        body: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width,
            margin: EdgeInsets.symmetric(
              horizontal: AlignmentConstants.getHorizontalPaddingWeb(context),
            ),
            child: Obx(() => bookingDetailController.isLoading.value == true
                ? const SizedBox()
                : bookingDetailController.selectedBooking == null
                    ? notFound(context)
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BookingDetailWidgets.errorCard(),
                          space(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                  height: 150,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      WebReusedWidgets.headingWidget(
                                          "Booking Detail"),
                                      const SizedBox(
                                        height: 30,
                                      ),
                                      BookingDetailWidgets()
                                          .bookingDetailHeader(context),
                                    ],
                                  )),
                              bookingDetailController.profilePicture == ''
                                  ? defaultUserIcon(size: 90, square: true)
                                  : InkWell(
                                      onTap: () {
                                        String bookingId = encodeBookingId(
                                            bookingDetailController.bookingId
                                                .toString());
                                        final currentPath = GoRouter.of(context)
                                            .routerDelegate
                                            .currentConfiguration
                                            .fullPath
                                            .replaceFirst(':id', bookingId);
                                        GoRouter.of(context).go(
                                            '$currentPath/${AppRoutes.photographerProfileScreen}/${encodeBookingId(bookingDetailController.userId!.toString())}',
                                            extra: {"fromChat": true});
                                      },
                                      child: Container(
                                        height: 140,
                                        width: 140,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                              AlignmentConstants.borderRadius),
                                          child: CachedNetworkImage(
                                            imageUrl: bookingDetailController
                                                .profilePicture!,
                                            fit: BoxFit.cover,
                                            height: 140,
                                            width: 140,
                                          ),
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                          BookingDetailWidgets.dateTimeDurationCard(
                              context, true, MediaQuery.of(context).size.width),
                          space(),
                          BookingDetailWidgets.locationWidget(context, true),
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
                            bodyText: AuthController().isVerifiedPhotographer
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
                          BookingDetailWidgets.actionsWidget(
                              context: context, isWeb: true),
                          BookingDetailWidgets.reviewWidget()!,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 20, bottom: 40),
                                child: Dispute(isWeb: true),
                              ),
                            ],
                          )
                        ],
                      )),
          ),
        ));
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
              "This user’s account may have been deleted or disabled. Please contact support for further queries.",
              textAlign: TextAlign.center,
              style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
        ],
      ),
    );
  }

  AppBar getAppBar(BuildContext context) {
    BookingDetailController bookingDetailController = Get.find();
    return AppBar(
      title: const Text(''),
      backgroundColor: Colors.transparent,
      elevation: 0,
      actions: [
        if (bookingDetailController
                .selectedBooking?.value.bookingStatus!.name !=
            "Discarded")
          if (bookingDetailController.selectedBooking?.value.revisedForm !=
              null)
            Container(
              padding: const EdgeInsets.only(right: 20, top: 10, bottom: 10),
              child: InkWell(
                  onTap: () {
                    PhotoshootController photoshootController =
                        Get.put(PhotoshootController());

                    photoshootController.discardedBookings.value = [];
                    photoshootController.setDiscardedBookings(
                        bookingDetailController
                            .selectedBooking!.value.revisedForm);
                    final currentPath = GoRouter.of(context)
                        .routerDelegate
                        .currentConfiguration
                        .fullPath
                        .replaceFirst(
                            ':id', encodeBookingId(bookingId.toString()));
                    GoRouter.of(context)
                        .go('$currentPath/${AppRoutes.bookingsHistory}');
                  },
                  child: Container(
                      height: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: const Icon(
                        Icons.history,
                        size: 27,
                        color: ColorConsts.kHeadingsAndLogosColor,
                      ))),
            ),
      ],
      leading: Container(
        padding: const EdgeInsets.only(left: 10),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}

class BookingDetailWeb1 {
  static show({
    context,
  }) {
    return showDialog<void>(
        context: context,
        builder: (context) => CustomDialog(
              leftIcon: bookingHistoryWidget(context),
              width: MediaQuery.of(context).size.width * 0.45,
              widget: Obx(
                () => Column(
                  children: <Widget>[
                    BookingDetailWidgets.errorCard(),
                    BookingDetailWidgets()
                        .topCard(isWeb: true, context: context),
                    BookingDetailWidgets.dateTimeDurationCard(context, true,
                        MediaQuery.of(context).size.width * 0.45),
                    BookingDetailCommonWidgets.dividerLine(),
                    BookingDetailWidgets.locationWidget(context, true),
                    BookingDetailCommonWidgets.dividerLine(),
                    BookingDetailWidgets.description(true, context),
                    BookingDetailCommonWidgets.dividerLine(),
                    BookingDetailWidgets.paymentMethod(true, context),
                    BookingDetailCommonWidgets.dividerLine(),
                    BookingDetailWidgets.statusCard(),
                    BookingDetailWidgets.actionsWidget(
                        context: context, isWeb: true),
                    BookingDetailWidgets.reviewWidget()!,
                    Padding(
                      padding: const EdgeInsets.only(top: 20, bottom: 40),
                      child: Dispute(isWeb: true),
                    )
                  ],
                ),
              ),
            ));
  }

  static bookingHistoryWidget(context) {
    BookingDetailController bookingDetailController = Get.find();
    PhotoshootController photoshootController = Get.find();

    if (bookingDetailController.selectedBooking?.value.bookingStatus!.name !=
            "Discarded" &&
        bookingDetailController.selectedBooking?.value.revisedForm != null) {
      return InkWell(
          onTap: () {
            photoshootController.discardedBookings.value = [];
            photoshootController.setDiscardedBookings(
                bookingDetailController.selectedBooking!.value.revisedForm);
            GoRouter.of(context).go('/${AppRoutes.bookingsHistory}');
          },
          child: const Icon(
            Icons.history,
            size: 25,
            color: ColorConsts.kBodyTextColor,
          ));
    } else {
      return SizedBox();
    }
  }
}
