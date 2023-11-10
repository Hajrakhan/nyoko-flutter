import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/bookings/booking.dart';
import 'package:nyoko/screens/bookings/widgets/packageslider.dart';
import 'package:nyoko/screens/bookings/widgets/picturecarasul.dart';
import 'package:nyoko/screens/bookings/widgets/timerangepick.dart';
import 'package:nyoko/screens/chat/messaging.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/reviews/review.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:shimmer/shimmer.dart';

import '../../Utils/consts/color_consts.dart';

// ignore: must_be_immutable
class PhotographerProfile extends StatefulWidget {
  static const routeName = 'photographer';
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

  // ignore: prefer_typing_uninitialized_variables
  var _selectedPkg;
  var time = '12:00';
  //only date
  var date = DateTime.now().toString().substring(0, 10);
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
        elevation: 20,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 23),
              child: imageSliderPP(widget.id, context, photographerFUllProfile),
            ),
            const SizedBox(height: 40),
            //row  with profile picture and name
            FutureBuilder(
                future: photographerFUllProfile,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const SizedBox(width: 20),
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: CachedNetworkImageProvider(
                                '${snapshot.data?.profilePhoto}',
                              ),
                              fit: BoxFit.cover,
                            ),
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
                                fontSize: 22,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '${snapshot.data?.homeLocation}',
                                  style: const TextStyle(
                                    fontSize: 16,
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
                                  Icons.star_outline,
                                  size: 16,
                                  color: ColorConsts.kPendingButtonColor,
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
                                          color: ColorConsts.kBodyTextColor,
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
                            Container(
                              height: 100,
                              width: 100,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: ColorConsts.kCardsColor,
                              ),
                            ),
                            const SizedBox(width: 20),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 200,
                                  height: 20,
                                  color: ColorConsts.kCardsColor,
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  width: 200,
                                  height: 14,
                                  color: ColorConsts.kCardsColor,
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  width: 200,
                                  height: 14,
                                  color: ColorConsts.kCardsColor,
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
            //about heading all Caps with kBoddyTextColor font size of 16
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'About'.toUpperCase(),
                style: const TextStyle(
                  fontSize: 16,
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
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
                        colorClickableText: ColorConsts.kHeadingsAndLogosColor,
                        lessStyle: const TextStyle(
                          fontSize: 15,
                          fontFamily: kFontFamily,
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontWeight: FontWeight.w400,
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
                          color: ColorConsts.kCardsColor,
                        ),
                      );
                    }
                  }),
            ),
            const SizedBox(height: 20),
            Container(
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextButton(
                onPressed: () {},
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
            const SizedBox(height: 20),
            //Rich text this "Got an inquiry for the photographer before you book? Send a message instead."
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: RichText(
                text: const TextSpan(
                  text: 'Got an inquiry for the photographer before you book?',
                  style: TextStyle(
                    fontSize: 15,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w400,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  children: [
                    TextSpan(
                      text: ' Send a message instead.',
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Lato, sans-serif',
                        fontWeight: FontWeight.w600,
                        color: ColorConsts.kHeadingsAndLogosColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                        color: ColorConsts.kCardsColor,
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
                        color: ColorConsts.kCardsColor,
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
              color: ColorConsts.kCardsColor,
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
                    Provider.of<ProfileP>(context, listen: false)
                            .isMe(widget.id)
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
                      color: ColorConsts.kCardsColor,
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
                      color: ColorConsts.kCardsColor,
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
                              color: ColorConsts.kHeadingsAndLogosColor,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: const Center(
                              child: Text(
                                'Show all reviews',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: ColorConsts.kCardsColor,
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
                          color: ColorConsts.kCardsColor,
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
