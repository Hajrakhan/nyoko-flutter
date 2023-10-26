import 'package:accordion/accordion.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/dashboard_styles.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:provider/provider.dart';

Widget listDashboardDesktop(BuildContext context) {
  return Container(
    margin:
        EdgeInsets.symmetric(vertical: AlignmentConstants.spaceBetweenCards),
    child: Accordion(
      paddingListHorizontal: 0,
      paddingListBottom: 0,
      paddingListTop: 0,
      openAndCloseAnimation: true,
      headerBorderRadius: 7,
      scaleWhenAnimating: false,
      children: [
        AccordionSection(
          isOpen: true,
          contentBackgroundColor: ColorConsts.kCardsColor,
          headerPadding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          header: Container(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Statistics',
                    style: DashboardStyles.statisticHeadingStyle()),
              ],
            ),
          ),
          content: Container(
            padding: EdgeInsets.only(left: 10, right: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Photoshoots',
                        style: DashboardStyles.statisticBodyStyle()),
                    Text(
                      Provider.of<BookingP>(context)
                          .completedBookings
                          .length
                          .toString(),
                      style: DashboardStyles.statisticValueStyle(),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Rating', style: DashboardStyles.statisticBodyStyle()),
                    Text(
                      '0',
                      style: DashboardStyles.statisticValueStyle(),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Revenue',
                        style: DashboardStyles.statisticBodyStyle()),
                    Text(
                      '0',
                      style: DashboardStyles.statisticValueStyle(),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
        )
      ],
    ),
  );
}
