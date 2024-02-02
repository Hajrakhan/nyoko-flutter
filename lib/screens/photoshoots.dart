import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/Shimmer/booking_card.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/tab_bar_properties.dart';
import 'package:nyoko/Utils/styles/dashboard_styles.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/widgets/photoshoots/not_found.dart';
import 'package:nyoko/widgets/photoshoots/request_card.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class PhotoshootScreen extends StatefulWidget {
  static const routeName = 'photoshoots';
  const PhotoshootScreen({super.key});

  @override
  State<PhotoshootScreen> createState() => _PhotoshootScreenState();
}

class _PhotoshootScreenState extends State<PhotoshootScreen> {
  @override
  void initState() {
    print('here');
    Provider.of<BookingP>(context, listen: false).getBookingsBe();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final tabWidth = [
      MediaQuery.of(context).size.width * 0.29,
      MediaQuery.of(context).size.width * 0.28,
      MediaQuery.of(context).size.width * 0.30,
    ];

    final RefreshController chatRefreshController =
        RefreshController(initialRefresh: false);
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();

    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(
            top: AlignmentConstants.topPadding,
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: SmartRefresher(
          controller: chatRefreshController,
          onRefresh: () async {
            await Provider.of<BookingP>(context, listen: false).getBookingsBe();
            chatRefreshController.refreshCompleted();
          },
          child: ContainedTabBarView(
            tabs: [
              SizedBox(
                width: tabWidth[0],
                child: const Tab(
                  text: 'Active',
                ),
              ),
              SizedBox(
                width: tabWidth[1],
                child: const Tab(
                  text: 'Past',
                ),
              ),
              SizedBox(
                width: tabWidth[2],
                child: const Tab(
                  text: 'Cancelled',
                ),
              ),
            ],
            tabBarProperties: tabBarProperties,
            views: [
              Consumer<BookingP>(builder: (context, BookingP booking, child) {
                if (booking.isLoading) {
                  return ListView.builder(
                    itemCount: 3,
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      return shimmerBookingCard(context);
                    },
                  );
                }
                return ListView.builder(
                  itemCount: booking.pendingBookings.length + 1,
                  padding: EdgeInsets.zero,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      if (booking.pendingBookings.isEmpty) {
                        return noRequestFound(1);
                      }

                      return getHeading(booking.pendingBookings.length,
                          ' Active Request${booking.pendingBookings.length > 1 ? 's' : ''}');
                    }
                    if (booking.pendingBookings.isNotEmpty) {
                      return RequestCard(
                        booking: booking.pendingBookings[index - 1],
                        key: ValueKey(booking.pendingBookings[index - 1].id),
                        name: isPhotographer
                            ? '${booking.pendingBookings[index - 1].user?.firstName}  ${booking.pendingBookings[index - 1].user?.lastName}'
                            : '${booking.pendingBookings[index - 1].photographer?.firstName}  ${booking.pendingBookings[index - 1].photographer?.lastName}',
                        location:
                            '${booking.pendingBookings[index - 1].bookingLocation}',
                        avatar: isPhotographer
                            ? '${booking.pendingBookings[index - 1].user?.profilePhoto}'
                            : '${booking.pendingBookings[index - 1].photographer?.profilePhoto}',
                        time: CommonFunctions.formatTime(
                            booking.pendingBookings[index - 1].startDate.hour,
                            booking
                                .pendingBookings[index - 1].startDate.minute),
                        date:
                            '${booking.pendingBookings[index - 1].startDate.year}-${booking.pendingBookings[index - 1].startDate.month}-${booking.pendingBookings[index - 1].startDate.day}',
                        message: booking.pendingBookings[index - 1].about,
                        isPhotographer: isPhotographer,
                        price: '${booking.pendingBookings[index - 1].price}',
                        totalPrices:
                            '${booking.pendingBookings[index - 1].priceindigit}',
                        status: booking
                            .pendingBookings[index - 1].bookingStatus?.name,
                        bookingItem:
                            booking.pendingBookings[index - 1].bookingItemId,
                      );
                    }
                    return Container();
                  },
                );
              }),
              Consumer<BookingP>(builder: (context, BookingP booking, child) {
                if (booking.isLoading) {
                  return ListView.builder(
                    itemCount: 3,
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      return shimmerBookingCard(context);
                    },
                  );
                }
                return ListView.builder(
                  itemCount: booking.completedBookings.length + 1,
                  padding: EdgeInsets.zero,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      if (booking.completedBookings.isEmpty) {
                        return noRequestFound(2);
                      }
                      return getHeading(
                          booking.completedBookings.length, ' Past Requests');
                    }
                    return RequestCard(
                      booking: booking.completedBookings[index - 1],
                      key: ValueKey(booking.completedBookings[index - 1].id),
                      name: isPhotographer
                          ? '${booking.completedBookings[index - 1].user?.firstName}  ${booking.completedBookings[index - 1].user?.lastName}'
                          : '${booking.completedBookings[index - 1].photographer?.firstName}  ${booking.completedBookings[index - 1].photographer?.lastName}',
                      location: booking.completedBookings[index - 1]
                                  .bookingLocation ==
                              ''
                          ? 'No location'
                          : '${booking.completedBookings[index - 1].bookingLocation}',
                      avatar: isPhotographer
                          ? '${booking.completedBookings[index - 1].user?.profilePhoto}'
                          : '${booking.completedBookings[index - 1].photographer?.profilePhoto}',
                      time: CommonFunctions.formatTime(
                          booking.completedBookings[index - 1].startDate.hour,
                          booking
                              .completedBookings[index - 1].startDate.minute),
                      date:
                          '${booking.completedBookings[index - 1].startDate.year} - ${booking.completedBookings[index - 1].startDate.month} - ${booking.completedBookings[index - 1].startDate.day}',
                      message: booking.completedBookings[index - 1].about,
                      price: '${booking.completedBookings[index - 1].price}',
                      totalPrices:
                          '${booking.completedBookings[index - 1].priceindigit}',
                      isPhotographer: isPhotographer,
                      status: booking
                          .completedBookings[index - 1].bookingStatus?.name,
                      bookingItem:
                          booking.completedBookings[index - 1].bookingItemId,
                    );
                  },
                );
              }),
              Consumer<BookingP>(builder: (context, BookingP booking, child) {
                if (booking.isLoading) {
                  return ListView.builder(
                    itemCount: 3,
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      return shimmerBookingCard(context);
                    },
                  );
                }
                return ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: booking.cancelledBookings.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      if (booking.cancelledBookings.isEmpty) {
                        return noRequestFound(3);
                      }
                      return getHeading(booking.cancelledBookings.length,
                          ' Cancelled Requests');
                    }
                    return RequestCard(
                      booking: booking.cancelledBookings[index - 1],
                      key: ValueKey(booking.cancelledBookings[index - 1].id),
                      name: isPhotographer
                          ? '${booking.cancelledBookings[index - 1].user?.firstName}  ${booking.cancelledBookings[index - 1].user?.lastName}'
                          : '${booking.cancelledBookings[index - 1].photographer?.firstName}  ${booking.cancelledBookings[index - 1].photographer?.lastName}',
                      location: booking.cancelledBookings[index - 1]
                                  .bookingLocation ==
                              ''
                          ? 'No location'
                          : '${booking.cancelledBookings[index - 1].bookingLocation}',
                      avatar: isPhotographer
                          ? '${booking.cancelledBookings[index - 1].user?.profilePhoto}'
                          : '${booking.cancelledBookings[index - 1].photographer?.profilePhoto}',
                      time: CommonFunctions.formatTime(
                          booking.cancelledBookings[index - 1].startDate.hour,
                          booking
                              .cancelledBookings[index - 1].startDate.minute),
                      date:
                          '${booking.cancelledBookings[index - 1].startDate.year} - ${booking.cancelledBookings[index - 1].startDate.month} - ${booking.cancelledBookings[index - 1].startDate.day}',
                      message: booking.cancelledBookings[index - 1].about,
                      price: '${booking.cancelledBookings[index - 1].price}',
                      totalPrices:
                          '${booking.cancelledBookings[index - 1].priceindigit}',
                      isPhotographer: isPhotographer,
                      status: booking
                          .cancelledBookings[index - 1].bookingStatus?.name,
                      bookingItem:
                          booking.cancelledBookings[index - 1].bookingItemId,
                    );
                  },
                );
              })
            ],
          ),
        ),
      ),
    );
  }

  Widget getHeading(int length, title) => Padding(
        padding: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        child: Row(
          children: [
            Text('($length)',
                style: DashboardStyles.pendingRequestsCountStyle()),
            Text(
                title
                    .split(' ')
                    .map((word) => word.isNotEmpty ? word.toUpperCase() : word)
                    .join(' '),
                style: DashboardStyles.pendingRequestsStyle()),
          ],
        ),
      );
}
