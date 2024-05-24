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
