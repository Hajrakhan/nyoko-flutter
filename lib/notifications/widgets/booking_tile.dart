import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/revise-booking.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/notifications/widgets/message.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';

class BookingTile extends StatelessWidget {
  final bool isMe;
  int? index;

  int chatId;
  String? name;
  String type;
  int? bookingId;
  int? messageId;
  String? price;

  BookingModel? booking;
  BookingTile(
      {super.key,
      this.price,
      this.messageId,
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
        return SizedBox(); // Return an empty widget if the data is not available yet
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
                  PersistentNavBarNavigator.pushNewScreen(context,
                      screen: ViewBookingDetailScreen(bookingId: bookingId!));
                }
              },
              child: Container(
                width: MediaQuery.of(context).size.width * 0.6,
                decoration: BoxDecoration(
                  color: ColorConsts.kCardsColor,
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.only(top: 10, left: 10, bottom: 10),
                      child: Text(
                        type == "booking"
                            ? ProfileController().isVerifiedPhotographer == true
                                ? "Booking Request Recieved"
                                : "Booking Request Initiated"
                            : type == "booking_revision_request"
                                ? "Booking Revised"
                                : ProfileController().isVerifiedPhotographer ==
                                        true
                                    ? 'Revision Request Sent'
                                    : 'Revision Request Recieved',
                        style: AppStyles.smallBodySemiBold(
                            ColorConsts.kHeadingsAndLogosColor),
                      ),
                    ),
                    const Divider(
                      color: ColorConsts.otherGrey,
                      thickness: 0.3,
                      height: 0,
                      indent: 0,
                    ),
                    Padding(
                        padding: const EdgeInsets.all(
                          10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            dateWidget(bookingModel),
                            const SizedBox(
                              height: 5,
                            ),
                            timeWidget(bookingModel),
                            const SizedBox(
                              height: 5,
                            ),
                            priceWidget(bookingModel),
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  color: ColorConsts.kCancelButtonColor,
                                  size: 16,
                                ),
                                Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.5,
                                    padding: const EdgeInsets.only(
                                        left: 7, right: 10),
                                    child: Text(bookingModel!.bookingLocation!,
                                        maxLines: 3,
                                        style: const TextStyle(
                                          color: ColorConsts.kBodyTextColor,
                                          overflow: TextOverflow.ellipsis,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.0,
                                        )))
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 10,
                              ),
                              child: Container(
                                margin: const EdgeInsets.only(right: 10),
                                padding: const EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                  border:
                                      Border.all(color: ColorConsts.otherGrey),
                                  borderRadius: BorderRadius.circular(5.0),
                                ),
                                child: Text(bookingModel.about!,
                                    maxLines: null,
                                    overflow: TextOverflow.visible,
                                    style: AppStyles.caption()),
                              ),
                            ),
                          ],
                        )),
                    if (bookingModel?.bookingStatus != null)
                      if (ProfileController().isVerifiedPhotographer &&
                          !isMe &&
                          bookingModel.bookingStatus!.name == "Pending")
                        Column(
                          children: [
                            const Divider(
                              color: ColorConsts.otherGrey,
                              thickness: 0.5,
                              height: 0,
                              indent: 0,
                            ),
                            InkWell(
                              onTap: () {
                                CreateBookingController
                                    createBookingController =
                                    Get.put(CreateBookingController());
                                createBookingController.initialize(booking!);
                                PersistentNavBarNavigator.pushNewScreen(context,
                                    screen: ReviseBookingScreen(
                                        bookingModel: booking!,
                                        chatId: chatId));
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Request a revision",
                                        maxLines: null,
                                        overflow: TextOverflow.visible,
                                        style: AppStyles.smallBodySemiBold(
                                            ColorConsts
                                                .kHeadingsAndLogosColor)),
                                    const Icon(
                                      Icons.arrow_forward_ios,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      size: 15,
                                    )
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                    if (!ProfileController().isVerifiedPhotographer &&
                        !isMe &&
                        message.type != "revision_accepted" &&
                        message.type != "revision_rejected")
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: button(
                                "Cancel", ColorConsts.kCancelButtonColor, () {
                              CreateBookingController createBookingController =
                                  Get.put(CreateBookingController());
                              createBookingController.cancelARevision(
                                  messageId, "cancelled", context, index);
                            }),
                          ),
                          Expanded(
                              child: button(
                                  "Accept", ColorConsts.kAcceptButtonColor, () {
                            ///revise a photoshoot
                            CreateBookingController createBookingController =
                                Get.put(CreateBookingController());
                            createBookingController.acceptARevison(
                                messageId,
                                "accepted",
                                BookingModel(
                                    startDate: bookingModel.startDate == null
                                        ? null
                                        : DateTime(
                                            bookingModel.startDate!.year,
                                            bookingModel.startDate!.month,
                                            bookingModel.startDate!.day,
                                            bookingModel.startDate!.hour),
                                    endDate: bookingModel.endDate == null
                                        ? null
                                        : DateTime(
                                            bookingModel.endDate!.year,
                                            bookingModel.endDate!.month,
                                            bookingModel.endDate!.day,
                                            bookingModel.endDate!.hour),
                                    bookingLocation:
                                        bookingModel.bookingLocation,
                                    bookingItemInt: bookingModel.bookingItemInt,
                                    price: bookingModel.price,
                                    about: bookingModel.about,
                                    lat: bookingModel.lat,
                                    lng: bookingModel.lng,
                                    booking_id: bookingId),
                                context,
                                index);
                          })),
                        ],
                      ),
                    getStatus(message)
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

  Widget getStatus(Message message) {
    if (message.type == "revision_accepted") {
      return Row(
        children: [
          Expanded(
            child: button("Accepted", ColorConsts.kAcceptButtonColor, () {}),
          ),
        ],
      );
    } else if (message.type == "revision_rejected") {
      return Row(
        children: [
          Expanded(
            child: button("Cancelled", ColorConsts.kCancelButtonColor, () {}),
          ),
        ],
      );
    } else {
      return const SizedBox();
    }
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
              style: AppStyles.captionBold(
                  color: ColorConsts.kHeadingsAndLogosColor)),
        ),
      ),
    );
  }

  Widget dateWidget(BookingModel? bookingModel) {
    if (bookingModel == null) return SizedBox();
    return Row(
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
              style: AppStyles.captionBold()),
        ),
      ],
    );
  }

  Widget timeWidget(BookingModel? bookingModel) {
    if (bookingModel == null) return SizedBox();
    return Row(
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
              style: AppStyles.captionBold()),
        ),
      ],
    );
  }

  Widget priceWidget(BookingModel? bookingModel) {
    if (bookingModel == null) return SizedBox();
    return Row(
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
                child: Text('${snapshot.data} ${bookingModel.price!}',
                    style: AppStyles.captionBold()),
              );
            })
      ],
    );
  }
}
