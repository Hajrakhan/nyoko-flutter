import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/bookings/booking.dart';
import 'package:nyoko/screens/bookings/widgets/timerangepick.dart';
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
  @override
  void initState() {
    photographerFUllProfile = Future.value(widget.photographerFUllProfile);
    startDateTime = startDateTime;
    endDateTime = endDateTime;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Future<String> currency = Provider.of<UserP>(context).getCurrency();
    return Scaffold(
      appBar: AppBar(),
      body: Column(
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
                            text: _selectedPkg ?? ' ',
                            style: const TextStyle(
                              fontSize: 15,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w600,
                              color: ColorConsts.kHeadingsAndLogosColor,
                            ),
                            children: [
                              const TextSpan(
                                text: 'Photoshoot with ',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w600,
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
            padding: const EdgeInsets.symmetric(horizontal: 50),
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
                            Icons.star,
                            color: ColorConsts.kHeadingsAndLogosColor,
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
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: ColorConsts.kBodyTextColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        )
                      ],
                    ),
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("TIME",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: ColorConsts.kBodyTextColor,
                                  fontWeight: FontWeight.w600,
                                )),
                            Icon(
                              Icons.access_time,
                              size: 11,
                              color: ColorConsts.kBodyTextColor,
                            ),
                          ],
                        )
                      ],
                    ),
                  ],
                ),
                //vertical devider
              ],
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            elevation: 5,
            color: ColorConsts.kBodyTextColor,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //future builder for getting the  starting price of the photographer
                  FutureBuilder(
                    future: photographerFUllProfile,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Text(
                          'Starting from ${snapshot.data?.bookingItems?.first.price}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      } else {
                        return const Text(
                          'Starting from 0.0',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder(
                    future: photographerFUllProfile,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Text(
                          '${snapshot.data?.totalRating} (${snapshot.data?.totalReviews})',
                          style: const TextStyle(
                            fontSize: 14,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      } else {
                        return const Text(
                          '0.0 (0 reviews)',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  if (widget.location != null)
                    const Text(
                      'Location',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 10),
                  if (widget.location != null)
                    Container(
                      width: double.infinity,
                      height: 40,
                      decoration: const BoxDecoration(
                          color: ColorConsts.kCardsColor,
                          borderRadius: BorderRadius.all(Radius.circular(6))),
                      child: Center(
                        child: Text(
                          '${widget.location}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 10),
                  //date and time picker feilds in a row
                  const Text(
                    'Booking Time',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),

                  GestureDetector(
                    onTap: () => {
                      showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2050),

                        initialEntryMode: DatePickerEntryMode.calendar,
                        //avoid selecting past dates
                      ).then((value) {
                        setState(() {
                          startDateTime = value!;
                        });
                      }).then((value) => {
                            //show cupertino dialog
                            showDialog(
                                useSafeArea: true,
                                context: context,
                                barrierColor: Colors.black.withOpacity(0.9),
                                builder: (context) {
                                  return TimeRangePickCustom(
                                    busyHours: [
                                      //if start date is today, then do not show the hours that have passed
                                      if (startDateTime.day ==
                                          DateTime.now().day)
                                        ...List.generate(DateTime.now().hour,
                                            (index) {
                                          return DateTime(
                                              startDateTime.year,
                                              startDateTime.month,
                                              startDateTime.day,
                                              index + 1,
                                              00);
                                        }),
                                    ],
                                    selectedDate: startDateTime,
                                    onDateRangeSelected: (start, end) {
                                      setState(() {
                                        startDateTime = DateTime(
                                            startDateTime.year,
                                            startDateTime.month,
                                            startDateTime.day,
                                            start.hour - 1,
                                            00);
                                        endDateTime = DateTime(
                                            startDateTime.year,
                                            startDateTime.month,
                                            startDateTime.day,
                                            end.hour - 1,
                                            00);
                                      });
                                    },
                                  );
                                }),
                          })
                    },
                    child: Container(
                      width: double.infinity,
                      height: 40,
                      decoration: const BoxDecoration(
                          color: ColorConsts.kCardsColor,
                          borderRadius: BorderRadius.all(Radius.circular(6))),
                      child: Center(
                        child: startDateTime.hour == endDateTime.hour
                            ? const Text(
                                ' Select Date and Time',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              )
                            : Text(
                                '${dateTimeConverterWhole(startDateTime, round: true)} - ${dateTimeConverterWhole(endDateTime, timeOnly: true, round: true)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  const Text(
                    'Select Package',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      color: ColorConsts.kCardsColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                        child: FutureBuilder(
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
                              hint: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Center(
                                  child: Text(
                                    'Select Package',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              selectedItemBuilder: (context) {
                                return snapshot.data!.bookingItems!
                                    .map((e) => Center(
                                          child: Text(
                                            '${e.name} - ${e.price}/hr',
                                            maxLines: 1,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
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
                                                    const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color:
                                                      ColorConsts.kCardsColor,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        '  ${e.name}',
                                                        overflow: TextOverflow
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
                    )),
                  ),
                  const SizedBox(height: 10),
                  // total price
                  if (_selectedPkg != null && startDateTime != endDateTime)
                    FutureBuilder(
                      future: currency,
                      builder: (context, snapshot) => Row(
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
                          Text(
                            '${snapshot.hasData ? snapshot.data : 'USD'} ${(startDateTime.difference(endDateTime).inHours * double.parse(_selectedPkg!.priceindigits)).abs().round()}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Provider.of<ProfileP>(context, listen: false).isMe(widget.id)
                      ? Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            color: ColorConsts.kCardsColor,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: const Center(
                            child: Text(
                              'Disabled',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                      : GestureDetector(
                          onTap: () {
                            if (startDateTime.isAfter(endDateTime) ||
                                startDateTime.isAtSameMomentAs(endDateTime)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Start date must be before end date'),
                                ),
                              );
                            } else {
                              if (_selectedPkg != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BookingScreen(
                                      startDate: startDateTime
                                          .add(const Duration(hours: 1)),
                                      endDate: endDateTime
                                          .add(const Duration(hours: 1)),
                                      packageId: _selectedPkg!,
                                      userDate: widget.id,
                                      reviewDetails: widget.reviewdata,
                                    ),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please select a package'),
                                  ),
                                );
                              }
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              color: ColorConsts.kHeadingsAndLogosColor,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: const Center(
                              child: Text(
                                'Book Now',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: ColorConsts.kCardsColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                  const SizedBox(height: 10),
                  //Total price calulated from start date time to enddate time in hours
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
