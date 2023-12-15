import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/widgets/photoshoots/request_card.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

class CalanderScreen extends StatefulWidget {
  static const String routeName = 'calender';
  const CalanderScreen({super.key});

  @override
  State<CalanderScreen> createState() => _CalanderScreenState();
}

class _CalanderScreenState extends State<CalanderScreen> {
  DateTime? start = DateTime.now();
  DateTime? end = DateTime.now();
  bool selectionMode = false;
  DateTime _date = DateTime.now();
  DateTime _rangeStart = DateTime.now();
  DateTime _rangeEnd = DateTime.now();
  final CalendarFormat _calendarFormat = CalendarFormat.month;
  @override
  void didChangeDependencies() {
    //reset all the settings
    setState(() {
      _date = DateTime.now();
      _rangeStart = DateTime.now();
      _rangeEnd = DateTime.now();
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    List<BookingModel> bookings =
        Provider.of<BookingP>(context).pendingBookings;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: ColorConsts.kCardsColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TableCalendar(
                    availableCalendarFormats: const {
                      CalendarFormat.month: 'Month',
                    },
                    pageJumpingEnabled: true,
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    focusedDay: _date,
                    daysOfWeekHeight: 40,
                    rowHeight: 40,
                    daysOfWeekVisible: true,
                    headerVisible: true,
                    eventLoader: (day) {
                      var events = <Widget>[];
                      for (var booking in bookings) {
                        if (booking.startDate.day == day.day &&
                            booking.startDate.month == day.month &&
                            booking.startDate.year == day.year) {
                          //if current day in between the selected range
                          if (day.isAfter(_rangeStart.subtract(
                                const Duration(days: 1),
                              )) &&
                              day.isBefore(_rangeEnd.add(
                                const Duration(days: 1),
                              ))) {
                            continue;
                          } else {
                            events.add(Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: ColorConsts.kCancelButtonColor
                                    .withOpacity(0.22),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: ColorConsts.kCancelButtonColor,
                                  width: 1,
                                ),
                              ),
                              width: 5,
                              height: 5,
                            ));
                          }
                        }
                      }
                      return events;
                    },
                    headerStyle: HeaderStyle(
                      titleCentered: true,
                      formatButtonVisible: false,
                      headerMargin: const EdgeInsets.only(bottom: 10),
                      titleTextStyle: const TextStyle(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      leftChevronIcon: const Icon(
                        Icons.chevron_left,
                        size: 30,
                        color: ColorConsts.kHeadingsAndLogosColor,
                      ),
                      rightChevronIcon: const Icon(
                        Icons.chevron_right,
                        size: 30,
                        color: ColorConsts.kHeadingsAndLogosColor,
                      ),
                      leftChevronMargin: const EdgeInsets.only(right: 21),
                      rightChevronMargin: const EdgeInsets.only(left: 20),
                      decoration: BoxDecoration(
                        color: ColorConsts.kCardsColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    calendarStyle: CalendarStyle(
                      rowDecoration: const BoxDecoration(
                        color: ColorConsts.kCardsColor,
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                        backgroundBlendMode: BlendMode.darken,
                      ),
                      markersMaxCount: 6,
                      markersAutoAligned: true,
                      markerSizeScale: 0.2,
                      markerDecoration: const BoxDecoration(
                        color: ColorConsts.kCancelButtonColor,
                        shape: BoxShape.circle,
                      ),
                      markerMargin: const EdgeInsets.symmetric(horizontal: 6),
                      markersAlignment: Alignment.topRight,
                      markersOffset: const PositionedOffset(top: 10, end: 10),
                      withinRangeDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      selectedDecoration: BoxDecoration(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      weekendTextStyle: const TextStyle(
                          color: ColorConsts.otherGrey,
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                      weekendDecoration: BoxDecoration(
                        color: ColorConsts.kCardsColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      holidayTextStyle: const TextStyle(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      isTodayHighlighted: false,
                      outsideTextStyle: const TextStyle(color: Colors.white),
                      outsideDaysVisible: false,
                      defaultTextStyle: const TextStyle(
                        color: ColorConsts.otherGrey,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      outsideDecoration: BoxDecoration(
                        color: ColorConsts.kCardsColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: ColorConsts.kHeadingsAndLogosColor,
                          width: 1,
                        ),
                      ),
                      cellMargin: const EdgeInsets.all(2),
                      defaultDecoration: BoxDecoration(
                        color: ColorConsts.kCardsColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      rangeStartDecoration: BoxDecoration(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      rangeStartTextStyle: const TextStyle(
                        color: ColorConsts.kBackgroundColor,
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      rangeEndDecoration: BoxDecoration(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      withinRangeTextStyle: const TextStyle(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      rangeEndTextStyle: const TextStyle(
                        color: ColorConsts.kBackgroundColor,
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      rangeHighlightColor: ColorConsts.otherGrey,
                      selectedTextStyle: const TextStyle(
                          color: ColorConsts.kBackgroundColor,
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                      todayTextStyle: const TextStyle(color: Colors.white),
                    ),
                    calendarBuilders: CalendarBuilders(
                      markerBuilder: (context, day, events) {
                        if (events.isNotEmpty) {
                          return Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: ColorConsts.kCancelButtonColor
                                  .withOpacity(0.22),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ColorConsts.kCancelButtonColor,
                                width: 1,
                              ),
                            ),
                            width: 5,
                            height: 5,
                          );
                        }
                        return Container();
                      },
                    ),
                    calendarFormat: _calendarFormat,
                    rangeSelectionMode: RangeSelectionMode.toggledOn,
                    firstDay: DateTime.utc(1900, 10, 16),
                    lastDay: DateTime.utc(2100, 3, 14),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _date = selectedDay;
                      });
                    },
                    rangeStartDay: _rangeStart,
                    rangeEndDay: _rangeEnd,
                    onDayLongPressed: (selectedDay, focusedDay) => {},
                    selectedDayPredicate: (day) {
                      return isSameDay(_date, day);
                    },
                    onRangeSelected: (start, end, focusedDay) async {
                      setState(() {
                        _rangeStart = start!;
                        _rangeEnd = end ?? start;
                      });
                    },
                    daysOfWeekStyle: DaysOfWeekStyle(
                      dowTextFormatter: (date, locale) {
                        return DateFormat.E(locale)
                            .format(date)
                            .substring(0, 1);
                      },
                      decoration: const BoxDecoration(
                        color: ColorConsts.kCardsColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                      ),
                      weekdayStyle: const TextStyle(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      weekendStyle: const TextStyle(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                if (_rangeStart == _rangeEnd && _date == _rangeStart)
                  const Text(
                    "Your Bookings",
                    style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (_rangeStart == _rangeEnd && _date != _rangeStart)
                  Text(
                    "Bookings on ${DateFormat.yMMMMd().format(_rangeStart)}",
                    style: const TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (_rangeStart != _rangeEnd)
                  Text(
                    "Bookings from ${DateFormat.yMMMMd().format(_rangeStart)} to ${DateFormat.yMMMMd().format(_rangeEnd)}",
                    style: const TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const SizedBox(height: 20),
                Consumer<BookingP>(
                  builder: (context, BookingP bookingP, child) {
                    List<BookingModel> bookings = bookingP.pendingBookings;
                    bookings = bookings.where((booking) {
                      DateTime bookingDate = DateTime(booking.startDate.year,
                          booking.startDate.month, booking.startDate.day);

                      if (booking.id == 246) {
                        print('start date is ');
                        print(booking.startDate);
                        print('end date is ');
                        print(booking.endDate);
                        print('raange start is ');
                        print(_rangeStart);
                        print('raange end is ');
                        print(_rangeStart.subtract(Duration(days: 1)));
                        print(_rangeEnd);
                        print(bookingDate
                            .isAfter(_rangeStart.subtract(Duration(days: 1))));
                        print('nbext is');
                        print(bookingDate.isAfter(
                                _rangeStart.subtract(Duration(days: 1))) &&
                            bookingDate
                                .isBefore(_rangeEnd.add(Duration(days: 1))));
                      }

                      return bookingDate.isAfter(
                              _rangeStart.subtract(Duration(days: 1))) &&
                          bookingDate
                              .isBefore(_rangeEnd.add(Duration(days: 1)));
                    }).toList();

                    //if current day is selected show all the bookings
                    // if (_rangeStart.day == _rangeEnd.day &&
                    //     _date.day == _rangeStart.day) {
                    //   bookings = bookingP.pendingBookings;
                    // } else {
                    //   if (_rangeStart.day == _rangeEnd.day) {
                    //     bookings = bookingP.pendingBookings
                    //         .where((booking) =>
                    //             booking.startDate.day == _rangeStart.day)
                    //         .toList();
                    //   } else if (_rangeStart.day != _rangeEnd.day) {
                    //     bookings = bookingP.pendingBookings
                    //         .where((booking) =>
                    //             booking.startDate.day >= _rangeStart.day &&
                    //             booking.startDate.day <= _rangeEnd.day)
                    //         .toList();
                    //   } else {
                    //     bookings = [];
                    //   }
                    // }
                    bookings.sort((a, b) => a.startDate.compareTo(b.startDate));
                    return Column(
                      children: [
                        if (bookings.isEmpty)
                          Center(
                            child: Container(
                              width: MediaQuery.of(context).size.width,
                              height: 200,
                              margin: const EdgeInsets.symmetric(vertical: 20),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: ColorConsts.kCardsColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(height: 10),
                                  Text(
                                    "No Bookings Found",
                                    style: TextStyle(
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    "You currently don’t have any bookings.",
                                    style: TextStyle(
                                      color: ColorConsts.kBodyTextColor,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        for (BookingModel booking in bookings)
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            child: RequestCard(
                              booking: booking,
                              key: ValueKey(booking.id),
                              name:
                                  '${booking.user!.firstName}  ${booking.user!.lastName}',
                              location: booking.bookingLocation == ''
                                  ? 'No location'
                                  : '${booking.bookingLocation}',
                              totalPrices: '${booking.priceindigit}',
                              avatar: booking.user!.profilePhoto ??
                                  'https://via.placeholder.com/150',
                              time: CommonFunctions.formatTime(
                                  booking.startDate.hour,
                                  booking.startDate.minute),
                              date:
                                  '${booking.startDate.year}-${booking.startDate.month}-${booking.startDate.day}',
                              message: booking.about,
                              price: booking.bookingItemId?.price ?? "",
                              isPhotographer: true,
                              status: booking.bookingStatus?.name,
                              bookingItem: booking.bookingItemId,
                            ),
                          )
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
