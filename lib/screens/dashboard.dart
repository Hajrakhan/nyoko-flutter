import 'package:accordion/accordion.dart';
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
  int currentIndex = 0;
  @override
  void initState() {
    Provider.of<BookingP>(context, listen: false).getBookingsBe();
    Provider.of<PackageProvider>(context, listen: false).getPackages();
    Provider.of<LeaderboardProvider>(context, listen: false).getLeaderboard();
    Provider.of<ProfileP>(context, listen: false).getChecklist();

    super.initState();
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
  }

  @override
  void didChangeDependencies() {
    Provider.of<LeaderboardProvider>(context, listen: false).getLeaderboard();

    super.didChangeDependencies();
    //send notification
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
          margin: const EdgeInsets.only(top: AlignmentConstants.topPadding),
          padding: const EdgeInsets.symmetric(
              horizontal: AlignmentConstants.horizontalPadding),
          child: Column(
            children: [
              topGridDesktop(),
              listDashboardDesktop(context),
              Container(
                height: 1,
                width: double.infinity,
                color: ColorConsts.kCardsColor,
              ),
              Consumer<BookingP>(builder: (context, BookingP booking, child) {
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
                                key: ValueKey(pendingRequests[index - 1].id),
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
                                    pendingRequests[index - 1].startDate.hour,
                                    pendingRequests[index - 1]
                                        .startDate
                                        .minute),
                                date:
                                    '${pendingRequests[index - 1].startDate.year}-${pendingRequests[index - 1].startDate.month}-${pendingRequests[index - 1].startDate.day}',
                                message: pendingRequests[index - 1].about,
                                price: pendingRequests[index - 1].price ?? "",
                                isPhotographer: isPhotographer,
                                status: pendingRequests[index - 1]
                                    .bookingStatus
                                    ?.name,
                                bookingItem:
                                    pendingRequests[index - 1].bookingItemId,
                              );
                            },
                          ),
                        ],
                      );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget topGridDesktop() {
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
              child: Consumer<ProfileP>(
                builder: (context, ProfileP profileP, child) {
                  if (profileP.isLoading == false) {
                    return GestureDetector(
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
                    );
                  } else {
                    return Shimmer.fromColors(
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
                    );
                  }
                },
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
              child: Consumer<LeaderboardProvider>(
                builder: (context, LeaderboardProvider leaderboardP, child) {
                  if (leaderboardP.isLoading == false) {
                    return GestureDetector(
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
                    );
                  } else {
                    return Shimmer.fromColors(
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
                    );
                  }
                },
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
                child: Consumer<PackageProvider>(
                    builder: (context, PackageProvider packages, child) {
                  return GestureDetector(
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
                  );
                })),
          ),
        ],
      ),
    );
  }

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
                    Text('Revenue',
                        style: DashboardStyles.statisticBodyStyle()),
                    Consumer<LeaderboardProvider>(
                      builder: (context, LeaderboardProvider value, child) {
                        if (value.isLoading == true) {
                          return Shimmer.fromColors(
                            baseColor: ColorConsts.kPendingButtonColor,
                            highlightColor: ColorConsts.kPendingButtonColor
                                .withOpacity(0.5),
                            child: Text(
                              "",
                              style: DashboardStyles.statisticValueStyle(),
                            ),
                          );
                        }
                        return Text(
                          '${value.leaderboard?.currency} ${value.leaderboard?.amount ?? 0}',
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
}
