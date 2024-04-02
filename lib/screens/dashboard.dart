import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/Shimmer/booking_card.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/widgets/dashboard/pemding_req_bar.dart';
import 'package:nyoko/widgets/photoshoots/not_found.dart';
import 'package:nyoko/widgets/photoshoots/request_card.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/Utils/styles/dashboard_styles.dart';
import 'package:nyoko/providers/leaderboard.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/screens/checklist.dart';
import 'package:nyoko/screens/leaderboard/leaderboard.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:shimmer/shimmer.dart';

class DashboardScreen extends StatefulWidget {
  static const routeName = 'dashboard';
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    Provider.of<BookingP>(context, listen: false).getBookingsBe();
    Provider.of<PackageProvider>(context, listen: false).getPackages();
    Provider.of<LeaderboardProvider>(context, listen: false).getLeaderboard();
    Provider.of<ProfileP>(context, listen: false).getChecklist();
    Provider.of<Authentication>(context, listen: false)
        .verifyToken()
        .then((value) => {
              if (value != 200)
                {
                  Provider.of<Authentication>(context, listen: false)
                      .refreshToken()
                      .then((value) => {
                            if (value != 200)
                              {
                                Provider.of<Authentication>(context,
                                        listen: false)
                                    .logout()
                              }
                            else
                              {
                                Provider.of<Authentication>(context,
                                        listen: false)
                                    .logout()
                              }
                          })
                }
            });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    List<BookingModel> pendingRequests =
        Provider.of<BookingP>(context).pendingBookings;
    return Scaffold(
        body: SingleChildScrollView(
            child: Container(
                margin:
                    const EdgeInsets.only(top: AlignmentConstants.topPadding),
                padding: const EdgeInsets.symmetric(
                    horizontal: AlignmentConstants.horizontalPadding),
                child: Column(children: [
                  topGridDesktop(),
                  // listDashboardDesktop2(),
                  Container(
                    height: 1,
                    width: double.infinity,
                    color: ColorConsts.kCardsColor,
                  ),
                  Consumer<BookingP>(
                      builder: (context, BookingP booking, child) {
                    return booking.isLoading
                        ? ListView.builder(
                            itemCount: 3,
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              return shimmerBookingCard(context);
                            },
                          )
                        : Column(
                            children: [
                              pendinReqBarDesktop(
                                  context, pendingRequests.length.toString()),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: pendingRequests.length + 1,
                                padding: EdgeInsets.zero,
                                itemBuilder: (context, index) {
                                  if (index == 0) {
                                    if (pendingRequests.isEmpty) {
                                      return noRequestFound(1);
                                    }
                                    return Container(
                                      color: Colors.green,
                                      height: 0,
                                    );
                                  }

                                  return RequestCard(
                                    booking: pendingRequests[index - 1],
                                    key:
                                        ValueKey(pendingRequests[index - 1].id),
                                    name:
                                        '${pendingRequests[index - 1].user!.firstName}  ${pendingRequests[index - 1].user!.lastName}',
                                    location: pendingRequests[index - 1]
                                                .bookingLocation ==
                                            ''
                                        ? 'No location'
                                        : '${pendingRequests[index - 1].bookingLocation}',
                                    totalPrices:
                                        '${pendingRequests[index - 1].priceindigit}',
                                    avatar: pendingRequests[index - 1]
                                            .user!
                                            .profilePhoto ??
                                        'https://via.placeholder.com/150',
                                    time: CommonFunctions.formatTime(
                                        pendingRequests[index - 1]
                                            .startDate
                                            .hour,
                                        pendingRequests[index - 1]
                                            .startDate
                                            .minute),
                                    date:
                                        '${pendingRequests[index - 1].startDate.year}-${pendingRequests[index - 1].startDate.month}-${pendingRequests[index - 1].startDate.day}',
                                    message: pendingRequests[index - 1].about,
                                    price:
                                        pendingRequests[index - 1].price ?? "",
                                    isPhotographer: isPhotographer,
                                    status: pendingRequests[index - 1]
                                        .bookingStatus
                                        ?.name,
                                    bookingItem: pendingRequests[index - 1]
                                        .bookingItemId,
                                  );
                                },
                              ),
                            ],
                          );
                  }),
                ]))));
  }

  // Widget listDashboardDesktop2() => Container(
  //       padding: const EdgeInsets.symmetric(
  //           vertical: AlignmentConstants.spaceBetweenCards),
  //       child: FutureBuilder(
  //           future: BookingReviwsData.getReviewsByUserId(
  //             Provider.of<ProfileP>(context).getMyId(),
  //           ),
  //           builder: (context, s) {
  //             double avrage = 0.0;
  //             if (s.data != null && s.data!.isNotEmpty) {
  //               for (var i = 0; i < s.data!.length; i++) {
  //                 avrage += double.parse(s.data![i].rating.toString());
  //               }
  //               avrage = avrage / s.data!.length;
  //               avrage = double.parse(avrage.toStringAsFixed(2));
  //             }
  //             return Consumer2<LeaderboardProvider, BookingP>(builder: (context,
  //                 LeaderboardProvider value, BookingP booking, child) {
  //               if (value.isLoading == true) {
  //                 return Shimmer.fromColors(
  //                   baseColor: ColorConsts.kPendingButtonColor,
  //                   highlightColor:
  //                       ColorConsts.kPendingButtonColor.withOpacity(0.5),
  //                   child: Text(
  //                     "",
  //                     style: DashboardStyles.statisticValueStyle(),
  //                   ),
  //                 );
  //               }
  //               return Card(
  //                 shape: RoundedRectangleBorder(
  //                   borderRadius:
  //                       BorderRadius.circular(AlignmentConstants.borderRadius),
  //                 ),
  //                 elevation: 0.0,
  //                 margin: const EdgeInsets.all(0),
  //                 color: ColorConsts.kCardsColor,
  //                 child: ListTileTheme(
  //                   contentPadding: EdgeInsets.all(0),
  //                   minVerticalPadding: 0,
  //                   horizontalTitleGap: 0.0,
  //                   minLeadingWidth: 0,
  //                   dense: true,
  //                   child: ExpansionTile(
  //                     collapsedIconColor: ColorConsts.kBodyTextColor,
  //                     iconColor: ColorConsts.kBodyTextColor,
  //                     // dense: true,
  //                     initiallyExpanded: true,
  //                     tilePadding: const EdgeInsets.symmetric(
  //                         vertical: 0, horizontal: 10),
  //                     childrenPadding: const EdgeInsets.symmetric(
  //                         vertical: 0, horizontal: 10),
  //                     title: Text('Statistics',
  //                         style: DashboardStyles.statisticHeadingStyle()),
  //                     maintainState: true,
  //                     expandedCrossAxisAlignment: CrossAxisAlignment.end,
  //                     children: [
  //                       Row(
  //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                         children: [
  //                           Text('Photoshoots',
  //                               style: DashboardStyles.statisticBodyStyle()),
  //                           Text(
  //                             booking.completedBookings.length.toString(),
  //                             style: DashboardStyles.statisticValueStyle(),
  //                           ),
  //                         ],
  //                       ),
  //                       const SizedBox(
  //                         height: 10,
  //                       ),
  //                       Row(
  //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                         children: [
  //                           Text('Rating',
  //                               style: DashboardStyles.statisticBodyStyle()),
  //                           Text(
  //                             '$avrage (${s.data?.length ?? 0})',
  //                             style: DashboardStyles.statisticValueStyle(),
  //                           )
  //                         ],
  //                       ),
  //                       const SizedBox(
  //                         height: 10,
  //                       ),
  //                       Row(
  //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                         children: [
  //                           Text('Revenue',
  //                               style: DashboardStyles.statisticBodyStyle()),
  //                           Text(
  //                             '${value.leaderboard?.currency} ${value.leaderboard?.amount ?? 0}',
  //                             style: DashboardStyles.statisticValueStyle(),
  //                           )
  //                         ],
  //                       ),
  //                       const SizedBox(
  //                         height: 10,
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               );
  //             });
  //           }),
  //     );

  Widget topGridDesktop() {
    return Consumer3<ProfileP, LeaderboardProvider, PackageProvider>(builder:
        (context, ProfileP profileP, LeaderboardProvider leaderboardP,
            PackageProvider packages, child) {
      if (profileP.isLoading == true ||
          leaderboardP.isLoading == true ||
          packages.isloading == true) {
        return Row(
          children: [
            shimmerLoaderTopGrid(),
            shimmerLoaderTopGrid(),
            shimmerLoaderTopGrid()
          ],
        );
      } else {
        return Container(
          padding: const EdgeInsets.symmetric(
              vertical: AlignmentConstants.spaceBetweenCards),
          child: Row(
            children: [
              Expanded(
                flex: 20,
                child: Container(
                  decoration: BoxDecoration(
                    color: ColorConsts.kCardsColor,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(7),
                    ),
                    border: Border.all(
                      color: ColorConsts.kCardsColor,
                      width: 0,
                    ),
                  ),
                  child: GestureDetector(
                    onTap: () async {
                      if (profileP.checklist!.profileCompletionPercentage ==
                          100) {
                        await GoRouter.of(context)
                            .push('/${ProfileScreen.routeName}');
                      } else {
                        await GoRouter.of(context)
                            .push('/${ChecklistScreen.routeName}');

                        setState(() {});
                        await Provider.of<ProfileP>(context, listen: false)
                            .getChecklist();
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 20,
                        ),
                        FittedBox(
                            fit: BoxFit.fitWidth,
                            child: Text(
                              'Profile',
                              style: DashboardStyles.topGridHeadingStyle(),
                            )),
                        const SizedBox(
                          height: 20,
                        ),
                        profileP.checklist!.profileCompletionPercentage == 100
                            ? SvgPicture.asset(
                                'assets/icons/dashboard_checklist.svg',
                                height: 32,
                                color: Colors.green,
                              )
                            : const Icon(
                                Icons.incomplete_circle,
                                color: ColorConsts.kHeadingsAndLogosColor,
                                size: 32,
                              ),
                        const SizedBox(
                          height: 20,
                        ),
                        Text(
                            profileP.checklist!.profileCompletionPercentage !=
                                    null
                                ? '${profileP.checklist!.profileCompletionPercentage}% '
                                : '0% ',
                            style: DashboardStyles.topGridBodyStyle()),
                        const SizedBox(
                          height: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Expanded(
                flex: 1,
                child: SizedBox(),
              ),
              Expanded(
                flex: 20,
                child: Container(
                  decoration: BoxDecoration(
                    color: ColorConsts.kCardsColor,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(6),
                    ),
                    border: Border.all(
                      color: ColorConsts.kCardsColor,
                      width: 0,
                    ),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      GoRouter.of(context)
                          .push('/${LeaderBoardScreen.routeName}');
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        const SizedBox(
                          height: 20,
                        ),
                        Text('Rank',
                            style: DashboardStyles.topGridHeadingStyle()),
                        const SizedBox(
                          height: 20,
                        ),
                        SvgPicture.asset(
                          'assets/icons/dashboard_rank.svg',
                          height: 32,
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Text(
                            leaderboardP.leaderboard! != null
                                ? '${leaderboardP.leaderboard!.rank}'
                                : '0',
                            style: DashboardStyles.topGridBodyStyle()),
                        const SizedBox(
                          height: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Expanded(
                flex: 1,
                child: SizedBox(),
              ),
              Expanded(
                flex: 20,
                child: Container(
                    decoration: BoxDecoration(
                      color: ColorConsts.kCardsColor,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(6),
                      ),
                      border: Border.all(
                        color: ColorConsts.kCardsColor,
                        width: 0,
                      ),
                    ),
                    child: GestureDetector(
                      onTap: () async {
                        await GoRouter.of(context)
                            .push('/${PackagesScreen.routeName}');
                        setState(() {});
                        Provider.of<PackageProvider>(context, listen: false)
                            .getPackages();
                        Provider.of<LeaderboardProvider>(context, listen: false)
                            .getLeaderboard();
                        Provider.of<ProfileP>(context, listen: false)
                            .getChecklist();
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 20,
                          ),
                          Text('Packages',
                              style: DashboardStyles.topGridHeadingStyle()),
                          const SizedBox(
                            height: 20,
                          ),
                          SvgPicture.asset(
                            'assets/icons/dashboard_box.svg',
                            height: 32,
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Text(
                            packages.packages.length.toString(),
                            style: DashboardStyles.topGridBodyStyle(),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                        ],
                      ),
                    )),
              ),
            ],
          ),
        );
      }
    });
  }

  Widget shimmerLoaderTopGrid() => Expanded(
        flex: 20,
        child: Shimmer.fromColors(
          direction: ShimmerDirection.ltr,
          baseColor: Colors.black38,
          highlightColor: Colors.white38,
          child: Container(
            height: 140,
            width: 200,
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: const BorderRadius.all(
                Radius.circular(6),
              ),
              border: Border.all(
                color: ColorConsts.kCardsColor,
                width: 0,
              ),
            ),
          ),
        ),
      );
}
