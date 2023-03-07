import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/dashboard/pemding_req_bar.dart';
import 'package:nyoko/widgets/dashboard/second_list.dart';
import 'package:nyoko/widgets/dashboard/top_grid.dart';
import 'package:nyoko/widgets/photoshoots/not_found.dart';
import 'package:nyoko/widgets/photoshoots/request_card.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart';

class DashboardScreen extends StatefulWidget {
  static const routeName = '/dashboard';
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
        appBar: AppBar(
          backgroundColor: kBackgroundColor,
          elevation: 0,
          title: TopBar(
            title: 'NYOKO',
            logedIn: false,
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                topGridDesktop(),
                listDashboardDesktop(context),
                Container(
                  height: 1,
                  width: double.infinity,
                  color: kAccentColor,
                ),
                pendinReqBarDesktop(context, pendingRequests.length.toString()),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: pendingRequests.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      if (pendingRequests.isEmpty) {
                        return noRequestFound();
                      }
                      return const SizedBox(
                        height: 0,
                      );
                    }

                    return RequestCard(
                      booking: pendingRequests[index - 1],
                      key: ValueKey(pendingRequests[index - 1].id),
                      name:
                          '${pendingRequests[index - 1].user!.firstName}  ${pendingRequests[index - 1].user!.lastName}',
                      location: pendingRequests[index - 1].location!.isEmpty
                          ? 'No location'
                          : '${pendingRequests[index - 1].location![0].address}',
                      avatar: pendingRequests[index - 1].user!.profilePhoto ??
                          'https://via.placeholder.com/150',
                      time:
                          '${pendingRequests[index - 1].startDate.hour} : ${pendingRequests[index - 1].startDate.minute}',
                      date:
                          '${pendingRequests[index - 1].startDate.year} - ${pendingRequests[index - 1].startDate.month} - ${pendingRequests[index - 1].startDate.day}',
                      message: pendingRequests[index - 1].about,
                      price:
                          pendingRequests[index - 1].bookingItemId.price ?? "",
                      isPhotographer: isPhotographer,
                      status: pendingRequests[index - 1].bookingStatus?.name,
                      bookingItem: pendingRequests[index - 1].bookingItemId,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: isPhotographer
            ? const AuthBottomBar(currentIndex: 0)
            : const BottomBar(
                currentIndex: 0,
              ));
  }
}
