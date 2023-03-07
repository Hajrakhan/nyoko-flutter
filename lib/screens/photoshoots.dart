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
                  bottom: 20, top: 20, left: 20, right: 20),
              background: Container(
                decoration: const BoxDecoration(
                  color: kInputFieldColor,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
              indicatorColor: kSecondaryColor,
              labelColor: kSecondaryColor,
              unselectedLabelColor: Colors.white,
              indicatorSize: TabBarIndicatorSize.label),
          views: [
            Consumer<BookingP>(builder: (context, BookingP booking, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView.builder(
                  itemCount: booking.bookings.length + 1,
                  itemBuilder: (context, index) {
                    const List<String> list = <String>[
                      'Sort by date',
                      'Sort by -date',
                      'Sort by price',
                    ];
                    String dropdownValue = list.first;
                    if (index == 0) {
                      if (booking.bookings.isEmpty) {
                        return noRequestFound();
                      }
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Text('${booking.bookings.length} Booking  Requests',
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
                    //String date = DateTime.parse(booking.bookings[index - 1].startDate!.year!).toString();
                    return RequestCard(
                      booking: booking.bookings[index - 1],
                      key: ValueKey(booking.bookings[index - 1].id),
                      name: isPhotographer
                          ? '${booking.bookings[index - 1].user?.firstName} ${booking.bookings[index - 1].user?.lastName}'
                          : '${booking.bookings[index - 1].photographer?.firstName} ${booking.bookings[index - 1].photographer?.lastName}',
                      location: booking.bookings[index - 1].location!.isEmpty
                          ? 'No location'
                          : '${booking.bookings[index - 1].location![0].address}',
                      avatar: isPhotographer
                          ? '${booking.bookings[index - 1].user?.profilePhoto}'
                          : '${booking.bookings[index - 1].photographer?.profilePhoto}',
                      time:
                          '${booking.bookings[index - 1].startDate.hour} : ${booking.bookings[index - 1].startDate.minute}',
                      date:
                          '${booking.bookings[index - 1].startDate.year} - ${booking.bookings[index - 1].startDate.month} - ${booking.bookings[index - 1].startDate.day}',
                      message: booking.bookings[index - 1].about,
                      price:
                          '${booking.bookings[index - 1].bookingItemId.price}',
                      isPhotographer: isPhotographer,
                      status: booking.bookings[index - 1].bookingStatus?.name,
                      bookingItem: booking.bookings[index - 1].bookingItemId,
                    );
                  },
                ),
              );
            }),
            Consumer<BookingP>(builder: (context, BookingP booking, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView.builder(
                  itemCount: booking.pendingBookings.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      if (booking.pendingBookings.isEmpty) {
                        return noRequestFound();
                      }
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                            '${booking.pendingBookings.length} Panding Requests',
                            style: TextStyle(
                                color: kSecondaryColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w400,
                                fontSize: 14)),
                      );
                    }
                    if (booking.pendingBookings.isNotEmpty) {
                      return RequestCard(
                        booking: booking.pendingBookings[index - 1],
                        key: ValueKey(booking.pendingBookings[index - 1].id),
                        name: isPhotographer
                            ? '${booking.pendingBookings[index - 1].user?.firstName} ${booking.pendingBookings[index - 1].user?.lastName}'
                            : '${booking.pendingBookings[index - 1].photographer?.firstName} ${booking.pendingBookings[index - 1].photographer?.lastName}',
                        location: booking
                                .pendingBookings[index - 1].location!.isEmpty
                            ? 'No location'
                            : '${booking.pendingBookings[index - 1].location![0].address}',
                        avatar: isPhotographer
                            ? '${booking.pendingBookings[index - 1].user?.profilePhoto}'
                            : '${booking.pendingBookings[index - 1].photographer?.profilePhoto}',
                        time:
                            '${booking.pendingBookings[index - 1].startDate.hour} : ${booking.pendingBookings[index - 1].startDate.minute}',
                        date:
                            '${booking.pendingBookings[index - 1].startDate.year} - ${booking.pendingBookings[index - 1].startDate.month} - ${booking.pendingBookings[index - 1].startDate.day}',
                        message: booking.pendingBookings[index - 1].about,
                        isPhotographer: isPhotographer,
                        price:
                            '${booking.pendingBookings[index - 1].bookingItemId.price}',
                        status: booking
                            .pendingBookings[index - 1].bookingStatus?.name,
                        bookingItem:
                            booking.pendingBookings[index - 1].bookingItemId,
                      );
                    }
                    return Container();
                  },
                ),
              );
            }),
            Consumer<BookingP>(builder: (context, BookingP booking, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView.builder(
                  itemCount: booking.upcomingBookings.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      if (booking.upcomingBookings.isEmpty) {
                        return noRequestFound();
                      }
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                            '${booking.upcomingBookings.length} Upcomming Requests',
                            style: TextStyle(
                                color: kSecondaryColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w400,
                                fontSize: 14)),
                      );
                    }
                    if (booking.upcomingBookings.isNotEmpty) {
                      return RequestCard(
                        booking: booking.upcomingBookings[index - 1],
                        key: ValueKey(booking.upcomingBookings[index - 1].id),
                        name: isPhotographer
                            ? '${booking.upcomingBookings[index - 1].user?.firstName} ${booking.upcomingBookings[index - 1].user?.lastName}'
                            : '${booking.upcomingBookings[index - 1].photographer?.firstName} ${booking.upcomingBookings[index - 1].photographer?.lastName}',
                        location: booking
                                .upcomingBookings[index - 1].location!.isEmpty
                            ? 'No location'
                            : '${booking.upcomingBookings[index - 1].location![0].address}',
                        avatar: isPhotographer
                            ? '${booking.upcomingBookings[index - 1].user?.profilePhoto}'
                            : '${booking.upcomingBookings[index - 1].photographer?.profilePhoto}',
                        time:
                            '${booking.upcomingBookings[index - 1].startDate.hour} : ${booking.upcomingBookings[index - 1].startDate.minute}',
                        date:
                            '${booking.upcomingBookings[index - 1].startDate.year} - ${booking.upcomingBookings[index - 1].startDate.month} - ${booking.upcomingBookings[index - 1].startDate.day}',
                        message: booking.upcomingBookings[index - 1].about,
                        price:
                            '${booking.upcomingBookings[index - 1].bookingItemId.price}',
                        isPhotographer: isPhotographer,
                        status: booking
                            .upcomingBookings[index - 1].bookingStatus?.name,
                        bookingItem:
                            booking.upcomingBookings[index - 1].bookingItemId,
                      );
                    } else {
                      return noRequestFound();
                    }
                  },
                ),
              );
            }),
            Consumer<BookingP>(builder: (context, BookingP booking, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView.builder(
                  itemCount: booking.completedBookings.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      if (booking.completedBookings.isEmpty) {
                        return noRequestFound();
                      }
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                            '${booking.completedBookings.length} Past Requests',
                            style: TextStyle(
                                color: kSecondaryColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w400,
                                fontSize: 14)),
                      );
                    }
                    return RequestCard(
                      booking: booking.completedBookings[index - 1],
                      key: ValueKey(booking.completedBookings[index - 1].id),
                      name: isPhotographer
                          ? '${booking.completedBookings[index - 1].user?.firstName} ${booking.completedBookings[index - 1].user?.lastName}'
                          : '${booking.completedBookings[index - 1].photographer?.firstName} ${booking.completedBookings[index - 1].photographer?.lastName}',
                      location: booking
                              .completedBookings[index - 1].location!.isEmpty
                          ? 'No location'
                          : '${booking.completedBookings[index - 1].location![0].address}',
                      avatar: isPhotographer
                          ? '${booking.completedBookings[index - 1].user?.profilePhoto}'
                          : '${booking.completedBookings[index - 1].photographer?.profilePhoto}',
                      time:
                          '${booking.completedBookings[index - 1].startDate.hour} : ${booking.completedBookings[index - 1].startDate.minute}',
                      date:
                          '${booking.completedBookings[index - 1].startDate.year} - ${booking.completedBookings[index - 1].startDate.month} - ${booking.completedBookings[index - 1].startDate.day}',
                      message: booking.completedBookings[index - 1].about,
                      price:
                          '${booking.completedBookings[index - 1].bookingItemId.price}',
                      isPhotographer: isPhotographer,
                      status: booking
                          .completedBookings[index - 1].bookingStatus?.name,
                      bookingItem:
                          booking.completedBookings[index - 1].bookingItemId,
                    );
                  },
                ),
              );
            }),
            Consumer<BookingP>(builder: (context, BookingP booking, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView.builder(
                  itemCount: booking.cancelledBookings.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      if (booking.cancelledBookings.isEmpty) {
                        return noRequestFound();
                      }
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                            '${booking.cancelledBookings.length} Cancelled Requests',
                            style: const TextStyle(
                                color: kSecondaryColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w400,
                                fontSize: 14)),
                      );
                    }
                    return RequestCard(
                      booking: booking.cancelledBookings[index - 1],
                      key: ValueKey(booking.cancelledBookings[index - 1].id),
                      name: isPhotographer
                          ? '${booking.cancelledBookings[index - 1].user?.firstName} ${booking.cancelledBookings[index - 1].user?.lastName}'
                          : '${booking.cancelledBookings[index - 1].photographer?.firstName} ${booking.cancelledBookings[index - 1].photographer?.lastName}',
                      location: booking
                              .cancelledBookings[index - 1].location!.isEmpty
                          ? 'No location'
                          : '${booking.cancelledBookings[index - 1].location![0].address}',
                      avatar: isPhotographer
                          ? '${booking.cancelledBookings[index - 1].user?.profilePhoto}'
                          : '${booking.cancelledBookings[index - 1].photographer?.profilePhoto}',
                      time:
                          '${booking.cancelledBookings[index - 1].startDate.hour} : ${booking.cancelledBookings[index - 1].startDate.minute}',
                      date:
                          '${booking.cancelledBookings[index - 1].startDate.year} - ${booking.cancelledBookings[index - 1].startDate.month} - ${booking.cancelledBookings[index - 1].startDate.day}',
                      message: booking.cancelledBookings[index - 1].about,
                      price:
                          '${booking.cancelledBookings[index - 1].bookingItemId.price}',
                      isPhotographer: isPhotographer,
                      status: booking
                          .cancelledBookings[index - 1].bookingStatus?.name,
                      bookingItem:
                          booking.cancelledBookings[index - 1].bookingItemId,
                    );
                  },
                ),
              );
            })
          ],
        ),
        bottomNavigationBar: isPhotographer
            ? AuthBottomBar(currentIndex: isLoggedin ? 2 : 1)
            : BottomBar(
                currentIndex: 1,
              ));
  }
}
