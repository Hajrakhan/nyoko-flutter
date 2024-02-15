import 'package:accordion/accordion.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/dashboard_styles.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/leaderboard.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

Widget listDashboardDesktop(BuildContext context) {
  return Container(
    margin: const EdgeInsets.symmetric(
        vertical: AlignmentConstants.spaceBetweenCards),
    child: Accordion(
      paddingListHorizontal: 0,
      paddingListBottom: 0,
      paddingListTop: 0,
      openAndCloseAnimation: false,
      headerBorderRadius: 7,
      scaleWhenAnimating: false,
      children: [
        AccordionSection(
          isOpen: true,
          headerBorderWidth: 0,
          contentBorderWidth: 0,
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
          content: Column(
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
                  FutureBuilder(
                      future: BookingReviwsData.getReviewsByUserId(
                          Provider.of<ProfileP>(context).getMyId()),
                      builder: (context, s) {
                        double avrage = 0.0;
                        if (s.data != null && s.data!.isNotEmpty) {
                          for (var i = 0; i < s.data!.length; i++) {
                            avrage +=
                                double.parse(s.data![i].rating.toString());
                          }
                          avrage = avrage / s.data!.length;
                          avrage = double.parse(avrage.toStringAsFixed(2));
                        }
                        return Text(
                          '$avrage (${s.data?.length ?? 0})',
                          style: DashboardStyles.statisticValueStyle(),
                        );
                      }),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Revenue', style: DashboardStyles.statisticBodyStyle()),
                  Consumer<LeaderboardProvider>(
                    builder: (context, LeaderboardProvider value, child) {
                      if (value.isLoading == true) {
                        return Shimmer.fromColors(
                          baseColor: ColorConsts.kPendingButtonColor,
                          highlightColor:
                              ColorConsts.kPendingButtonColor.withOpacity(0.5),
                          child: Text(
                            "",
                            style: DashboardStyles.statisticValueStyle(),
                          ),
                        );
                      }
                      return Text(
                        '${value.leaderboard?.currency} ${value.leaderboard?.amount!.toStringAsFixed(0) ?? 0}',
                        style: DashboardStyles.statisticValueStyle(),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
            ],
          ),
        )
      ],
    ),
  );
}
