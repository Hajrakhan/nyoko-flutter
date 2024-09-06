import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class BookingCradsList extends StatelessWidget {
  final List<BookingModel> bookings;
  final bool isPhotographer;
  final int headingIndex;
  const BookingCradsList({
    super.key,
    required this.bookings,
    required this.isPhotographer,
    required this.headingIndex,
  });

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

      return SingleChildScrollView(
        child: Column(
          children: [
            heading(bookings.length, ' $typeText'),
            Column(
                children: bookings
                    .asMap()
                    .map(
                      (index, element) {
                        return MapEntry(
                          index,
                          RequestCard(
                            booking: bookings[index],
                            key: ValueKey(bookings[index].id),
                            name: bookings[index].user != null
                                ? '${bookings[index].user!.firstName}  ${bookings[index].user!.lastName}'
                                : "",
                            location: bookings[index].bookingLocation == ''
                                ? 'No location'
                                : '${bookings[index].bookingLocation}',
                            totalPrices: '${bookings[index].priceindigit}',
                            avatar: bookings[index].user == null
                                ? "https://via.placeholder.com/150"
                                : bookings[index].user!.profilePhoto ??
                                    'https://via.placeholder.com/150',
                            time: CommonFunctions.formatTime(
                                bookings[index].startDate!.hour,
                                bookings[index].startDate!.minute),
                            date: DateFormat('dd-MM-yyyy')
                                .format(bookings[index].startDate!),
                            message: bookings[index].about!,
                            price: bookings[index].price ?? "",
                            isPhotographer:
                                ProfileController().isVerifiedPhotographer,
                            status: bookings[index].bookingStatus?.name,
                            bookingItem: bookings[index].bookingItemId,
                          ),
                        );
                      },
                    )
                    .values
                    .toList()),
          ],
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
