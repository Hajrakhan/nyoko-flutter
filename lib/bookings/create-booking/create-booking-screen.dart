import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/screens/bookings/map.dart';
import 'package:nyoko/screens/bookings/widgets/timerangepick.dart';
import 'package:nyoko/settings/profile/profile-controller.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';

class CreateBookingScreen extends StatelessWidget {
  CreateBookingScreen({super.key, required this.profile});
  final PhotographerFullProfile profile;
  PhotoshootController photoshootController = Get.put(PhotoshootController());

  @override
  Widget build(BuildContext context) {
    photoshootController.reset();
    photoshootController.getCurrency();
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header(),
            //devider with padding
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(
                thickness: 1,
                color: ColorConsts.kBodyTextColor,
              ),
            ),
            Container(
              padding: const EdgeInsets.only(
                  top: 50, left: 20, bottom: 27, right: 20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Starting at ${profile.bookingItems?.first.price}',
                        style: AppStyles.mediumBoldBody()),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: ColorConsts.kPendingButtonColor,
                        ),
                        const SizedBox(width: 5),
                        Text('${profile.totalRating} (${profile.totalReviews})',
                            style: AppStyles.smallBodySemiBold(
                                ColorConsts.kHeadingsAndLogosColor)),
                      ],
                    )
                  ]),
            ),

            Obx(
              () => photoshootController.error.value != ""
                  ? Container(
                      padding: const EdgeInsets.only(
                          bottom: 10, left: 20, right: 20),
                      child: InfoWidget(
                        content: photoshootController.error.value,
                        type: photoshootController.isError.value == true
                            ? AppString.error
                            : AppString.success,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // // first section for date and time picker with package
            dateAndTimePicker(context),
            // //second section for locatin
            // //Same layout as the first section but just column no nesting of rows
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
                        Text("LOCATION", style: AppStyles.captionSemiBold()),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: ColorConsts.kCancelButtonColor,
                            ),
                            const SizedBox(width: 5),
                            Obx(
                              () => Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    // PersistentNavBarNavigator.pushNewScreen(context, screen: screen)
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => MapScreen(
                                                  myLocation:
                                                      photoshootController
                                                          .myLocation.value,
                                                  isMapDragged:
                                                      photoshootController
                                                                  .location
                                                                  .value ==
                                                              ""
                                                          ? true
                                                          : false,
                                                  location: photoshootController
                                                      .location.value,
                                                  onLocationSelected:
                                                      (value, _myLocation) {
                                                    String lat = _myLocation
                                                        .latitude
                                                        .toString();
                                                    String lng = _myLocation
                                                        .longitude
                                                        .toString();
                                                    photoshootController
                                                        .location.value = value;
                                                    photoshootController
                                                            .myLocation.value =
                                                        LatLng(
                                                            double.parse(lat
                                                                        .length >
                                                                    9
                                                                ? lat.substring(
                                                                    0, 9)
                                                                : lat),
                                                            double.parse(lng
                                                                        .length >
                                                                    9
                                                                ? lng.substring(
                                                                    0, 9)
                                                                : lng));
                                                  },
                                                )));
                                  },
                                  child: Text(
                                    photoshootController.location.value == ""
                                        ? 'Select Location'
                                        : photoshootController.location.value,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                            )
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
            // //third section for dicription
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
                        TextFormField(
                          textInputAction: TextInputAction.done,
                          controller:
                              photoshootController.descriptionController.value,
                          textCapitalization: TextCapitalization.sentences,
                          maxLines: 5,
                          // validator: (value) {
                          //   if (value!.isEmpty) {
                          //     return 'Please add a description';
                          //   }
                          //   return null;
                          // },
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

                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // //fourth section payment method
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
                onPressed: () => photoshootController.createPhotoshoot(context),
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
            const Padding(
              padding:
                  EdgeInsets.only(left: 30, right: 30, top: 10, bottom: 10),
              child: Divider(
                thickness: 1,
                color: ColorConsts.kBodyTextColor,
              ),
            ),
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
                  Obx(() => photoshootController.currency.value != ""
                      ? Text(
                          '${photoshootController.currency.value} ${(photoshootController.startDateTime.value.difference(photoshootController.endDateTime.value).inHours * double.parse(photoshootController.selectedPkg?.priceindigits ?? '0.0')).abs().round()}',
                          style: AppStyles.bodyBold())
                      : SizedBox())
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Container(
      padding: const EdgeInsets.all(27),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: NetworkImage(profile.profilePhoto ?? ''),
          ),
          const SizedBox(
            width: 10,
          ),
          Flexible(
            child: RichText(
              text: TextSpan(
                text: 'Select a Photoshoot with \n',
                style: AppStyles.mediumBody(),
                children: [
                  TextSpan(
                      text:
                          '${profile.firstName ?? ''} ${profile.lastName ?? ''}',
                      style: AppStyles.mediumBoldBody()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget dateAndTimePicker(context) {
    PhotoshootController photoshootController = Get.find();
    return Obx(
      () => Container(
        margin: const EdgeInsets.only(top: 10, bottom: 10, left: 20, right: 20),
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("DATE", style: AppStyles.captionSemiBold()),
                            const Icon(
                              Icons.date_range_outlined,
                              size: 11,
                              color: ColorConsts.kBodyTextColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Obx(
                          () => GestureDetector(
                            onTap: () => {
                              showDatePicker(
                                  context: context,
                                  initialDate:
                                      photoshootController.startDateTime.value,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime(2050),
                                  initialEntryMode:
                                      DatePickerEntryMode.calendar,
                                  builder: (context, child) {
                                    return child!;
                                  }

                                  //avoid selecting past dates
                                  ).then((value) {
                                photoshootController.onDateChanged(value!);
                              })
                            },
                            child: Text(
                                '${dateTimeConverterWhole(photoshootController.startDateTime.value, round: true, dateOnly: true)} ',
                                style: AppStyles.smallBodySemiBold(
                                  ColorConsts.kHeadingsAndLogosColor,
                                )),
                          ),
                        )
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
                      child: Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("TIME", style: AppStyles.captionSemiBold()),
                            Icon(
                              Icons.access_time,
                              size: 11,
                              color: ColorConsts.kBodyTextColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                            onTap: () {
                              DateTime(
                                  photoshootController.startDateTime.value.year,
                                  photoshootController
                                      .startDateTime.value.month,
                                  photoshootController.startDateTime.value.day,
                                  0,
                                  00);
                              photoshootController.endDateTime.value = DateTime(
                                  photoshootController.endDateTime.value.year,
                                  photoshootController.endDateTime.value.month,
                                  photoshootController.endDateTime.value.day,
                                  0,
                                  00);
                              showDialog(
                                useSafeArea: true,
                                context: context,
                                barrierColor: Colors.black.withOpacity(0.9),
                                builder: (context) {
                                  List<BusyHours> busyHours = [];

                                  busyHours = profile.busyHours ?? [];

                                  List<DateTime> busyHoursList = [];

                                  for (var i = 0; i < busyHours.length; i++) {
                                    DateTime currentStartDateTime =
                                        busyHours[i].startDateTime;
                                    DateTime currentEndDateTime =
                                        busyHours[i].endDateTime;

                                    // Check if the start date is today
                                    if (currentStartDateTime.day ==
                                            DateTime.now().day &&
                                        currentStartDateTime.month ==
                                            DateTime.now().month &&
                                        currentStartDateTime.year ==
                                            DateTime.now().year) {
                                      // Check if the current hour has passed
                                      if (currentStartDateTime
                                          .isBefore(DateTime.now())) {
                                        continue; // Skip hours that have passed
                                      }
                                    }

                                    //       // Add each hour between startDateTime and endDateTime to busyHoursList
                                    DateTime currentHour = currentStartDateTime;
                                    while (currentHour
                                        .isBefore(currentEndDateTime)) {
                                      busyHoursList.add(currentHour);
                                      currentHour = currentHour
                                          .add(const Duration(hours: 1));
                                    }
                                  }
                                  // //for in between hours and only chose the current day selected
                                  busyHoursList = busyHoursList
                                      .where((element) =>
                                          element.day ==
                                              photoshootController
                                                  .startDateTime.value.day &&
                                          element.month ==
                                              photoshootController
                                                  .startDateTime.value.month &&
                                          element.year ==
                                              photoshootController
                                                  .startDateTime.value.year)
                                      .toList();
                                  return TimeRangePickCustom(
                                    busyHours: [],
                                    selectedDate:
                                        photoshootController.isToday.value
                                            ? DateTime.now()
                                            : photoshootController
                                                .startDateTime.value,
                                    onDateRangeSelected: photoshootController
                                        .onDateRangeSelected,
                                  );
                                  //make the startDateTime and endDateTime to be the same day and on 12:00 am
                                },
                              );
                            },
                            child: Text(
                                '${dateTimeConverterWhole(photoshootController.startDateTime.value, timeOnly: true, round: true)} - ${dateTimeConverterWhole(photoshootController.endDateTime.value, timeOnly: true, round: true)}',
                                style: AppStyles.smallBodySemiBold(
                                  ColorConsts.kHeadingsAndLogosColor,
                                ))),
                      ],
                    ),
                  )),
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
            //       //PACKAGE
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
                  SizedBox(
                    width: double.infinity,
                    child: DropdownButtonFormField(
                      isExpanded: true,
                      dropdownColor: ColorConsts.kCardsColor.withOpacity(0.9),
                      value: null,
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
                        return profile.bookingItems!
                            .map((e) => Text(
                                  '${e.name} - ${e.price}/hr',
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ))
                            .toList();
                      },
                      items: [
                        ...profile.bookingItems
                                ?.map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: ColorConsts.kCardsColor,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                '  ${e.name}',
                                                overflow: TextOverflow.ellipsis,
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
                        photoshootController.selectedPkg = value!;
                      },
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}

class BookingDetailScreen extends StatefulWidget {
  final Future<PhotographerFullProfile> photographerFUllProfile;
  BookingDetailScreen({Key? key, required this.photographerFUllProfile})
      : super(key: key);

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  DateTime startDateTime = DateTime.now().add(const Duration(hours: 1));
  DateTime endDateTime = DateTime.now().add(const Duration(hours: 2));
  late Future<PhotographerFullProfile> photographerFUllProfile;
  var _selectedPkg;
  final TextEditingController _descriptionController = TextEditingController();
  String? location;
  LatLng myLocation = LatLng(25.270192, 51.528550);

  bool? isError = false;
  String? error;

  bool isToday = true;
  //form key
  final _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    photographerFUllProfile = Future.value(widget.photographerFUllProfile);
    startDateTime = startDateTime;
    endDateTime = endDateTime;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Future<String> currency = ProfileController().getMyCurrency();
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
              padding: const EdgeInsets.symmetric(horizontal: 20),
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

            error != null
                ? Container(
                    padding:
                        const EdgeInsets.only(bottom: 10, left: 20, right: 20),
                    child: InfoWidget(
                      content: error!,
                      type:
                          isError == true ? AppString.error : AppString.success,
                    ),
                  )
                : const SizedBox.shrink(),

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
                                      initialDate: startDateTime,
                                      firstDate: DateTime.now(),
                                      lastDate: DateTime(2050),
                                      initialEntryMode:
                                          DatePickerEntryMode.calendar,
                                      builder: (context, child) {
                                        return child!;
                                      }

                                      //avoid selecting past dates
                                      ).then((value) {
                                    setState(() {
                                      DateTime today = DateTime.now();

                                      isToday = value!.year == today.year &&
                                          value.month == today.month &&
                                          value.day == today.day;
                                      if (isToday) {
                                        startDateTime = DateTime.now()
                                            .add(const Duration(hours: 1));
                                        endDateTime = DateTime.now()
                                            .add(const Duration(hours: 2));
                                      } else {
                                        startDateTime = value!;
                                        endDateTime = value!
                                            .add(const Duration(hours: 1));
                                      }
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
                                              startDateTime = DateTime(
                                                  startDateTime.year,
                                                  startDateTime.month,
                                                  startDateTime.day,
                                                  0,
                                                  00),
                                              endDateTime = DateTime(
                                                  startDateTime.year,
                                                  startDateTime.month,
                                                  startDateTime.day,
                                                  0,
                                                  00),
                                              showDialog(
                                                useSafeArea: true,
                                                context: context,
                                                barrierColor: Colors.black
                                                    .withOpacity(0.9),
                                                builder: (context) {
                                                  //make the startDateTime and endDateTime to be the same day and on 12:00 am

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
                                                            DateTime.now()
                                                                .day &&
                                                        currentStartDateTime
                                                                .month ==
                                                            DateTime.now()
                                                                .month &&
                                                        currentStartDateTime
                                                                .year ==
                                                            DateTime.now()
                                                                .year) {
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
                                                              startDateTime
                                                                  .day &&
                                                          element.month ==
                                                              startDateTime
                                                                  .month &&
                                                          element.year ==
                                                              startDateTime
                                                                  .year)
                                                      .toList();
                                                  return TimeRangePickCustom(
                                                    busyHours: busyHoursList,
                                                    selectedDate: isToday
                                                        ? DateTime.now()
                                                        : startDateTime,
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
                        Text("PACKAGE", style: AppStyles.captionSemiBold()),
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
                                                myLocation: myLocation,
                                                isMapDragged: location == null
                                                    ? true
                                                    : false,
                                                location: location,
                                                onLocationSelected:
                                                    (value, _myLocation) {
                                                  String lat = _myLocation
                                                      .latitude
                                                      .toString();
                                                  String lng = _myLocation
                                                      .longitude
                                                      .toString();
                                                  setState(() {
                                                    location = value;
                                                    myLocation = LatLng(
                                                        double.parse(lat
                                                                    .length >
                                                                9
                                                            ? lat.substring(
                                                                0, 9)
                                                            : lat),
                                                        double.parse(
                                                            lng.length > 9
                                                                ? lng.substring(
                                                                    0, 9)
                                                                : lng));
                                                  });
                                                },
                                              )));
                                },
                                child: Text(
                                  location ?? 'Select Location',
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
                            textInputAction: TextInputAction.done,
                            controller: _descriptionController,
                            textCapitalization: TextCapitalization.sentences,
                            maxLines: 5,
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Please add a description';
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
                  //check if the package is selected
                  if (_selectedPkg == null) {
                    setState(() {
                      isError = true;
                      error = 'Please select a package';
                    });
                    return;
                  } else if (location == null) {
                    setState(() {
                      isError = true;
                      error = 'Please select a location';
                    });
                    return;
                  } else {
                    setState(() {
                      isError = false;
                      error = null;
                    });
                  }

                  if (!_formKey.currentState!.validate()) {
                    return;
                  } else {
                    //make the booking request
                    EasyLoading.show(status: 'Please wait...');
                    int status = 0;
                    //     await Provider.of<BookingP>(context, listen: false)
                    //         .makeBookingRequest(BookingModel(
                    //   startDate: DateTime(
                    //       startDateTime.year,
                    //       startDateTime.month,
                    //       startDateTime.day,
                    //       startDateTime.hour),
                    //   endDate: DateTime(endDateTime.year, endDateTime.month,
                    //       endDateTime.day, endDateTime.hour),
                    //   bookingLocation: location,
                    //   bookingItemId: BookingItemBookingModel(
                    //     id: _selectedPkg.id,
                    //   ),
                    //   about: _descriptionController.text,
                    //   lat: myLocation!.latitude.toString(),
                    //   lng: myLocation!.longitude.toString(),
                    // ));
                    if (status == 201) {
                      EasyLoading.dismiss();
                      Navigator.of(context)
                          .push(MaterialPageRoute(builder: (context) {
                        return SuccessMessageScreen(
                            args: ScreenArguments(
                                title: 'Booking Request Sent',
                                message:
                                    'Your booking request has been sent successfully. We will notify you once the photographer responds to your request.',
                                message2:
                                    'Your request will be automatically rejected if there is no response from the photographer within 24 hours.',
                                button: 'Go To Photoshoots',
                                onPressed: () {
                                  GoRouter.of(context)
                                      .pushReplacement('/bottombarnew/1');
                                }));
                      }));
                      // ignore: use_build_context_synchronously
                      // GoRouter.of(context).push('/${SuccessMessageScreen.routeName}',
                      //     extra: ScreenArguments(
                      //         title: 'Booking Request Sent',
                      //         message:
                      //             'Your booking request has been sent successfully. We will notify you once the photgrapher responds to your request.',
                      //         message2:
                      //             'Your Request will be automatically rejected if no response from the photographer within 24 hours.',
                      //         button: 'Go To Photoshoots',
                      //         onPressed: () {
                      //           context.pushReplacement('/bottombarnew/1');
                      //         }));
                    } else {
                      EasyLoading.showError('Booking request failed');
                    }
                    EasyLoading.dismiss();
                  }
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
