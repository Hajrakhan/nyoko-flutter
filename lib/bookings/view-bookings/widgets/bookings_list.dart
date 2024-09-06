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

class BookingCradsList extends StatelessWidget {
  final List<BookingModel> bookings;
  final bool isPhotographer;

  const BookingCradsList({
    super.key,
    required this.bookings,
    required this.isPhotographer,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: bookings.length + 1,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) {
        if (index == 0) {
          if (bookings.isEmpty) {
            return NoPhotoshoot(index: 1);
          }

          return heading(bookings.length,
              ' ${AppString.photoshootHeading1}${bookings.length > 1 ? 's' : ''}');
        }
        if (bookings.isNotEmpty) {
          return RequestCard(
            booking: bookings[index - 1],
            key: ValueKey(bookings[index - 1].id),
            name: isPhotographer
                ? '${bookings[index - 1].user?.firstName}  ${bookings[index - 1].user?.lastName}'
                : '${bookings[index - 1].photographer?.firstName}  ${bookings[index - 1].photographer?.lastName}',
            location: '${bookings[index - 1].bookingLocation}',
            avatar: isPhotographer
                ? '${bookings[index - 1].user?.profilePhoto}'
                : '${bookings[index - 1].photographer?.profilePhoto}',
            time: CommonFunctions.formatTime(
                bookings[index - 1].startDate!.hour,
                bookings[index - 1].startDate!.minute),
            date:
                DateFormat('dd-MM-yyyy').format(bookings[index - 1].startDate!),
            message: bookings[index - 1].about!,
            isPhotographer: isPhotographer,
            price: '${bookings[index - 1].price}',
            totalPrices: '${bookings[index - 1].priceindigit}',
            status: bookings[index - 1].bookingStatus?.name,
            bookingItem: bookings[index - 1].bookingItemId,
          );
        }
        return null;
      },
    );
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
