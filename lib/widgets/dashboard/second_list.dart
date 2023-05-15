import 'package:accordion/accordion.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:provider/provider.dart';

Widget listDashboardDesktop(BuildContext context) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10),
    child: Accordion(
      paddingListHorizontal: 0,
      paddingListBottom: 0,
      openAndCloseAnimation: true,
      scaleWhenAnimating: false,
      children: [
        AccordionSection(
          contentBackgroundColor: kPrimaryColor,
          headerPadding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          header: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Profile Statistics',
                    style: TextStyle(
                        color: kSecondaryColor,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 18)),
              ],
            ),
          ),
          content: Column(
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
              const SizedBox(
                height: 10,
              ),
              const Row(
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
              const SizedBox(
                height: 10,
              ),
              const Row(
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
              const SizedBox(
                height: 10,
              ),
              const Row(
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
        )
      ],
    ),
  );
}
