import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/providers/photographer.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/screens/bookings/booking.dart';
import 'package:nyoko/screens/bookings/widgets/picturecarasul.dart';
import 'package:nyoko/screens/bookings/widgets/timerangepick.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:time_range_picker/time_range_picker.dart';

class PhotographerProfile extends StatefulWidget {
  static const routeName = '/photographer';
  final int id;
  String? location;
  PhotographerProfile({super.key, required this.id, this.location});

  @override
  State<PhotographerProfile> createState() => _PhotographerProfileState();
}

class _PhotographerProfileState extends State<PhotographerProfile> {
  Future<List<BookingItem>> dropDownPkgs = Future.value([]);
  Future<UserModel> userData = Future.value(UserModel());
  DateTime startDateTime = DateTime.now();
  DateTime endDateTime = DateTime.now();
  Future<List> reviewCount = Future.value([]);

  var _selectedPkg;
  var time = '12:00';
  //only date
  var date = DateTime.now().toString().substring(0, 10);
  String _startingAt = '0';
  @override
  void initState() {
    super.initState();
    dropDownPkgs =
        Provider.of<PhotographerProfilrProvider>(context, listen: false)
            .getPhotographerPackages(widget.id);
    dropDownPkgs.then((value) {
      //set min price as starting price
      setState(() {
        _startingAt = value[value.length - 1].price!;
      });
    });
    userData = Provider.of<PhotographerProfilrProvider>(context, listen: false)
        .getPhotographerProfile(widget.id);
    reviewCount = Provider.of<ReviewsProvider>(context, listen: false)
        .fetchReviewsCountandAvrage(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          //show over the body
          backgroundColor: Colors.transparent,
        ),
        body: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              imageSliderPP(widget.id, context),
              const SizedBox(height: 20),
              //row  with profile picture and name
              FutureBuilder(
                  future: userData,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const SizedBox(width: 20),
                          CircleAvatar(
                            radius: 50,
                            backgroundImage: CachedNetworkImageProvider(
                              '${snapshot.data?.profilePhoto}',
                            ),
                          ),
                          const SizedBox(width: 20),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${snapshot.data?.firstName} ${snapshot.data?.lastName}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    color: kSecondaryColor,
                                  ),
                                  Text(
                                    '${snapshot.data?.homeLocation}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontFamily: kFontFamily,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: kSecondaryColor,
                                  ),
                                  SizedBox(width: 5),
                                  FutureBuilder(
                                    future: reviewCount,
                                    builder: (context, snapshot) {
                                      if (snapshot.hasData) {
                                        return Text(
                                          '${snapshot.data?[0]} (${snapshot.data?[1]} reviews)',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontFamily: kFontFamily,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        );
                                      } else {
                                        return const Text(
                                          '0.0 (0 reviews)',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontFamily: kFontFamily,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      );
                    } else {
                      return Center(
                        child: Shimmer.fromColors(
                          baseColor: Colors.grey,
                          highlightColor: Colors.white,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              const SizedBox(width: 20),
                              const CircleAvatar(
                                radius: 50,
                              ),
                              const SizedBox(width: 20),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 200,
                                    height: 20,
                                    color: kPrimaryColor,
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    width: 200,
                                    height: 20,
                                    color: kPrimaryColor,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  }),

              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FutureBuilder(
                    future: userData,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Text(
                          '${snapshot.data?.about}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      } else {
                        return Shimmer.fromColors(
                          baseColor: Colors.grey,
                          highlightColor: Colors.white,
                          child: Container(
                            width: double.infinity,
                            height: 20,
                            color: kPrimaryColor,
                          ),
                        );
                      }
                    }),
              ),
              const SizedBox(height: 20),
              Provider.of<ProfileP>(context, listen: false).isMe(widget.id)
                  ? GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/profile');
                      },
                      child: Container(
                        width: double.infinity,
                        height: 50,
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: kAccentColor,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: const Center(
                          child: Text(
                            'Edit Profile',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 50,
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: kAccentColor,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Center(
                        child: Text(
                          'Send Message',
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
              const SizedBox(height: 20),
              //card with date and time feilds amd package feild
              Card(
                clipBehavior: Clip.antiAlias,
                elevation: 5,
                color: kPrimaryColor,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Starting From $_startingAt',
                        style: const TextStyle(
                          fontSize: 16,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      FutureBuilder(
                        future: reviewCount,
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            return Text(
                              '${snapshot.data?[0]} (${snapshot.data?[1]} reviews)',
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
                      //date and time picker feilds in a row
                      const Text(
                        'From',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () {
                          DatePicker.showDateTimePicker(context,
                                  showTitleActions: true,
                                  minTime: DateTime.now(),
                                  theme: const DatePickerTheme(
                                    containerHeight: 210.0,
                                    headerColor: kAccentColor,
                                    backgroundColor: kPrimaryColor,
                                    itemStyle: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18),
                                  ),
                                  onChanged: (date) {}, onConfirm: (date) {
                            setState(() {
                              startDateTime = date;
                            });
                          }, currentTime: DateTime.now(), locale: LocaleType.en)
                              .then((value) {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: kPrimaryColor,
                                  title: const Text('Select Date'),
                                  content: Container(
                                    height: 200,
                                    child: TimeRangePickCustom(
                                      selectedDate: startDateTime,
                                      busyHours: [
                                        DateTime(
                                            startDateTime.year,
                                            startDateTime.month,
                                            startDateTime.day,
                                            10,
                                            0),
                                      ],
                                      onDateRangeSelected: (start, end) {
                                        setState(() {
                                          startDateTime = start;
                                          endDateTime = end;
                                        });
                                      },
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: const Text(
                                        'Confirm',
                                        style: TextStyle(
                                          color: kAccentColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          });
                        },
                        child: Container(
                          width: double.infinity,
                          height: 40,
                          decoration: const BoxDecoration(
                              color: kAccentColor,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10))),
                          child: Center(
                            child: Text(
                              '${startDateTime.day}/${startDateTime.month}/${startDateTime.year} ${startDateTime.hour}:${startDateTime.minute} ${startDateTime.hour > 12 ? 'PM' : 'AM'} - ${endDateTime.hour}:${endDateTime.minute} ${endDateTime.hour > 12 ? 'PM' : 'AM'}',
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
                              color: kAccentColor,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10))),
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
                      // GestureDetector(
                      //   onTap: () {
                      //     //show a popup to select time range
                      //     showTimeRangePicker(
                      //       context: context,
                      //       start: const TimeOfDay(hour: 22, minute: 9),
                      //       onStartChange: (start) {
                      //         if (kDebugMode) {
                      //           print("start time $start");
                      //         }
                      //       },
                      //       onEndChange: (end) {
                      //         if (kDebugMode) {
                      //           print("end time $end");
                      //         }
                      //       },
                      //       interval: const Duration(hours: 1),
                      //       minDuration: const Duration(hours: 1),
                      //       use24HourFormat: false,
                      //       padding: 30,
                      //       strokeWidth: 20,
                      //       handlerRadius: 14,
                      //       strokeColor: kPrimaryColor,
                      //       handlerColor: kAccentColor,
                      //       selectedColor: kSecondaryColor,
                      //       backgroundColor: Colors.black.withOpacity(0.3),
                      //       ticks: 12,
                      //       disabledColor: Colors.red.withOpacity(0.3),
                      //       disabledTime: TimeRange(
                      //         startTime: const TimeOfDay(hour: 9, minute: 0),
                      //         endTime: const TimeOfDay(hour: 15, minute: 0),
                      //       ),
                      //       ticksColor: Colors.white,
                      //       snap: true,
                      //       labels: [
                      //         "12 am",
                      //         "3 am",
                      //         "6 am",
                      //         "9 am",
                      //         "12 pm",
                      //         "3 pm",
                      //         "6 pm",
                      //         "9 pm"
                      //       ].asMap().entries.map((e) {
                      //         return ClockLabel.fromIndex(
                      //             idx: e.key, length: 8, text: e.value);
                      //       }).toList(),
                      //       labelOffset: -30,
                      //       labelStyle: const TextStyle(
                      //           fontSize: 16,
                      //           color: Colors.grey,
                      //           fontWeight: FontWeight.bold),
                      //       timeTextStyle: const TextStyle(
                      //           color: Colors.white,
                      //           fontSize: 24,
                      //           fontStyle: FontStyle.italic,
                      //           fontWeight: FontWeight.bold),
                      //       activeTimeTextStyle: const TextStyle(
                      //           color: Colors.white,
                      //           fontSize: 26,
                      //           fontStyle: FontStyle.italic,
                      //           fontWeight: FontWeight.bold),
                      //     ).then((value) {
                      //       setState(() {
                      //         print(value);
                      //       });
                      //     });
                      //   },
                      //   child: Container(
                      //     width: double.infinity,
                      //     height: 50,
                      //     decoration: const BoxDecoration(
                      //         color: kAccentColor,
                      //         borderRadius:
                      //             BorderRadius.all(Radius.circular(10))),
                      //     child: Center(
                      //       child: Text(
                      //         '${endDateTime.day}/${endDateTime.month}/${endDateTime.year} ${endDateTime.hour}:${endDateTime.minute}',
                      //         style: const TextStyle(
                      //           fontSize: 20,
                      //           color: Colors.white,
                      //           fontWeight: FontWeight.bold,
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                      // //dropdown button for package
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
                          color: kAccentColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                            child: FutureBuilder(
                          future: dropDownPkgs,
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              return SizedBox(
                                width: double.infinity,
                                child: DropdownButtonFormField(
                                  isExpanded: true,
                                  dropdownColor: kAccentColor,
                                  value: _selectedPkg,
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                  ),
                                  hint: const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 10),
                                    child: Text(
                                      'Select Package',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  items: snapshot.data
                                      ?.map((e) =>
                                          DropdownMenuItem<BookingItem>(
                                            value: e,
                                            child:
                                                //wont overflow
                                                Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10),
                                              child: Text(
                                                '${e.name} - ${e.price}',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ))
                                      .toList(),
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
                                  color: kPrimaryColor,
                                ),
                              );
                            }
                          },
                        )),
                      ),
                      const SizedBox(height: 10),
                      Provider.of<ProfileP>(context, listen: false)
                              .isMe(widget.id)
                          ? Container(
                              width: double.infinity,
                              height: 50,
                              decoration: BoxDecoration(
                                color: kAccentColor,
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
                                if (_selectedPkg != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => BookingScreen(
                                        startDate: startDateTime,
                                        endDate: endDateTime,
                                        packageId: _selectedPkg!,
                                        userDate: widget.id,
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
                              },
                              child: Container(
                                width: double.infinity,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: kSecondaryColor,
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: const Center(
                                  child: Text(
                                    'Book Now',
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: kAccentColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                      const SizedBox(height: 10),
                      const Text(
                        'You won\'t be charged yet',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      //order details
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              //devider
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                width: double.infinity,
                height: 1,
                color: Colors.grey,
              ),
              const SizedBox(height: 20),
              //heading for Packages
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Packages',
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 20),
              //packages
              FutureBuilder(
                future: dropDownPkgs,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Card(
                            color: kPrimaryColor,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${snapshot.data![index].name} - ${snapshot.data![index].price} QR',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontFamily: kFontFamily,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${snapshot.data![index].description}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontFamily: kFontFamily,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  } else {
                    return Shimmer.fromColors(
                      baseColor: Colors.grey,
                      highlightColor: Colors.white,
                      child: Container(
                        width: double.infinity,
                        height: 20,
                        color: kPrimaryColor,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
        bottomNavigationBar: const BottomBar(currentIndex: 0));
  }
}
