import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:provider/provider.dart';

Widget listDashboardDesktop(BuildContext context) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Photoshoots',
                style: TextStyle(
                    color: kSecondaryColor,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 18)),
            Text(
              Provider.of<BookingP>(context)
                  .completedBookings
                  .length
                  .toString(),
              style: const TextStyle(
                  color: Colors.amber,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: 18),
            ),
          ],
        ),
        SizedBox(
          height: 10,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Rating',
                style: TextStyle(
                    color: kSecondaryColor,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 18)),
            Text(
              '0',
              style: TextStyle(
                  color: Colors.amber,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: 18),
            ),
          ],
        ),
        SizedBox(
          height: 10,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Ravenue',
                style: TextStyle(
                    color: kSecondaryColor,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 18)),
            Text(
              '0',
              style: TextStyle(
                  color: Colors.amber,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: 18),
            ),
          ],
        ),
        SizedBox(
          height: 10,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Rank',
                style: TextStyle(
                    color: kSecondaryColor,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 18)),
            Text(
              '0',
              style: TextStyle(
                  color: Colors.amber,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: 18),
            ),
          ],
        ),
      ],
    ),
  );
}
