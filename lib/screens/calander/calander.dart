import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/availibility.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

class CalanderScreen extends StatefulWidget {
  static const String routeName = '/calender';
  const CalanderScreen({super.key});

  @override
  State<CalanderScreen> createState() => _CalanderScreenState();
}

class _CalanderScreenState extends State<CalanderScreen> {
  DateTime _date = DateTime.now();
  DateTime _rangeStart = DateTime.now();
  DateTime _rangeEnd = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TopBar(title: 'NYOKO', logedIn: true)),
      body: Container(
        child: Column(
          children: [
            headingCommon("Calander"),
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: kPrimaryColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: TableCalendar(
                availableCalendarFormats: const {
                  CalendarFormat.month: 'Month',
                  CalendarFormat.week: 'Week',
                },
                eventLoader: (day) =>
                    Provider.of<BookingP>(context, listen: false)
                        .pendingBookings
                        .map((e) => e.toMap())
                        .toList(),
                pageJumpingEnabled: true,
                startingDayOfWeek: StartingDayOfWeek.monday,
                focusedDay: _date,
                calendarFormat: _calendarFormat,
                rangeSelectionMode: RangeSelectionMode.toggledOn,
                firstDay: DateTime.utc(1900, 10, 16),
                lastDay: DateTime.utc(2100, 3, 14),
                //on date tapped show popup for time
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _date = selectedDay;
                  });
                  showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  ).then((value) {
                    if (value != null) {
                      setState(() {
                        _date = DateTime(
                          _date.year,
                          _date.month,
                          _date.day,
                          value.hour,
                          value.minute,
                        );
                      });
                    }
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
                  //select time if range is selected
                  if (start != null && end == null) {
                    await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    ).then((value) {
                      if (value != null) {
                        setState(() {
                          _rangeStart = DateTime(
                            start.year,
                            start.month,
                            start.day,
                            value.hour,
                            value.minute,
                          );
                        });
                      }
                    });
                  }
                  if (end != null && start != null) {
                    await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    ).then((value) {
                      if (value != null) {
                        setState(() {
                          _rangeEnd = DateTime(
                            end!.year,
                            end.month,
                            end.day,
                            value.hour,
                            value.minute,
                          );
                        });
                        showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                backgroundColor: kPrimaryColor,
                                title: const Text('Set Availability'),
                                content: Text(
                                    'By confirming you are not going to be available from ${DateFormat('dd-MM-yyyy hh:mm a').format(_rangeStart)} to ${DateFormat('dd-MM-yyyy hh:mm a').format(_rangeEnd)}'),
                                actions: [
                                  TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      child: const Text('Cancel')),
                                  TextButton(
                                      onPressed: () {
                                        Provider.of<UserP>(context,
                                                listen: false)
                                            .setAvailability(
                                          SetAvailibityModel(
                                            startDate: _rangeStart,
                                            endDate: _rangeEnd,
                                          ),
                                        );
                                        Navigator.of(context).pop();
                                      },
                                      child: const Text('Confirm')),
                                ],
                              );
                            });
                      }
                    });
                  }
                  setState(() {
                    print(_rangeStart);
                    _rangeStart = start!;
                    _rangeEnd = end ?? start;
                  });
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
                calendarStyle: const CalendarStyle(
                  outsideDaysVisible: false,
                  rangeEndDecoration: BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                  rangeStartDecoration: BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                  rangeHighlightColor: kAccentColor,
                  disabledDecoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  tablePadding: EdgeInsets.all(10),
                  weekendTextStyle: TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),
            headingCommon("Events"),
            const SizedBox(height: 20),
            Consumer<BookingP>(
              builder: (context, BookingP bookingP, child) {
                List<BookingModel> bookings =
                    bookingP.pendingBookings + bookingP.upcomingBookings;
                return Expanded(
                  child: ListView.builder(
                    itemCount: bookings.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: kPrimaryColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: ListTile(
                          leading: bookings[index].user!.profilePhoto != ""
                              ? CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: Text(
                                    "${bookings[index].user!.firstName![0]}${bookings[index].user!.lastName![0]}",
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                )
                              : Text(
                                  "${bookings[index].user!.firstName![0]}${bookings[index].user!.lastName![0]}",
                                  style: const TextStyle(color: Colors.black),
                                ),
                          title: Text.rich(
                            TextSpan(
                              text: "Booking With ",
                              style: const TextStyle(color: Colors.white),
                              children: [
                                TextSpan(
                                  text:
                                      "${bookings[index].user!.firstName} ${bookings[index].user!.lastName}",
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          subtitle: Text(
                            "${bookings[index].startDate.day} ${DateFormat.MMM().format(bookings[index].startDate)} ${bookings[index].startDate.year} ${bookings[index].startDate.hour}:${bookings[index].startDate.minute}",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
