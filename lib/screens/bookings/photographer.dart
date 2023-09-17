import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/bookings/booking.dart';
import 'package:nyoko/screens/bookings/widgets/packageslider.dart';
import 'package:nyoko/screens/bookings/widgets/picturecarasul.dart';
import 'package:nyoko/screens/bookings/widgets/timerangepick.dart';
import 'package:nyoko/screens/chat/chats.dart';
import 'package:nyoko/screens/chat/messaging.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/reviews/review.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:shimmer/shimmer.dart';
import 'package:time_range_picker/time_range_picker.dart';

// ignore: must_be_immutable
class PhotographerProfile extends StatefulWidget {
  static const routeName = '/photographer';
  final int id;
  DateTime? selectedsDate;
  DateTime? selectedeDate;
  String? location;
  List<int>? packagesonSearch;
  PhotographerProfile({
    Key? key,
    required this.id,
    this.location,
    this.packagesonSearch,
    this.selectedsDate,
    this.selectedeDate,
  }) : super(key: key);

  @override
  State<PhotographerProfile> createState() => _PhotographerProfileState();
}

class _PhotographerProfileState extends State<PhotographerProfile> {
  DateTime startDateTime = DateTime.now();
  DateTime endDateTime = DateTime.now().add(const Duration(hours: 1));
  Future<PhotographerFullProfile> photographerFUllProfile =
      Future.value(PhotographerFullProfile());

  var _selectedPkg;
  var time = '12:00';
  //only date
  var date = DateTime.now().toString().substring(0, 10);
  final String _startingAt = '0';
  String reviewdata = '0.0 (0 reviews)';

