import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card_web.dart';
import 'package:table_calendar/table_calendar.dart';

class CalenderScreen extends StatefulWidget {
  const CalenderScreen({super.key});

  @override
  State<CalenderScreen> createState() => _CalenderScreenState();
}

class _CalenderScreenState extends State<CalenderScreen> {
  PhotoshootController photoshootController = Get.put(PhotoshootController());

  DateTime? start = DateTime.now();
  DateTime? end = DateTime.now();
  bool selectionMode = false;
  DateTime _date = DateTime.now();
  DateTime _rangeStart = DateTime.now();
  DateTime _rangeEnd = DateTime.now();
  final CalendarFormat _calendarFormat = CalendarFormat.month;
  final yourScrollController = ScrollController();

  @override
  void initState() {
    photoshootController.getBookingsBe();

    setState(() {
      _date = DateTime.now();
      _rangeStart = DateTime.now();

      _rangeEnd = DateTime.now();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return web(context);
      } else {
        return app(context);
      }
    });
  }

  Widget web(context) {
    double width1 = MediaQuery.of(context).size.width * 0.41;
    double width2 = MediaQuery.of(context).size.width * 0.38;
    return Scaffold(
        appBar: MyAppBar(),
        body: Container(
          padding: EdgeInsets.only(
            top: 40,
            left: AlignmentConstants.getHorizontalPaddingWeb(context),
            right: AlignmentConstants.getHorizontalPaddingWeb(context),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RawScrollbar(
                thumbColor: ColorConsts.kCardsColor,
                radius: Radius.circular(20),
                thumbVisibility: true,
                controller: yourScrollController,
                thickness: 10,
                trackVisibility: true,
                child: SingleChildScrollView(
                  controller: yourScrollController,
                  child: Container(
                    padding: EdgeInsets.only(right: 20),
                    width: width1,
                    child: bookingsSection(true),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 0.2,
                height: MediaQuery.of(context).size.height * 0.8,
                color: ColorConsts.kBodyTextColor,
              ),
              Container(
                padding: const EdgeInsets.only(top: 20),
                width: width2,
                child: calender(),
              )
            ],
          ),
        ));
  }

  Widget app(context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
              top: AlignmentConstants.topPadding,
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReusedWidgets.topBar(title: "Calender"),
              const SizedBox(height: 10),
              calender(),
              const SizedBox(height: 20),
              bookingsSection(false),
              AlignmentConstants().bottomPaddingConst(context)
            ],
          ),
        ),
      ),
    );
  }

  Widget bookingsSection(isWeb) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (CommonFunctions.compareDateOnly(_rangeStart, _rangeEnd))
          Text("Bookings on ${DateFormat.yMMMMd().format(_rangeStart)}",
              style: isWeb ? WebStyles.h30Bold() : AppStyles.bodyBold()),
        if (!CommonFunctions.compareDateOnly(_rangeStart, _rangeEnd))
          Text(
              "Bookings from ${DateFormat.yMMMMd().format(_rangeStart)} to ${DateFormat.yMMMMd().format(_rangeEnd)}",
              style: isWeb ? WebStyles.h30Bold() : AppStyles.bodyBold()),
        SizedBox(height: isWeb ? 20 : 0),
        getBookingsList(isWeb)
      ],
    );
  }

  Widget calender() {
    return Container(
      height: 380,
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
          for (var booking in photoshootController.pendingBookings) {
            if (booking.startDate!.day == day.day &&
                booking.startDate!.month == day.month &&
                booking.startDate!.year == day.year) {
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
                  margin:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: ColorConsts.kCancelButtonColor.withOpacity(0.22),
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
            // color: ColorConsts.kHeadingsAndLogosColor,
            color: ColorConsts.kAcceptButtonColor,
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
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: ColorConsts.kCancelButtonColor.withOpacity(0.22),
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
            _date = start!;
            _rangeEnd = end ?? start;
          });
        },
        daysOfWeekStyle: DaysOfWeekStyle(
          dowTextFormatter: (date, locale) {
            return DateFormat.E(locale).format(date).substring(0, 1);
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
    );
  }

  Widget getBookingsList(isWeb) {
    // Consumer<BookingP>(
    //   builder: (context, BookingP bookingP, child) {
    List<BookingModel> bookings = photoshootController.pendingBookings;
    bookings = bookings.where((booking) {
      DateTime bookingDate = DateTime(booking.startDate!.year,
          booking.startDate!.month, booking.startDate!.day);
      DateTime rangeStartedNew =
          DateTime(_rangeStart.year, _rangeStart.month, _rangeStart.day);
      DateTime rangeEndNew =
          DateTime(_rangeEnd.year, _rangeEnd.month, _rangeEnd.day);

      return bookingDate
              .isAfter(rangeStartedNew.subtract(const Duration(days: 1))) &&
          bookingDate.isBefore(rangeEndNew.add(const Duration(days: 1)));
    }).toList();

    bookings.sort((a, b) => a.startDate!.compareTo(b.startDate!));
    return Column(
      children: [
        if (bookings.isEmpty)
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height * 0.22,
              margin: EdgeInsets.symmetric(
                  vertical:
                      isWeb ? MediaQuery.of(context).size.height * 0.146 : 20),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "No Bookings Found",
                    style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    CommonFunctions.compareDateOnly(_rangeStart, _rangeEnd)
                        ? "You currently don’t have any bookings on selected date"
                        : "You currently don’t have any bookings on selected date range",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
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
            child: isWeb
                ? RequestCardWeb(
                    booking: booking,
                    name: booking.user != null
                        ? '${booking.user!.firstName}  ${booking.user!.lastName}'
                        : "",
                    location: booking.bookingLocation == ''
                        ? 'No location'
                        : '${booking.bookingLocation}',
                    totalPrices: '${booking.priceindigit}',
                    avatar: booking.user == null
                        ? null
                        : booking.user!.profilePhoto ?? null,
                    time: CommonFunctions.formatTime(
                        booking.startDate!.hour, booking.startDate!.minute),
                    date: DateFormat('dd-MM-yyyy').format(booking.startDate!),
                    message: booking.about!,
                    price: booking.price ?? "",
                    isPhotographer: true,
                    status: booking.bookingStatus!.name,
                    bookingItem: booking.bookingItemId,
                  )
                : RequestCard().view(
                    context: context,
                    booking: booking,
                    name: booking.user != null
                        ? '${booking.user!.firstName}  ${booking.user!.lastName}'
                        : "",
                    location: booking.bookingLocation == ''
                        ? 'No location'
                        : '${booking.bookingLocation}',
                    totalPrices: '${booking.priceindigit}',
                    avatar: booking.user == null
                        ? 'https://via.placeholder.com/150'
                        : booking.user!.profilePhoto ??
                            'https://via.placeholder.com/150',
                    time: CommonFunctions.formatTime(
                        booking.startDate!.hour, booking.startDate!.minute),
                    date: DateFormat('dd-MM-yyyy').format(booking.startDate!),
                    message: booking.about!,
                    price: booking.price ?? "",
                    isPhotographer: true,
                    status: booking.bookingStatus!.name,
                    bookingItem: booking.bookingItemId,
                  ),
          )
      ],
    );
  }
}
