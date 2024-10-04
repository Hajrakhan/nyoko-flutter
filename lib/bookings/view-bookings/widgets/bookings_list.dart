import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class BookingCradsList extends StatelessWidget {
  final List<BookingModel> bookings;
  final bool isPhotographer;
  final int headingIndex;
  final PhotoshootController controller;
  BookingCradsList({
    super.key,
    required this.bookings,
    required this.isPhotographer,
    required this.headingIndex,
    required this.controller,
  });

  final RefreshController refreshController =
      RefreshController(initialRefresh: false);

  @override
  Widget build(BuildContext context) {
    return Builder(builder: (context) {
      if (bookings.isEmpty) {
        return NoPhotoshoot(index: 3);
      }
      String typeText;
      switch (headingIndex) {
        case 1:
          typeText = AppString.photoshootHeading1;
          break;
        case 2:
          typeText = AppString.photoshootHeading2;
          break;
        case 3:
          typeText = AppString.photoshootHeading3;
          break;
        default:
          typeText = AppString.photoshootHeading1;
          break;
      }

      String getname(BookingModel booking) {
        try {
          String name = '';
          if (controller.isOwner(booking.user!.id!)) {
            name =
                "${booking.photographer!.firstName} ${booking.photographer!.lastName}";
          } else {
            name = "${booking.user!.firstName} ${booking.user!.lastName}";
          }
          return name;
        } catch (e) {
          return "No name";
        }
      }

      String getProfilePhoto(BookingModel booking) {
        try {
          if (controller.isOwner(booking.user!.id!)) {
            return booking.photographer!.profilePhoto ??
                "https://via.placeholder.com/150";
          } else {
            return booking.user!.profilePhoto ??
                "https://via.placeholder.com/150";
          }
        } catch (e) {
          return "https://via.placeholder.com/150";
        }
      }

      String getLocation(BookingModel booking) {
        try {
          return booking.bookingLocation ?? "No location";
        } catch (e) {
          return "No location";
        }
      }

      return SmartRefresher(
        controller: refreshController,
        onRefresh: () async {
          controller.getBookingsBe();
          refreshController.refreshCompleted();
        },
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: bookings.length + 1,
          restorationId: "bookings",
          itemBuilder: (context, index) {
            if (index == 0) {
              return heading(bookings.length, typeText);
            }
            return RequestCard(
              booking: bookings[index - 1],
              key: ValueKey(bookings[index - 1].id),
              name: getname(bookings[index - 1]),
              location: getLocation(bookings[index - 1]),
              totalPrices: '${bookings[index - 1].priceindigit}',
              avatar: getProfilePhoto(bookings[index - 1]),
              time: CommonFunctions.formatTime(
                  bookings[index - 1].startDate!.hour,
                  bookings[index - 1].startDate!.minute),
              date: DateFormat('dd-MM-yyyy')
                  .format(bookings[index - 1].startDate!),
              message: bookings[index - 1].about!,
              price: bookings[index - 1].price ?? "",
              isPhotographer: ProfileController().isVerifiedPhotographer,
              status: bookings[index - 1].bookingStatus?.name,
              bookingItem: bookings[index - 1].bookingItemId,
            );
          },
        ),
      );
    });
  }
}

Widget heading(int length, title) => Padding(
      padding: const EdgeInsets.symmetric(
          vertical: AlignmentConstants.spaceBetweenCards),
      child: Row(
        children: [
          Text(
            '($length)',
            style: AppStyles.captionSemiBold(
                color: ColorConsts.kHeadingsAndLogosColor),
          ),
          Text(title, style: AppStyles.captionSemiBold()),
        ],
      ),
    );
