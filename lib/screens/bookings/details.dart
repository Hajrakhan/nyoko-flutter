import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/bookings/map.dart';
import 'package:nyoko/screens/bookings/widgets/timerangepick.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class BookingDetailScreen extends StatefulWidget {
  static const routeName = '/booking-details';
  final int id;
  DateTime startDateTime;
  DateTime endDateTime;
  String? location;
  List<int>? packagesonSearch;
  final String reviewdata;
  final Future<PhotographerFullProfile> photographerFUllProfile;
  BookingDetailScreen(
      {Key? key,
      required this.id,
      required this.startDateTime,
      required this.endDateTime,
      this.location,
      this.packagesonSearch,
      this.reviewdata = '0.0 (0 reviews)',
      required this.photographerFUllProfile})
      : super(key: key);

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  DateTime startDateTime = DateTime.now();
  DateTime endDateTime = DateTime.now().add(const Duration(hours: 1));
  late Future<PhotographerFullProfile> photographerFUllProfile;
  var _selectedPkg;
  final TextEditingController _descriptionController = TextEditingController();
  String location = 'Select Location';
  bool invalidDate = false;
  bool invalidPackage = false;
  bool invalidLocation = false;
  //form key
  final _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    photographerFUllProfile = Future.value(widget.photographerFUllProfile);
    startDateTime = startDateTime;
    endDateTime = endDateTime;
    location = widget.location ?? 'Select Location';
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Future<String> currency = Provider.of<UserP>(context).getCurrency();
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder(
              future: photographerFUllProfile,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Container(
                    padding: const EdgeInsets.all(27),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage:
                              NetworkImage(snapshot.data?.profilePhoto ?? ''),
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        //<Packagename>:Bold Photoshoot with <Photographer Firstname  + LastName>:Bold. hint: use Richtext
                        Flexible(
                          child: RichText(
                            text: TextSpan(
                              text: _selectedPkg?.name ?? 'Select a',
                              style: TextStyle(
                                fontSize: 15,
                                fontFamily: kFontFamily,
                                fontWeight: _selectedPkg?.name == null
                                    ? FontWeight.w400
                                    : FontWeight.w600,
                                color: _selectedPkg?.name == null
                                    ? ColorConsts.kBodyTextColor
                                    : ColorConsts.kHeadingsAndLogosColor,
                              ),
                              children: [
                                const TextSpan(
                                  text: ' Photoshoot with ',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w400,
                                    color: ColorConsts.kBodyTextColor,
                                  ),
                                ),
                                const TextSpan(
                                  text: '\n',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w400,
                                    color: ColorConsts.kBodyTextColor,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      '${snapshot.data?.firstName ?? ''} ${snapshot.data?.lastName ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w600,
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  return Container(
                    width: double.infinity,
                    height: 200,
                    color: Colors.grey,
                  );
                }
              },
            ),
            //devider with padding
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(
                thickness: 1,
                color: ColorConsts.kBodyTextColor,
              ),
            ),
            const SizedBox(height: 50),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FutureBuilder(
                    future: photographerFUllProfile,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Text(
                          'Starting at ${snapshot.data?.bookingItems?.first.price}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }
                      return const Text(
                        'Starting at 0.0',
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder(
                    future: photographerFUllProfile,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: ColorConsts.kPendingButtonColor,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${snapshot.data?.totalRating} (${snapshot.data?.totalReviews})',
                              style: const TextStyle(
                                fontSize: 14,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        );
                      } else {
                        return const Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: ColorConsts.kHeadingsAndLogosColor,
                            ),
                            SizedBox(width: 5),
                            Text(
                              '0.0 (0 reviews)',
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 27),
            if (invalidDate)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: InfoWidget(
                  content:
                      'The time difference between the start and end time must be greater than 1 hour',
                  type: 'error',
                ),
              ),
            if (invalidPackage)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: InfoWidget(
                  content: 'Please select a package',
                  type: 'error',
                ),
              ),
            if (invalidLocation)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: InfoWidget(
                  content: 'Please select a location',
                  type: 'error',
                ),
              ),
            const SizedBox(height: 10),

            // first section for date and time picker with package
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                border: Border.all(
                  color: ColorConsts.kBodyTextColor,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("DATE",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: ColorConsts.kBodyTextColor,
                                        fontWeight: FontWeight.w600,
                                      )),
                                  Icon(
                                    Icons.date_range_outlined,
                                    size: 11,
                                    color: ColorConsts.kBodyTextColor,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: () => {
                                  showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime.now(),
                                      lastDate: DateTime(2050),
                                      initialEntryMode:
                                          DatePickerEntryMode.calendar,
                                      builder: (context, child) {
                                        return Theme(
                                          data: Theme.of(context).copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                              onSurface: ColorConsts
                                                  .kBodyTextColor, // body text color
                                            ),
                                            textButtonTheme:
                                                TextButtonThemeData(
                                              style: TextButton.styleFrom(
                                                foregroundColor: Colors
                                                    .blue, // button text color
                                              ),
                                            ),
                                          ),
                                          child: child!,
                                        );
                                      }

                                      //avoid selecting past dates
                                      ).then((value) {
                                    setState(() {
                                      startDateTime = value!;
                                    });
                                  })
                                },
                                child: Text(
                                    '${dateTimeConverterWhole(startDateTime, round: true, dateOnly: true)} ',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      fontWeight: FontWeight.w600,
                                    )),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          width: 1,
                          height: 60,
                          color: ColorConsts.kBodyTextColor,
                        ),
                        Expanded(
                          child: FutureBuilder(
                              future: photographerFUllProfile,
                              builder: (context, snapshot) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                      top: 10, bottom: 10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text("TIME",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color:
                                                    ColorConsts.kBodyTextColor,
                                                fontWeight: FontWeight.w600,
                                              )),
                                          Icon(
                                            Icons.access_time,
                                            size: 11,
                                            color: ColorConsts.kBodyTextColor,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      GestureDetector(
                                        onTap: (() => {
                                              showDialog(
                                                useSafeArea: true,
                                                context: context,
                                                barrierColor: Colors.black
                                                    .withOpacity(0.9),
                                                builder: (context) {
                                                  //make the startDateTime and endDateTime to be the same day and on 12:00 am
                                                  startDateTime = DateTime(
                                                      startDateTime.year,
                                                      startDateTime.month,
                                                      startDateTime.day,
                                                      0,
                                                      00);
                                                  endDateTime = DateTime(
                                                      startDateTime.year,
                                                      startDateTime.month,
                                                      startDateTime.day,
                                                      0,
                                                      00);
                                                  List<BusyHours> busyHours =
                                                      [];

                                                  if (snapshot.hasData) {
                                                    busyHours = snapshot
                                                            .data!.busyHours ??
                                                        [];
                                                  }

                                                  List<DateTime> busyHoursList =
                                                      [];

                                                  for (var i = 0;
                                                      i < busyHours.length;
                                                      i++) {
                                                    DateTime
                                                        currentStartDateTime =
                                                        busyHours[i]
                                                            .startDateTime;
                                                    DateTime
                                                        currentEndDateTime =
                                                        busyHours[i]
                                                            .endDateTime;

                                                    // Check if the start date is today
                                                    if (currentStartDateTime
                                                            .day ==
                                                        DateTime.now().day) {
                                                      // Check if the current hour has passed
                                                      if (currentStartDateTime
                                                          .isBefore(
                                                              DateTime.now())) {
                                                        continue; // Skip hours that have passed
                                                      }
                                                    }

                                                    // Add each hour between startDateTime and endDateTime to busyHoursList
                                                    DateTime currentHour =
                                                        currentStartDateTime;
                                                    while (currentHour.isBefore(
                                                        currentEndDateTime)) {
                                                      busyHoursList
                                                          .add(currentHour);
                                                      currentHour = currentHour
                                                          .add(const Duration(
                                                              hours: 1));
                                                    }
                                                  }
                                                  //for in between hours and only chose the current day selected
                                                  busyHoursList = busyHoursList
                                                      .where((element) =>
                                                          element.day ==
                                                          startDateTime.day)
                                                      .toList();
                                                  return TimeRangePickCustom(
                                                    busyHours: busyHoursList,
                                                    selectedDate: startDateTime,
                                                    onDateRangeSelected:
                                                        (start, end) {
                                                      setState(() {
                                                        startDateTime =
                                                            DateTime(
                                                                startDateTime
                                                                    .year,
                                                                startDateTime
                                                                    .month,
                                                                startDateTime
                                                                    .day,
                                                                start.hour,
                                                                00);
                                                        endDateTime = DateTime(
                                                            startDateTime.year,
                                                            startDateTime.month,
                                                            startDateTime.day,
                                                            end.hour,
                                                            00);
                                                      });
                                                    },
                                                  );
                                                },
                                              ),
                                            }),
                                        child: Text(
                                            '${dateTimeConverterWhole(startDateTime, timeOnly: true, round: true)} - ${dateTimeConverterWhole(endDateTime, timeOnly: true, round: true)}',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                              fontWeight: FontWeight.w600,
                                            )),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Divider(
                      thickness: 1,
                      color: ColorConsts.kBodyTextColor,
                    ),
                  ),
                  const SizedBox(height: 15),
                  //PACKAGE
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "PACKAGE",
                          style: TextStyle(
                            fontSize: 12,
                            color: ColorConsts.kBodyTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FutureBuilder(
                          future: photographerFUllProfile,
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              return SizedBox(
                                width: double.infinity,
                                child: DropdownButtonFormField(
                                  isExpanded: true,
                                  dropdownColor:
                                      ColorConsts.kCardsColor.withOpacity(0.9),
                                  value: _selectedPkg,
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                  hint: const Text(
                                    'Select Package',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  selectedItemBuilder: (context) {
                                    return snapshot.data!.bookingItems!
                                        .map((e) => Text(
                                              '${e.name} - ${e.price}/hr',
                                              maxLines: 1,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                color: ColorConsts
                                                    .kHeadingsAndLogosColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ))
                                        .toList();
                                  },
                                  items: [
                                    // const DropdownMenuItem(
                                    //   value: null,
                                    //   enabled: false,
                                    //   child: Text('On Selected Location',
                                    //       style: TextStyle(
                                    //           fontFamily: kFontFamily,
                                    //           fontWeight: FontWeight.bold,
                                    //           color:Colors.white)),
                                    // ),
                                    // // show packages that are in widget.packagesonSearch
                                    // ...snapshot.data!.bookingItems
                                    //         ?.where((element) =>
                                    //             false !=
                                    //             widget.packagesonSearch
                                    //                 ?.contains(element.id))
                                    //         .map((e) => DropdownMenuItem(
                                    //               value: e,
                                    //               child: Center(
                                    //                 child: Text(
                                    //                     '${e.name} - ${e.price}/hr'),
                                    //               ),
                                    //             ))
                                    //         .toList() ??
                                    //     [],
                                    // if (snapshot.data!.bookingItems
                                    //         ?.where((element) =>
                                    //             false ==
                                    //             widget.packagesonSearch
                                    //                 ?.contains(element.id))
                                    //         .isEmpty ==
                                    //     false)
                                    //   const DropdownMenuItem(
                                    //     value: null,
                                    //     enabled: false,
                                    //     child: Text('Not in Location',
                                    //         style: TextStyle(
                                    //             fontWeight: FontWeight.bold)),
                                    //   ),
                                    // // show packages that are not in widget.packagesonSearch
                                    // ...snapshot.data!.bookingItems
                                    //         ?.where((element) =>
                                    //             false ==
                                    //             widget.packagesonSearch
                                    //                 ?.contains(element.id))
                                    //         .map((e) => DropdownMenuItem(
                                    //               value: e,
                                    //               enabled: false,
                                    //               child: Text(
                                    //                   '${e.name} - ${e.price}',
                                    //                   style: const TextStyle(
                                    //                       color:Colors.grey)),
                                    //             ))
                                    //         .toList() ??
                                    //     [],

                                    //ignore the upper code we want to temporarily show all packages

                                    ...snapshot.data!.bookingItems
                                            ?.map((e) => DropdownMenuItem(
                                                  value: e,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            12),
                                                    decoration: BoxDecoration(
                                                      color: ColorConsts
                                                          .kCardsColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                    ),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Flexible(
                                                          child: Text(
                                                            '  ${e.name}',
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                        Text('${e.price}/hr'),
                                                      ],
                                                    ),
                                                  ),
                                                ))
                                            .toList() ??
                                        [],
                                  ],
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedPkg = value!;
                                    });
                                  },
                                ),
                              );
                            } else {
                              return Shimmer.fromColors(
                                baseColor: Colors.grey,
                                highlightColor: Colors.white,
                                child: Container(
                                  width: double.infinity,
                                  height: 20,
                                  color: ColorConsts.kCardsColor,
                                ),
                              );
                            }
                          },
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            ),
            const SizedBox(height: 10),
            //second section for locatin
            //Same layout as the first section but just column no nesting of rows
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(
                  color: ColorConsts.kBodyTextColor,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        const Text(
                          "LOCATION",
                          style: TextStyle(
                            fontSize: 12,
                            color: ColorConsts.kBodyTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: ColorConsts.kCancelButtonColor,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => MapScreen(
                                                onLocationSelected: (value) {
                                                  setState(() {
                                                    widget.location = value;
                                                  });
                                                },
                                              )));
                                },
                                child: Text(
                                  widget.location ?? 'Select Location',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            //third section for dicription
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(
                  color: ColorConsts.kBodyTextColor,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        const SizedBox(height: 8),
                        //text input for description maxlines 5
                        Form(
                          key: _formKey,
                          child: TextFormField(
                            controller: _descriptionController,
                            textCapitalization: TextCapitalization.sentences,
                            maxLines: 5,
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Please enter a description';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(
                              hintText: 'Write a description here...',
                              hintStyle: TextStyle(
                                fontSize: 16,
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontWeight: FontWeight.w600,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            //fourth section payment method
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(
                  color: ColorConsts.kBodyTextColor,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 10),
                        Text(
                          "PAYMENT METHOD",
                          style: TextStyle(
                            fontSize: 12,
                            color: ColorConsts.kBodyTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.payments_outlined,
                              color: ColorConsts.kAcceptButtonColor,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Cash',
                              style: TextStyle(
                                fontSize: 16,
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 15),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextButton(
                onPressed: () async {
                  //check if the time is not less than 1 hour
                  print('start time is' +
                      startDateTime.day.toString() +
                      '-' +
                      startDateTime.month.toString() +
                      '-' +
                      startDateTime.year.toString() +
                      ' ' +
                      startDateTime.hour.toString() +
                      ': ' +
                      startDateTime.minute.toString());
                  print('end time is' +
                      endDateTime.day.toString() +
                      '-' +
                      endDateTime.month.toString() +
                      '-' +
                      endDateTime.year.toString() +
                      ' ' +
                      endDateTime.hour.toString() +
                      ': ' +
                      endDateTime.minute.toString());

                  int diff = startDateTime.difference(endDateTime).inHours * -1;
                  if (diff < 2) {
                    setState(() {
                      invalidDate = true;
                    });
                    return;
                  } else {
                    setState(() {
                      invalidDate = false;
                    });
                  }
                  //check if the package is selected
                  if (_selectedPkg == null) {
                    setState(() {
                      invalidPackage = true;
                    });
                    return;
                  } else {
                    setState(() {
                      invalidPackage = false;
                    });
                  }
                  //check if the location is selected

                  //check if the description is not empty
                  if (!_formKey.currentState!.validate()) {
                    return;
                  }

                  //make the booking request
                  EasyLoading.show(status: 'Please wait...');
                  int status =
                      await Provider.of<BookingP>(context, listen: false)
                          .makeBookingRequest(
                    BookingModel(
                      startDate: startDateTime,
                      endDate: endDateTime,
                      bookingLocation: widget.location,
                      bookingItemId: BookingItemBookingModel(
                        id: _selectedPkg.id,
                      ),
                      about: _descriptionController.text,
                    ),
                  );
                  if (status == 201) {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => MessageScreen(
                                  args: ScreenArguments(
                                      title: 'Booking Request Sent',
                                      message:
                                          'Your booking request has been sent successfully, Photographer will Accept or Reject your request soon if he/she is available on the selected date.Note: Your Request will be automatically rejected if no response from the photographer within 24 hours.',
                                      button: 'Go To Photoshoots',
                                      route: const PhotoshootScreen()),
                                )));
                  } else {
                    EasyLoading.showError('Booking request failed');
                  }
                  EasyLoading.dismiss();
                },
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all(
                      ColorConsts.kHeadingsAndLogosColor),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  padding: MaterialStateProperty.all(
                    const EdgeInsets.symmetric(vertical: 13, horizontal: 40),
                  ),
                ),
                child: const Text(
                  'Request a Booking',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            //divider
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Divider(
                thickness: 1,
                color: ColorConsts.kBodyTextColor,
              ),
            ),
            const SizedBox(height: 10),
            //fifth section for total price and book now button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Price: ',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  FutureBuilder(
                      future: currency,
                      builder: (context, snapshot) {
                        return Text(
                          '${snapshot.data} ${(startDateTime.difference(endDateTime).inHours * double.parse(_selectedPkg?.priceindigits ?? '0.0')).abs().round()}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
