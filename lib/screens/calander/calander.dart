import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/availibility.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/widgets/photoshoots/request_card.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_clean_calendar/controllers/clean_calendar_controller.dart';
import 'package:scrollable_clean_calendar/models/day_values_model.dart';
import 'package:scrollable_clean_calendar/scrollable_clean_calendar.dart';
import 'package:scrollable_clean_calendar/utils/enums.dart';
import 'package:table_calendar/table_calendar.dart';

class CalanderScreen extends StatefulWidget {
  static const String routeName = '/calender';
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
  CalendarFormat _calendarFormat = CalendarFormat.month;
  @override
  Widget build(BuildContext context) {
    final CleanCalendarController _calendarController = CleanCalendarController(
        maxDate: DateTime.now().add(const Duration(days: 365)),
        minDate: DateTime.now(),
        rangeMode: selectionMode,
        onDayTapped: (day) {},
        onRangeSelected: (minDate, maxDate) {});
    return Scaffold(
      appBar: AppBar(title: TopBar(title: 'Calender', logedIn: true)),
      body: Container(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: kBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TableCalendar(
                  availableCalendarFormats: const {
                    CalendarFormat.month: 'Month',
                    CalendarFormat.week: 'Week',
                  },

                  pageJumpingEnabled: true,
                  startingDayOfWeek: StartingDayOfWeek.monday,
                  focusedDay: _date,
                  daysOfWeekHeight: 50,
                  rowHeight: 60,
                  headerStyle: HeaderStyle(
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  calendarStyle: CalendarStyle(
                    withinRangeDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    selectedDecoration: BoxDecoration(
                      color: kSecondaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    weekendTextStyle: const TextStyle(
                        color: Colors.white,
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                    weekendDecoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    holidayTextStyle: const TextStyle(
                        color: kSecondaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                    isTodayHighlighted: true,
                    outsideTextStyle: const TextStyle(color: Colors.white),
                    outsideDaysVisible: false,
                    defaultTextStyle: const TextStyle(
                        color: kSecondaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                    outsideDecoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: kSecondaryColor,
                        width: 1,
                      ),
                    ),
                    cellMargin: EdgeInsets.all(2),
                    defaultDecoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    rangeStartDecoration: BoxDecoration(
                      color: kHighlightColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    rangeEndDecoration: BoxDecoration(
                      color: kHighlightColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    rangeHighlightColor: kHighlightColor,
                    selectedTextStyle: const TextStyle(
                        color: Colors.black,
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                    todayTextStyle: const TextStyle(color: Colors.white),
                  ),
                  calendarFormat: _calendarFormat,
                  rangeSelectionMode: RangeSelectionMode.toggledOn,
                  firstDay: DateTime.utc(1900, 10, 16),
                  lastDay: DateTime.utc(2100, 3, 14),
                  //on date tapped show popup for time
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _date = selectedDay;
                    });
                  },

                  onFormatChanged: (format) {
                    if (_calendarFormat != format) {
                      setState(() {
                        _calendarFormat = format;
                      });
                    }
                  },

                  rangeStartDay: _rangeStart,
                  rangeEndDay: _rangeEnd,
                  onHeaderTapped: (DateTime focusedDay) {
                    showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2022),
                    ).then((value) {
                      if (value != null) {
                        setState(() {
                          _date = value;
                        });
                      }
                    });
                  },
                  onDayLongPressed: (selectedDay, focusedDay) => {},
                  selectedDayPredicate: (day) {
                    return isSameDay(_date, day);
                  },
                  onRangeSelected: (start, end, focusedDay) async {
                    setState(() {
                      print(_rangeStart);
                      _rangeStart = start!;
                      _rangeEnd = end ?? start;
                    });
                    if (start != null && end != null) {
                      showMenu(
                        context: context,
                        color: kPrimaryColor,
                        position:
                            //hundered from the position of the tap
                            RelativeRect.fromLTRB(100, 100, 0, 0),
                        items: [
                          PopupMenuItem(
                            child: TextButton(
                              onPressed: () {
                                showCupertinoDialog(
                                  context: context,
                                  builder: (context) {
                                    bool _agree = false;
                                    return CupertinoAlertDialog(
                                      title: Text(
                                        "Set Availability",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 16,
                                        ),
                                      ),
                                      content: Column(
                                        children: [
                                          Text(
                                            "Set your availability for the selected dates",
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 16,
                                            ),
                                          ),
                                          SizedBox(height: 10),
                                          //warning
                                          Text(
                                            "Warning: You will not be able to get any bookings for the selected dates",
                                            style: TextStyle(
                                              color: Colors.red,
                                              fontSize: 16,
                                            ),
                                          ),
                                          SizedBox(height: 10),
                                          //checkbox to agree
                                          Row(
                                            children: [
                                              Checkbox(
                                                value: _agree,
                                                onChanged: (value) {
                                                  setState(() {
                                                    _agree = value!;
                                                  });
                                                },
                                              ),
                                              Text(
                                                "I agree",
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                },
                                                child: Text(
                                                  "Cancel",
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                },
                                                child: Text(
                                                  "Confirm",
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                              child: Text(
                                "Set Availability",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          PopupMenuItem(
                            child: TextButton(
                              onPressed: () {},
                              child: Text(
                                "Show Availability",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                  },
                  daysOfWeekStyle: const DaysOfWeekStyle(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                      ),
                    ),
                    weekdayStyle: TextStyle(color: Colors.white),
                    weekendStyle: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                "Events ${_rangeStart.day}/${_rangeStart.month}/${_rangeStart.year} - ${_rangeEnd.day}/${_rangeEnd.month}/${_rangeEnd.year}",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Consumer<BookingP>(
                builder: (context, BookingP bookingP, child) {
                  List<BookingModel> bookings =
                      bookingP.pendingBookings + bookingP.bookings;

                  //get the bookings between the selected dates
                  bookings = bookings.where((booking) {
                    return booking.startDate.isAfter(_rangeStart.subtract(
                          const Duration(days: 1),
                        )) &&
                        booking.startDate.isBefore(_rangeEnd.add(
                          const Duration(days: 1),
                        ));
                  }).toList();

                  return Column(
                    children: [
                      if (bookings.isEmpty)
                        Center(
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 20),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: kPrimaryColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.hourglass_empty,
                                  color: Colors.white,
                                  size: 50,
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  "No Bookings Found",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  "You have no bookings on this day",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      for (BookingModel booking in bookings)
                        Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          child: RequestCard(
                            name:
                                '${booking.user?.firstName} ${booking.user?.lastName}',
                            location: booking.location![0].address ?? '',
                            time:
                                '${booking.startDate.hour} : ${booking.startDate.minute} - ${booking.endDate.hour} : ${booking.endDate.minute}',
                            date: booking.startDate.day.toString(),
                            avatar: booking.user?.profilePhoto ?? '',
                            status: booking.bookingStatus?.name,
                            price: booking.bookingItemId.price.toString(),
                            message: booking.about,
                            isPhotographer: false,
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
    );
  }
}
