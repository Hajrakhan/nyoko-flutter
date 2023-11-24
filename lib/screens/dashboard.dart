import 'package:flutter/material.dart';
import 'package:nyoko/Utils/Shimmer/booking_card.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/widgets/dashboard/pemding_req_bar.dart';
import 'package:nyoko/widgets/dashboard/second_list.dart';
import 'package:nyoko/widgets/dashboard/top_grid.dart';
import 'package:nyoko/widgets/photoshoots/not_found.dart';
import 'package:nyoko/widgets/photoshoots/request_card.dart';
import 'package:provider/provider.dart';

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
              topGridDesktop(context),
              listDashboardDesktop(context),
              Container(
                height: 1,
                width: double.infinity,
                color: ColorConsts.kCardsColor,
              ),
              pendinReqBarDesktop(context, pendingRequests.length.toString()),
              Provider.of<BookingP>(context).isLoading
                  ? ListView.builder(
                      itemCount: 3,
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        return shimmerBookingCard(context);
                      },
                    )
                  : ListView.builder(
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
                          avatar:
                              pendingRequests[index - 1].user!.profilePhoto ??
                                  'https://via.placeholder.com/150',
                          time: CommonFunctions.formatTime(
                              pendingRequests[index - 1].startDate.hour,
                              pendingRequests[index - 1].startDate.minute),
                          date:
                              '${pendingRequests[index - 1].startDate.year}-${pendingRequests[index - 1].startDate.month}-${pendingRequests[index - 1].startDate.day}',
                          message: pendingRequests[index - 1].about,
                          price:
                              pendingRequests[index - 1].bookingItemId?.price ??
                                  "",
                          isPhotographer: isPhotographer,
                          status:
                              pendingRequests[index - 1].bookingStatus?.name,
                          bookingItem: pendingRequests[index - 1].bookingItemId,
                        );
                      },
                    )
            ],
          ),
        ),
      ),
    );
  }
}
