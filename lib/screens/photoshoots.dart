import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/photoshoots/not_found.dart';
import 'package:nyoko/widgets/photoshoots/request_card.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class PhotoshootScreen extends StatelessWidget {
  static const routeName = '/photoshoots';
  const PhotoshootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    print('photoshoots');

    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    bool isLoggedin = Provider.of<Authentication>(context).isAuth;
    Provider.of<BookingP>(context, listen: false).getBookingsBe();
    List<BookingModel> bookings = Provider.of<BookingP>(context).bookings;
    //pending requests
    List<BookingModel> pendingRequests =
        Provider.of<BookingP>(context, listen: false).pendingBookings;
    //past
    List<BookingModel> past =
        Provider.of<BookingP>(context, listen: false).completedBookings;
    //cancelled
    List<BookingModel> cancelled =
        Provider.of<BookingP>(context, listen: false).cancelledBookings;
    //pending
    List<BookingModel> pending =
        Provider.of<BookingP>(context, listen: false).pendingBookings;
    //upcoming
    List<BookingModel> active =
        Provider.of<BookingP>(context, listen: false).upcomingBookings;
    return Scaffold(
        appBar: AppBar(
          backgroundColor: kBackgroundColor,
          elevation: 0,
          title: TopBar(
            title: 'NYOKO',
            logedIn: false,
          ),
        ),
        body: ContainedTabBarView(
          tabs: const [
            Tab(
              text: 'All',
            ),
            Tab(
              text: 'Pending',
            ),
            Tab(
              text: 'Upcoming',
            ),
            Tab(
              text: 'Past',
            ),
            Tab(
              text: 'Cancelled',
            ),
          ],
          tabBarProperties: TabBarProperties(
              isScrollable: true,
              labelPadding: const EdgeInsets.symmetric(horizontal: 20),
              height: 50,
              margin: const EdgeInsets.only(
                  bottom: 30, top: 20, left: 20, right: 20),
              background: Container(
                decoration: const BoxDecoration(
                  color: kInputFieldColor,
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              indicatorColor: kSecondaryColor,
              labelColor: kSecondaryColor,
              unselectedLabelColor: Colors.white,
              indicatorSize: TabBarIndicatorSize.label),
          views: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListView.builder(
                itemCount: bookings.length + 1,
                itemBuilder: (context, index) {
                  const List<String> list = <String>[
                    'Sort by date',
                    'Sort by -date',
                    'Sort by price',
                  ];
                  String dropdownValue = list.first;
                  if (index == 0) {
                    if (bookings.isEmpty) {
                      return noRequestFound();
                    }
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Text('${bookings.length}  Requests',
                              style: const TextStyle(
                                  color: kSecondaryColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14)),
                          const Spacer(),
                          //sort button
                        ],
                      ),
                    );
                  }
                  //String date = DateTime.parse(bookings[index - 1].startDate!.year!).toString();
                  return RequestCard(
                    name: isPhotographer
                        ? '${bookings[index - 1].user?.firstName} ${bookings[index - 1].user?.lastName}'
                        : '${bookings[index - 1].photographer?.firstName} ${bookings[index - 1].photographer?.lastName}',
                    location: 'Kathmandu',
                    avatar: isPhotographer
                        ? '${bookings[index - 1].user?.profilePhoto}'
                        : '${bookings[index - 1].photographer?.profilePhoto}',
                    time:
                        '${bookings[index - 1].startDate.hour} : ${bookings[index - 1].startDate.minute}',
                    date:
                        '${bookings[index - 1].startDate.year} - ${bookings[index - 1].startDate.month} - ${bookings[index - 1].startDate.day}',
                    message: bookings[index - 1].about,
                    price: 'QAR 1000',
                    isPhotographer: isPhotographer,
                    status: bookings[index - 1].bookingStatus?.name,
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListView.builder(
                itemCount: pending.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    if (pending.isEmpty) {
                      return noRequestFound();
                    }
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text('${pending.length} Pending Requests',
                          style: TextStyle(
                              color: kSecondaryColor,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w400,
                              fontSize: 14)),
                    );
                  }
                  if (pending.isNotEmpty) {
                    return RequestCard(
                      name: isPhotographer
                          ? '${pending[index - 1].user?.firstName} ${pending[index - 1].user?.lastName}'
                          : '${pending[index - 1].photographer?.firstName} ${pending[index - 1].photographer?.lastName}',
                      location: 'Kathmandu',
                      avatar: isPhotographer
                          ? '${pending[index - 1].user?.profilePhoto}'
                          : '${pending[index - 1].photographer?.profilePhoto}',
                      time:
                          '${pending[index - 1].startDate.hour} : ${pending[index - 1].startDate.minute}',
                      date:
                          '${pending[index - 1].startDate.year} - ${pending[index - 1].startDate.month} - ${pending[index - 1].startDate.day}',
                      message: pending[index - 1].about,
                      isPhotographer: isPhotographer,
                      price: 'QAR 1000',
                      status: pending[index - 1].bookingStatus?.name,
                    );
                  }
                  return Container();
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListView.builder(
                itemCount: active.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    if (active.isEmpty) {
                      return noRequestFound();
                    }
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text('${active.length} Pending Requests',
                          style: TextStyle(
                              color: kSecondaryColor,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w400,
                              fontSize: 14)),
                    );
                  }
                  if (active.isNotEmpty) {
                    return RequestCard(
                      name: isPhotographer
                          ? '${active[index - 1].user?.firstName} ${active[index - 1].user?.lastName}'
                          : '${active[index - 1].photographer?.firstName} ${active[index - 1].photographer?.lastName}',
                      location: 'Kathmandu',
                      avatar: isPhotographer
                          ? '${active[index - 1].user?.profilePhoto}'
                          : '${active[index - 1].photographer?.profilePhoto}',
                      time:
                          '${active[index - 1].startDate.hour} : ${active[index - 1].startDate.minute}',
                      date:
                          '${active[index - 1].startDate.year} - ${active[index - 1].startDate.month} - ${active[index - 1].startDate.day}',
                      message: active[index - 1].about,
                      price: 'QAR 1000',
                      isPhotographer: isPhotographer,
                      status: active[index - 1].bookingStatus?.name,
                    );
                  } else {
                    return noRequestFound();
                  }
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListView.builder(
                itemCount: past.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    if (past.isEmpty) {
                      return noRequestFound();
                    }
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text('${past.length} Past Requests',
                          style: TextStyle(
                              color: kSecondaryColor,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w400,
                              fontSize: 14)),
                    );
                  }
                  return RequestCard(
                    name: isPhotographer
                        ? '${past[index - 1].user?.firstName} ${past[index - 1].user?.lastName}'
                        : '${past[index - 1].photographer?.firstName} ${past[index - 1].photographer?.lastName}',
                    location: 'Kathmandu',
                    avatar: isPhotographer
                        ? '${past[index - 1].user?.profilePhoto}'
                        : '${past[index - 1].photographer?.profilePhoto}',
                    time:
                        '${past[index - 1].startDate.hour} : ${past[index - 1].startDate.minute}',
                    date:
                        '${past[index - 1].startDate.year} - ${past[index - 1].startDate.month} - ${past[index - 1].startDate.day}',
                    message: past[index - 1].about,
                    price: 'QAR 1000',
                    isPhotographer: isPhotographer,
                    status: past[index - 1].bookingStatus?.name,
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListView.builder(
                itemCount: cancelled.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    if (cancelled.isEmpty) {
                      return noRequestFound();
                    }
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text('${cancelled.length} Cancelled Requests',
                          style: const TextStyle(
                              color: kSecondaryColor,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w400,
                              fontSize: 14)),
                    );
                  }
                  return RequestCard(
                    name: isPhotographer
                        ? '${cancelled[index - 1].user?.firstName} ${cancelled[index - 1].user?.lastName}'
                        : '${cancelled[index - 1].photographer?.firstName} ${cancelled[index - 1].photographer?.lastName}',
                    location: 'Kathmandu',
                    avatar: isPhotographer
                        ? '${cancelled[index - 1].user?.profilePhoto}'
                        : '${cancelled[index - 1].photographer?.profilePhoto}',
                    time:
                        '${cancelled[index - 1].startDate.hour} : ${cancelled[index - 1].startDate.minute}',
                    date:
                        '${cancelled[index - 1].startDate.year} - ${cancelled[index - 1].startDate.month} - ${cancelled[index - 1].startDate.day}',
                    message: cancelled[index - 1].about,
                    price: 'QAR 1000',
                    isPhotographer: isPhotographer,
                    status: cancelled[index - 1].bookingStatus?.name,
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: isPhotographer
            ? AuthBottomBar(currentIndex: isLoggedin ? 2 : 1)
            : BottomBar(
                currentIndex: 1,
              ));
  }
}
