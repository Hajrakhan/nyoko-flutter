import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/app_routes_list.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-web.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/create-booking-web.dart';
import 'package:nyoko/bookings/create-booking/screens/revise-booking.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/notifications/widgets/message.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class BookingTile extends StatelessWidget {
  final bool isMe;
  int? index;
  int chatId;
  String? name;
  String type;
  int? bookingId;
  int? messageId;
  String? price;
  bool? isWeb;

  BookingModel? booking;
  BookingTile(
      {super.key,
      this.messageId,
      this.isWeb,
      this.price,
      this.index,
      required this.type,
      this.bookingId,
      this.name,
      required this.isMe,
      required this.chatId,
      this.booking});

  @override
  Widget build(BuildContext context) {
    MessagingController chatController = Get.find();

    return Obx(() {
      final messages = chatController.messagesPagingController.value.itemList;
      if (messages == null || index == null || index! >= messages.length) {
        return SizedBox();
      }

      final message = messages[index!];
      final userId = message.userId;
      final bookingModel = message.bookingModel;

      return Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isMe && userId?.profilePhoto != null)
              showProfileImage(userId!.profilePhoto!),
            const SizedBox(width: 10),
            InkWell(
              onTap: () {
                if (booking?.id != null) {
                  Get.delete<BookingDetailController>();
                  Get.delete<PhotovaultController>();
                  BookingDetailController bookingDetailController =
                      Get.put(BookingDetailController());
                  bookingDetailController.setSelectedBooking(booking!);
                  if (isWeb!) {
                    BookingDetailWeb.show(context: context);
                  } else {
                    GoRouter.of(context).push(
                        '/${AppRoutes.photoshootDetailScreen}/$bookingId');
                    // Navigator.of(context).push(MaterialPageRoute(
                    //     builder: (context) =>
                    //         ViewBookingDetailScreen(bookingId: bookingId!)));
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.only(
                  left: 15,
                  right: 15,
                ),
                width: isWeb!
                    ? MediaQuery.of(context).size.width * 0.23
                    : MediaQuery.of(context).size.width * 0.8,
                decoration: BoxDecoration(
                  color: ColorConsts.kCardsColor,
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bookingDetails(context),
                    if (bookingModel?.bookingStatus != null)
                      if (AuthController().isVerifiedPhotographer &&
                          !isMe &&
                          bookingModel!.bookingStatus!.name == "Pending")
                        requestARevision(context, isWeb),
                    if (!AuthController().isVerifiedPhotographer &&
                        !isMe &&
                        message.type != "revision_accepted" &&
                        message.type != "revision_rejected")
                      acceptAndCancel(context),
                    status(message)
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            if (isMe && userId?.profilePhoto != null)
              showProfileImage(userId!.profilePhoto!),
          ],
        ),
      );
    });
  }

  Widget requestARevision(context, isWeb) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          button2(
            fill: true,
            color: ColorConsts.kAcceptButtonColor,
            onPressed: () {
              CreateBookingController createBookingController =
                  Get.put(CreateBookingController());
              createBookingController.initialize(booking!);
              if (isWeb) {
                return CreateBookingWidgets().reviseBooking(
                    context: context, chatId: chatId, bookingModel: booking!);
              } else {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => ReviseBookingScreen(
                        bookingModel: booking!, chatId: chatId)));
              }
            },
            text: "Request a Revision",
          ),
        ],
      ),
    );
  }

  Widget acceptAndCancel(context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          button2(
              text: "Cancel",
              color: ColorConsts.kCancelButtonColor,
              onPressed: () {
                CreateBookingController createBookingController =
                    Get.put(CreateBookingController());
                createBookingController.cancelARevision(
                    messageId, context, index);
              }),
          const SizedBox(
            width: 10,
          ),
          button2(
              text: "Accept",
              color: ColorConsts.kAcceptButtonColor,
              onPressed: () {
                ///revise a photoshoot
                CreateBookingController createBookingController =
                    Get.put(CreateBookingController());
                createBookingController.acceptARevison(
                    messageId,
                    BookingModel(
                        startDate: booking!.startDate == null
                            ? null
                            : DateTime(
                                booking!.startDate!.year,
                                booking!.startDate!.month,
                                booking!.startDate!.day,
                                booking!.startDate!.hour),
                        endDate: booking!.endDate == null
                            ? null
                            : DateTime(
                                booking!.endDate!.year,
                                booking!.endDate!.month,
                                booking!.endDate!.day,
                                booking!.endDate!.hour),
                        bookingLocation: booking!.bookingLocation,
                        bookingItemInt: booking!.bookingItemInt,
                        price: booking!.price,
                        about: booking!.about,
                        lat: booking!.lat,
                        lng: booking!.lng,
                        booking_id: bookingId),
                    context,
                    index);
              }),
        ],
      ),
    );
  }

  Widget status(Message message) {
    return Column(
      children: [
        Row(
          children: [
            if (message.type == "revision_accepted")
              button2(
                  text: "Accepted",
                  color: ColorConsts.kAcceptButtonColor,
                  onPressed: () {}),
            if (message.type == "revision_rejected")
              button2(
                  text: "Cancelled",
                  color: ColorConsts.kCancelButtonColor,
                  onPressed: () {}),
          ],
        ),
        const SizedBox(
          height: 10,
        )
      ],
    );
  }

  Widget button2(
      {required String text, required Function() onPressed, color, fill}) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () async => onPressed(),
        style: ElevatedButton.styleFrom(
          backgroundColor: fill == false
              ? ColorConsts.kBackgroundColor
              : color.withOpacity(0.22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(7),
            side: BorderSide(
              color: color,
            ),
          ),
          padding: EdgeInsets.symmetric(vertical: isWeb! ? 10 : 0),
        ),
        child: Text(text,
            style: const TextStyle(
              fontFamily: kFontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            )),
      ),
    );
  }

  Widget button(text, color, onPressed) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.22),
        ),
        child: Center(
          child: Text(text,
              style: AppStyles.h10(color: ColorConsts.kHeadingsAndLogosColor)),
        ),
      ),
    );
  }

  Widget dateWidget(BookingModel? bookingModel) {
    if (bookingModel == null) return SizedBox();
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.calendar_today,
              color: ColorConsts.kBodyTextColor,
              size: 16,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 7, right: 10),
              child: Text(
                  '${bookingModel.startDate!.year}-${bookingModel.startDate!.month}-${bookingModel.startDate!.day}',
                  style: AppStyles.h10(
                    color: ColorConsts.kHeadingsAndLogosColor,
                  )),
            ),
          ],
        ),
        SizedBox(
          height: 12,
        ),
        Row(
          children: [
            const Icon(
              Icons.access_time,
              color: ColorConsts.kBodyTextColor,
              size: 16,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 7),
              child: Text(
                  '${CommonFunctions.formatTime(bookingModel.startDate!.hour, bookingModel.startDate!.minute)} - ${CommonFunctions.formatTime(bookingModel.endDate!.hour, bookingModel.endDate!.minute)}',
                  style: AppStyles.h10(
                    color: ColorConsts.kHeadingsAndLogosColor,
                  )),
            ),
          ],
        )
      ],
    );
  }

  Widget priceWidget(BookingModel? bookingModel, context) {
    if (bookingModel == null) return SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.attach_money,
              color: ColorConsts.kBodyTextColor,
              size: 16,
            ),
            FutureBuilder(
                future: ProfileController().getMyCurrency(),
                builder: (context, snapshot) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 7),
                    child: Text(
                        '${snapshot.data} ${AuthController().isVerifiedPhotographer ? bookingModel.photographerCurrencyPrice : bookingModel.userCurrencyPrice!}',
                        style: AppStyles.h10(
                            color: ColorConsts.kHeadingsAndLogosColor)),
                  );
                })
          ],
        ),
        const SizedBox(
          height: 12,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Icon(
              Icons.location_on,
              color: ColorConsts.kBodyTextColor,
              size: 16,
            ),
            Container(
                width: isWeb!
                    ? MediaQuery.of(context).size.width * 0.1
                    : MediaQuery.of(context).size.width * 0.36,
                padding: const EdgeInsets.only(left: 7, right: 10),
                child: Text(bookingModel!.bookingLocation!,
                    style: const TextStyle(
                      color: ColorConsts.kBodyTextColor,
                      overflow: TextOverflow.ellipsis,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.0,
                    )))
          ],
        ),
      ],
    );
  }

  Widget bookingMessage(context) {
    return Row(
      children: [
        const Icon(
          Icons.chat_bubble_outline,
          color: ColorConsts.kBodyTextColor,
          size: 16,
        ),
        Container(
          width: isWeb!
              ? MediaQuery.of(context).size.width * 0.15
              : MediaQuery.of(context).size.width * 0.65,
          padding: const EdgeInsets.only(left: 7, right: 10),
          child: Text(booking!.about!,
              maxLines: 5,
              overflow: TextOverflow.visible,
              style: AppStyles.h10(
                color: ColorConsts.kHeadingsAndLogosColor,
              )),
        ),
      ],
    );
  }

  Widget bookingDetails(context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    type == "booking"
                        ? AuthController().isVerifiedPhotographer == true
                            ? "Booking Request Recieved"
                            : "Booking Request Initiated"
                        : type == "booking_revision_request"
                            ? "Booking Revised"
                            : AuthController().isVerifiedPhotographer == true
                                ? 'Revision Request Sent'
                                : 'Revision Request Recieved',
                    style: AppStyles.smallBodyBold(
                        ColorConsts.kHeadingsAndLogosColor),
                  ),
                ),
              ),
              booking!.bookingStatus != null
                  ? BookingDetailCommonWidgets.statusWidget(
                      booking!.bookingStatus!.name)
                  : SizedBox()
            ],
          ),
          const Divider(
            color: ColorConsts.otherGrey,
            thickness: 0.3,
            height: 0,
            indent: 0,
          ),
          const SizedBox(
            height: 15,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              dateWidget(booking),
              priceWidget(booking, context),
            ],
          ),
          const SizedBox(
            height: 12,
          ),
          bookingMessage(context),
        ],
      ),
    );
  }
}
