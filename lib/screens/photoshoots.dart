import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/dashboard_styles.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/widgets/photoshoots/not_found.dart';
import 'package:nyoko/widgets/photoshoots/request_card.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class PhotoshootScreen extends StatelessWidget {
  static const routeName = 'photoshoots';
  const PhotoshootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RefreshController _chatRefreshController =
        RefreshController(initialRefresh: false);
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    bool isLoggedin = Provider.of<Authentication>(context).isAuth;
    Provider.of<BookingP>(context, listen: false).getBookingsBe();
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(
            top: AlignmentConstants.topPadding,
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: SmartRefresher(
          controller: _chatRefreshController,
          onRefresh: () async {
            await Provider.of<BookingP>(context, listen: false).getBookingsBe();
            _chatRefreshController.refreshCompleted();
          },
          child: ContainedTabBarView(
            tabs: const [
              Tab(
                text: 'Active',
              ),
              Tab(
                text: 'Past',
              ),
              Tab(
                text: 'Cancelled',
              ),
            ],
            tabBarProperties: TabBarProperties(
                isScrollable: false,
                labelPadding: const EdgeInsets.symmetric(horizontal: 10),
                height: 50,
                margin: const EdgeInsets.symmetric(
                    vertical: AlignmentConstants.spaceBetweenCards),
                background: Container(
                  decoration: const BoxDecoration(
                    color: ColorConsts.kCardsColor,
                    borderRadius: BorderRadius.all(
                        Radius.circular(AlignmentConstants.borderRadius)),
                  ),
                ),
                padding: EdgeInsets.zero,
                indicatorPadding: EdgeInsets.zero,
                indicatorColor: ColorConsts.kHeadingsAndLogosColor,
                labelColor: ColorConsts.kHeadingsAndLogosColor,
                unselectedLabelColor: ColorConsts.kBodyTextColor,
                indicatorSize: TabBarIndicatorSize.label),
            views: [
              Consumer<BookingP>(builder: (context, BookingP booking, child) {
                return Container(
                  child: ListView.builder(
                    itemCount: booking.pendingBookings.length + 1,
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        if (booking.pendingBookings.isEmpty) {
                          return noRequestFound(1);
                        }
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: AlignmentConstants.spaceBetweenCards),
                          child: Row(
                            children: [
                              Text('(${booking.pendingBookings.length})',
                                  style: DashboardStyles
                                      .pendingRequestsCountStyle()),
                              Text(
                                  ' Pending Requests'
                                      .split(' ')
                                      .map((word) => word.isNotEmpty
                                          ? word.toUpperCase()
                                          : word)
                                      .join(' '),
                                  style:
                                      DashboardStyles.pendingRequestsStyle()),
                            ],
                          ),
                        );
                      }
                      if (booking.pendingBookings.isNotEmpty) {
                        print(
                            booking.pendingBookings[index - 1].startDate.hour);

                        return RequestCard(
                          booking: booking.pendingBookings[index - 1],
                          key: ValueKey(booking.pendingBookings[index - 1].id),
                          name: isPhotographer
                              ? '${booking.pendingBookings[index - 1].user?.firstName}  ${booking.pendingBookings[index - 1].user?.lastName}'
                              : '${booking.pendingBookings[index - 1].photographer?.firstName}  ${booking.pendingBookings[index - 1].photographer?.lastName}',
                          location: booking
                                  .pendingBookings[index - 1].location!.isEmpty
                              ? 'No location'
                              : '${booking.pendingBookings[index - 1].location![0].address}',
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
                          return noRequestFound(2);
                        }
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                              '${booking.completedBookings.length} Past Requests',
                              style: const TextStyle(
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14)),
                        );
                      }
                      return RequestCard(
                        booking: booking.completedBookings[index - 1],
                        key: ValueKey(booking.completedBookings[index - 1].id),
                        name: isPhotographer
                            ? '${booking.completedBookings[index - 1].user?.firstName}  ${booking.completedBookings[index - 1].user?.lastName}'
                            : '${booking.completedBookings[index - 1].photographer?.firstName}  ${booking.completedBookings[index - 1].photographer?.lastName}',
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
                          return noRequestFound(3);
                        }
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                              '${booking.cancelledBookings.length} Cancelled Requests',
                              style: const TextStyle(
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14)),
                        );
                      }
                      return RequestCard(
                        booking: booking.cancelledBookings[index - 1],
                        key: ValueKey(booking.cancelledBookings[index - 1].id),
                        name: isPhotographer
                            ? '${booking.cancelledBookings[index - 1].user?.firstName}  ${booking.cancelledBookings[index - 1].user?.lastName}'
                            : '${booking.cancelledBookings[index - 1].photographer?.firstName}  ${booking.cancelledBookings[index - 1].photographer?.lastName}',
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
                  ),
                );
              })
            ],
          ),
        ),
      ),
    );
  }
}