  @override
  void initState() {
    if (widget.selectedsDate != null) {
      startDateTime = widget.selectedsDate!;
    }
    if (widget.selectedeDate != null) {
      endDateTime = widget.selectedeDate!;
    }
    super.initState();
    photographerFUllProfile = Provider.of<SearchP>(context, listen: false)
        .getPhotographerProfile(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    Future<String> currency = Provider.of<UserP>(context).getCurrency();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            // add your back button logic here
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            imageSliderPP(widget.id, context, photographerFUllProfile),
            const SizedBox(height: 20),
            //row  with profile picture and name
            FutureBuilder(
                future: photographerFUllProfile,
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
                                const Icon(
                                  Icons.star,
                                  color: kSecondaryColor,
                                ),
                                const SizedBox(width: 5),
                                FutureBuilder(
                                  future: photographerFUllProfile,
                                  builder: (context, snapshot) {
                                    reviewdata =
                                        '${snapshot.data?.totalRating} (${snapshot.data?.totalReviews})';

                                    if (snapshot.hasData) {
                                      return Text(
                                        '${snapshot.data?.totalRating} (${snapshot.data?.totalReviews})',
                                        style: const TextStyle(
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
                  future: photographerFUllProfile,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return ReadMoreText(
                        '${snapshot.data?.about}',
                        trimLines: 3,
                        colorClickableText: kSecondaryColor,
                        lessStyle: const TextStyle(
                          fontSize: 15,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                        ),
                        moreStyle: const TextStyle(
                          fontSize: 15,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                        ),
                        locale: const Locale('en', 'US'),
                        trimMode: TrimMode.Line,
                        trimCollapsedText: 'Show more',
                        trimExpandedText: 'Show less',
                        style: const TextStyle(
                          fontSize: 15,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w400,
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
                      PersistentNavBarNavigator.pushNewScreen(
                        context,
                        screen: ProfileScreen(),
                        withNavBar: true,
                        pageTransitionAnimation:
                            PageTransitionAnimation.cupertino,
                      );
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
                : InkWell(
                    onTap: () => {
                      EasyLoading.showToast('Creating Chat...'),
                      Provider.of<ChatProvider>(context, listen: false)
                          .createChat(widget.id, 0)
                          .then((value) => {
                                EasyLoading.dismiss(),
                                PersistentNavBarNavigator.pushNewScreen(context,
                                    screen: MessagingScreen(
                                      chatId: value.chat!.id,
                                      id: widget.id,
                                      name:
                                          '${value.chat!.photographerId!.firstName} ${value.chat!.photographerId!.lastName}',
                                      avatar: value
                                          .chat!.photographerId!.coverPhoto,
                                    ),
                                    withNavBar: false)
                              })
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
                          'Send Message',
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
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
                            color: kAccentColor,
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
                          if (value == null) {
                            debugPrint('null');
                            return;
                          }
                          debugPrint(value.toString());
                          setState(() {
                            startDateTime = value;
                          });
                        }).then((value) => {
                              //show cupertino dialog
                              showDialog(
                                  barrierDismissible: false,
                                  context: context,
                                  barrierColor: Color.fromARGB(255, 69, 69, 69)
                                      .withOpacity(0.3),
                                  builder: (context) {
                                    return Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: TimeRangePicker(
                                        selectedColor: kSecondaryColor,
                                        padding: 50,
                                        ticksColor: Colors.white,
                                        interval: const Duration(hours: 1),
                                        minDuration: const Duration(hours: 2),
                                        maxDuration: const Duration(hours: 23),
                                        paintingStyle: PaintingStyle.values[1],
                                        strokeWidth: 15,
                                        backgroundWidget: Container(
                                          width: double.infinity,
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.4,
                                          decoration: BoxDecoration(
                                            color: Colors.black
                                                .withOpacity(0.7)
                                                .withAlpha(200),
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(20)),
                                          ),
                                        ),
                                        start: startDateTime.day ==
                                                DateTime.now().day
                                            ? TimeOfDay(
                                                hour: DateTime.now().hour + 1,
                                                minute: 0)
                                            : const TimeOfDay(
                                                hour: 0, minute: 0),
                                        end: startDateTime.day ==
                                                DateTime.now().day
                                            ? TimeOfDay(
                                                hour: DateTime.now().hour + 6,
                                                minute: 0)
                                            : const TimeOfDay(
                                                hour: 2, minute: 0),
                                        use24HourFormat: false,
                                        disabledColor: Colors.red.shade300,
                                        disabledTime: startDateTime.day ==
                                                DateTime.now().day
                                            ? TimeRange(
                                                startTime: const TimeOfDay(
                                                    hour: 0, minute: 0),
                                                endTime: TimeOfDay.now()
                                                    .replacing(
                                                        hour: TimeOfDay.now()
                                                                .hour +
                                                            1))
                                            : null,
                                        fromText: 'Start',
                                        toText: 'End',
                                        backgroundColor: Colors.grey,
                                        strokeColor: kSecondaryColor,
                                        snap: false,
                                        clockRotation: 180.00,
                                        labelStyle: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        labels: [
                                          ClockLabel.fromTime(
                                            time: const TimeOfDay(
                                                hour: 0, minute: 0),
                                            text: '12 am',
                                          ),
                                          ClockLabel.fromTime(
                                            time: const TimeOfDay(
                                                hour: 3, minute: 0),
                                            text: '3 am',
                                          ),
                                          ClockLabel.fromTime(
                                            time: const TimeOfDay(
                                                hour: 6, minute: 0),
                                            text: '6 am',
                                          ),
                                          ClockLabel.fromTime(
                                            time: const TimeOfDay(
                                                hour: 9, minute: 0),
                                            text: '9 am',
                                          ),
                                          ClockLabel.fromTime(
                                            time: const TimeOfDay(
                                                hour: 12, minute: 0),
                                            text: '12 pm',
                                          ),
                                          ClockLabel.fromTime(
                                            time: const TimeOfDay(
                                                hour: 15, minute: 0),
                                            text: '3 pm',
                                          ),
                                          ClockLabel.fromTime(
                                            time: const TimeOfDay(
                                                hour: 18, minute: 0),
                                            text: '6 pm',
                                          ),
                                          ClockLabel.fromTime(
                                            time: const TimeOfDay(
                                                hour: 21, minute: 0),
                                            text: '9 pm',
                                          ),
                                        ],
                                        handlerColor: kSecondaryColor,
                                        onStartChange: (value) {
                                          setState(() {
                                            startDateTime = DateTime(
                                              startDateTime.year,
                                              startDateTime.month,
                                              startDateTime.day,
                                              value.hour - 1,
                                            );
                                          });
                                        },
                                        onEndChange: (value) {
                                          setState(() {
                                            endDateTime = DateTime(
                                              startDateTime.year,
                                              startDateTime.month,
                                              startDateTime.day,
                                              value.hour - 1,
                                            );
                                          });
                                        },
                                      ),
                                    );
                                  }),
                            })
                      },
                      child: Container(
                        width: double.infinity,
                        height: 40,
                        decoration: const BoxDecoration(
                            color: kAccentColor,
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
                        color: kAccentColor,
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
                                dropdownColor: kAccentColor,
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
                                items: [
                                  const DropdownMenuItem(
                                    value: null,
                                    enabled: false,
                                    child: Text('On Selected Location',
                                        style: TextStyle(
                                            fontFamily: kFontFamily,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white)),
                                  ),
                                  // show packages that are in widget.packagesonSearch
                                  ...snapshot.data!.bookingItems
                                          ?.where((element) =>
                                              false !=
                                              widget.packagesonSearch
                                                  ?.contains(element.id))
                                          .map((e) => DropdownMenuItem(
                                                value: e,
                                                child: Center(
                                                  child: Text(
                                                      '${e.name} - ${e.price}/hr'),
                                                ),
                                              ))
                                          .toList() ??
                                      [],
                                  if (snapshot.data!.bookingItems
                                          ?.where((element) =>
                                              false ==
                                              widget.packagesonSearch
                                                  ?.contains(element.id))
                                          .isEmpty ==
                                      false)
                                    const DropdownMenuItem(
                                      value: null,
                                      enabled: false,
                                      child: Text('Not in Location',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  // show packages that are not in widget.packagesonSearch
                                  ...snapshot.data!.bookingItems
                                          ?.where((element) =>
                                              false ==
                                              widget.packagesonSearch
                                                  ?.contains(element.id))
                                          .map((e) => DropdownMenuItem(
                                                value: e,
                                                enabled: false,
                                                child: Text(
                                                    '${e.name} - ${e.price}',
                                                    style: const TextStyle(
                                                        color: Colors.grey)),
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
                                color: kPrimaryColor,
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
                                        reviewDetails: reviewdata,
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
                    //Total price calulated from start date time to enddate time in hours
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
              future: photographerFUllProfile,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return packagesSlider(context, snapshot.data!.bookingItems!);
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
            const SizedBox(height: 10),
            //Devider
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              width: double.infinity,
              height: 1,
              color: Colors.grey,
            ),
            const SizedBox(height: 20),
            //heading for reviews
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Reviews',
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: FutureBuilder(
                future: photographerFUllProfile,
                builder: (context, snapshot) {
                  debugPrint('snapshot.hasData ${snapshot.data?.totalRating}');
                  if (snapshot.hasData) {
                    return Text(
                      '${snapshot.data?.totalRating} (${snapshot.data?.totalReviews}) Reviews',
                      style: const TextStyle(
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
            ),
            const SizedBox(height: 10),
            //reviews list view
            FutureBuilder(
              future: photographerFUllProfile,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: snapshot.data?.reviews!.length,
                    itemBuilder: (context, index) {
                      return reviewCard(
                        snapshot.data!.reviews![index],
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
            const SizedBox(height: 20),
            //if reviews are more than 3 show all reviews button
            FutureBuilder(
              future: photographerFUllProfile,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  if (snapshot.data!.reviews!.isNotEmpty) {
                    return GestureDetector(
                      onTap: () {},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReviewsScreen(
                                  userId: widget.id.toString(),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              color: kSecondaryColor,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Center(
                              child: Text(
                                'Show all reviews',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: kAccentColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  } else {
                    //show a message if there are no reviews
                    return const Center(
                      child: Text(
                        'This photographer has no reviews yet',
                        style: TextStyle(
                          fontSize: 15,
                          color: kAccentColor,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }
                } else {
                  return const SizedBox();
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
