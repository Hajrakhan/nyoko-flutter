import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/widgets/timerangepick.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class CreateReusedWidget {
  PhotoshootController photoshootController = Get.find();
  static Widget header({String? profilePhoto, String? name, isWeb}) {
    CreateBookingController createBookingController = Get.find();

    return Obx(() => Container(
        padding: isWeb
            ? const EdgeInsets.only(bottom: 12, left: 27, right: 27)
            : const EdgeInsets.all(27),
        child: Row(
          children: [
            profilePhoto == "" || profilePhoto == null
                ? defaultUserIcon()
                : CircleAvatar(
                    radius: 35,
                    backgroundImage: NetworkImage(profilePhoto ?? ''),
                  ),
            const SizedBox(
              width: 10,
            ),
            Flexible(
              child: createBookingController.selectedPkg!.value.name != null
                  ? RichText(
                      text: TextSpan(
                        text: createBookingController.selectedPkg!.value.name !=
                                null
                            ? '${createBookingController.selectedPkg!.value!.name} '
                            : "",
                        style: AppStyles.mediumSemiBoldBody(),
                        children: [
                          TextSpan(
                              text: 'Photoshoot with ',
                              style: AppStyles.mediumBody()),
                          const TextSpan(
                            text: '\n',
                          ),
                          TextSpan(
                              text: name?.capitalize,
                              style: AppStyles.mediumSemiBoldBody()),
                        ],
                      ),
                    )
                  : RichText(
                      text: TextSpan(
                        text: 'Select a Photoshoot with ',
                        style: AppStyles.mediumBody(),
                        children: [
                          TextSpan(
                              text: name,
                              style: AppStyles.mediumSemiBoldBody()),
                        ],
                      ),
                    ),
            ),
          ],
        )));
  }

  static ratingAndPrice(
          {required String price,
          double? totalRating,
          required int totalReview,
          required bool isWeb}) =>
      Container(
        padding: EdgeInsets.only(
          top: isWeb ? 12 : 30,
          left: 20,
          bottom: isWeb ? 12 : 27,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Starting at ${price}', style: AppStyles.mediumSemiBoldBody()),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                color: ColorConsts.kPendingButtonColor,
              ),
              const SizedBox(width: 5),
              Text(
                  totalRating == null
                      ? '0.0 (0)'
                      : '${totalRating.toStringAsFixed(1)} ($totalReview)',
                  style: AppStyles.smallBodySemiBold(
                      ColorConsts.kHeadingsAndLogosColor)),
            ],
          )
        ]),
      );

  static Widget errorSuccess() {
    CreateBookingController createBookingController = Get.find();

    return Obx(
      () => createBookingController.error.value != ""
          ? Container(
              padding: const EdgeInsets.only(bottom: 10, left: 20, right: 20),
              child: InfoWidget(
                content: createBookingController.error.value,
                type: createBookingController.isError.value == true
                    ? AppString.error
                    : AppString.success,
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  static Widget dateTimePackageForm(
      context, PhotographerFullProfile profile, bool? isWeb) {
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
                  datePicker(context),
                  verticalDivider(),
                  timePickerWidget(context, profile.busyHours, isWeb),
                ],
              ),
            ),
            divider(),
            packagedropdown(profile.bookingItems!),
          ],
        ),
      ),
    );
  }

  static Widget locationWidget(context, Function() onTap) {
    CreateBookingController createBookingController = Get.find();

    return Container(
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
                Text("LOCATION", style: AppStyles.h10SemiBold()),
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
                          onTap: onTap,
                          child: Text(
                            createBookingController.location.value == ""
                                ? 'Select Location'
                                : createBookingController.location.value,
                            style: createBookingController.location.value == ""
                                ? AppStyles.smallBodySemiBold(
                                    ColorConsts.kBodyTextColor)
                                : const TextStyle(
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
    );
  }

  static Widget bookingDescriptionWidget(context, isWeb) {
    CreateBookingController createBookingController = Get.find();

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: ColorConsts.kBodyTextColor,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.only(top: 12, bottom: 10),
      width: double.infinity,
      child: TextFormField(
          controller: createBookingController.descriptionController.value,
          maxLines: 14,
          minLines: isWeb ? 5 : 9,
          maxLength: 500,
          keyboardType: TextInputType.text,
          autofocus: false,
          onFieldSubmitted: (value) {
            FocusScope.of(context).nextFocus();
          },
          enableSuggestions: false,
          cursorColor: ColorConsts.kHeadingsAndLogosColor,
          textInputAction: TextInputAction.next,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
            color: ColorConsts.kHeadingsAndLogosColor,
          ),
          decoration: InputDecoration(
            labelText: "BOOKING DESCRIPTION",
            labelStyle: AppStyles.h10SemiBold(),
            floatingLabelStyle: const TextStyle(
              color: ColorConsts.kBodyTextColor,
              fontWeight: FontWeight.w600,
              fontSize: 14.0,
            ),
            alignLabelWithHint: true,
            isDense: true,
            contentPadding:
                const EdgeInsets.only(left: 20, top: 0, bottom: 10, right: 20),
            filled: true,
            counterStyle: const TextStyle(
              color: ColorConsts.kHeadingsAndLogosColor,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w400,
              fontSize: 11,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          )),
    );
  }

  static timePickerWidget(context, busyHours1, isWeb) {
    CreateBookingController createBookingController = Get.find();

    return Expanded(
        child: Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("TIME", style: AppStyles.h10SemiBold()),
              const Icon(
                Icons.access_time,
                size: 11,
                color: ColorConsts.kBodyTextColor,
              ),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
              onTap: () {
                showDialog(
                  useSafeArea: true,
                  context: context,
                  barrierColor: Colors.black.withOpacity(0.9),
                  builder: (context) {
                    List<BusyHours> busyHours = [];

                    busyHours = busyHours1 ?? [];

                    List<DateTime> busyHoursList = [];

                    for (var i = 0; i < busyHours.length; i++) {
                      DateTime currentStartDateTime =
                          busyHours[i].startDateTime;
                      DateTime currentEndDateTime = busyHours[i].endDateTime;

                      // Check if the start date is today
                      if (currentStartDateTime.day == DateTime.now().day &&
                          currentStartDateTime.month == DateTime.now().month &&
                          currentStartDateTime.year == DateTime.now().year) {
                        // Check if the current hour has passed
                        if (currentStartDateTime.isBefore(DateTime.now())) {
                          continue; // Skip hours that have passed
                        }
                      }

                      // Add each hour between startDateTime and endDateTime to busyHoursList
                      DateTime currentHour = currentStartDateTime;
                      while (currentHour.isBefore(currentEndDateTime) ||
                          currentHour.isAtSameMomentAs(currentEndDateTime)) {
                        busyHoursList.add(currentHour);
                        currentHour = currentHour.add(const Duration(hours: 1));
                      }
                    }

                    busyHoursList = busyHoursList
                        .where((element) =>
                            element.day ==
                                createBookingController
                                    .startDateTime.value.day &&
                            element.month ==
                                createBookingController
                                    .startDateTime.value.month &&
                            element.year ==
                                createBookingController
                                    .startDateTime.value.year)
                        .toList();
                    print(
                      createBookingController.isToday.value
                          ? DateTime.now()
                          : createBookingController.startDateTime.value,
                    );
                    return TimeRangePickCustom(
                      isWeb: isWeb,
                      busyHours: busyHoursList,
                      selectedDate: createBookingController.isToday.value
                          ? DateTime.now()
                          : createBookingController.startDateTime.value,
                      onDateRangeSelected:
                          createBookingController.onDateRangeSelected,
                    );
                  },
                );
              },
              child: Text(
                  '${dateTimeConverterWhole(createBookingController.startDateTime.value, timeOnly: true, round: true)} - ${dateTimeConverterWhole(createBookingController.endDateTime.value, timeOnly: true, round: true)}',
                  style: AppStyles.smallBodySemiBold(
                    ColorConsts.kHeadingsAndLogosColor,
                  ))),
        ],
      ),
    ));
  }

  static Widget paymentMethod() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                Text("PAYMENT METHOD", style: AppStyles.h10SemiBold()),
                const SizedBox(height: 8),
                const Row(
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
                const SizedBox(height: 15),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget PriceWidget() {
    CreateBookingController createBookingController = Get.find();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Price: ',
            style: TextStyle(
              fontSize: 18,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w800,
            ),
          ),
          Obx(() => createBookingController.selectedPkg != null &&
                  createBookingController.currency.value != ""
              ? FutureBuilder<Map<String, int>>(
                  future: createBookingController.getTotalPrice(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Text('${createBookingController.currency.value} 0',
                          style: AppStyles.bodySemiBold());
                    } else if (snapshot.hasData) {
                      return Text(
                          '${createBookingController.currency.value} ${snapshot.data?['total']}',
                          style: AppStyles.bodySemiBold());
                    } else {
                      return Text('${createBookingController.currency.value} 0',
                          style: AppStyles.bodySemiBold());
                    }
                  },
                )
              : Text('${createBookingController.currency.value} 0',
                  style: AppStyles.bodySemiBold()))
        ],
      ),
    );
  }

  static Widget datePicker(context) {
    CreateBookingController createBookingController = Get.find();

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("DATE", style: AppStyles.h10SemiBold()),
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
                    initialDate: createBookingController.startDateTime.value,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2050),
                    initialEntryMode: DatePickerEntryMode.calendar,
                    builder: (context, child) {
                      return child!;
                    }

                    //avoid selecting past dates
                    ).then((value) {
                  createBookingController.onDateChanged(value!);
                })
              },
              child: Text(
                  '${dateTimeConverterWhole(createBookingController.startDateTime.value, round: true, dateOnly: true)} ',
                  style: AppStyles.smallBodySemiBold(
                    ColorConsts.kHeadingsAndLogosColor,
                  )),
            ),
          )
        ],
      ),
    );
  }

  static Widget packagedropdown(List<BookingItem> bookingItems) {
    CreateBookingController createBookingController = Get.find();
    print(createBookingController.selectedPkg!.value);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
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
          //   SizedBox(
          //     width: double.infinity,
          //     child: DropdownButtonFormField(
          //       isExpanded: true,
          //       dropdownColor: ColorConsts.kCardsColor.withOpacity(0.9),
          //       value: createBookingController.selectedPkg?.value,
          //       decoration: const InputDecoration(
          //         border: InputBorder.none,
          //       ),
          //       borderRadius: BorderRadius.circular(6),
          //       hint: Text(
          //         'Select Package',
          //         style: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
          //       ),
          //       style: const TextStyle(
          //         fontSize: 16,
          //         color: Colors.white,
          //         fontWeight: FontWeight.bold,
          //       ),
          //       selectedItemBuilder: (context) {
          //         return bookingItems!
          //             .map((e) => Text(
          //                   '${e.name} - ${e.price}/hr',
          //                   maxLines: 1,
          //                   style: const TextStyle(
          //                     fontSize: 16,
          //                     color: ColorConsts.kHeadingsAndLogosColor,
          //                     fontWeight: FontWeight.w600,
          //                   ),
          //                 ))
          //             .toList()
          //             .reversed
          //             .toList();
          //       },
          //       items: [
          //         ...bookingItems
          //                 ?.map((e) => DropdownMenuItem(
          //                       value: e,
          //                       child: Container(
          //                         padding: const EdgeInsets.all(12),
          //                         decoration: BoxDecoration(
          //                           color: ColorConsts.kCardsColor,
          //                           borderRadius: BorderRadius.circular(6),
          //                         ),
          //                         child: Row(
          //                           mainAxisAlignment:
          //                               MainAxisAlignment.spaceBetween,
          //                           children: [
          //                             Flexible(
          //                               child: Text(
          //                                 '  ${e.name}',
          //                                 overflow: TextOverflow.ellipsis,
          //                               ),
          //                             ),
          //                             Text('${e.price}/hr'),
          //                           ],
          //                         ),
          //                       ),
          //                     ))
          //                 .toList()
          //                 .reversed
          //                 .toList() ??
          //             [],
          //       ],
          //       onChanged: (value) {
          //         createBookingController.selectedPkg!.value =
          //             value as BookingItem;
          //       },
          //     ),
          //   )
          SizedBox(
            width: double.infinity,
            child: DropdownButtonFormField<BookingItem>(
              isExpanded: true,
              dropdownColor: ColorConsts.kCardsColor.withOpacity(0.9),
              value: createBookingController.selectedPkg!.value.id == null
                  ? null
                  : createBookingController.selectedPkg!.value,
              decoration: const InputDecoration(
                border: InputBorder.none,
              ),
              borderRadius: BorderRadius.circular(6),
              hint: Text(
                'Select Package',
                style: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
              ),
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              selectedItemBuilder: (context) {
                return bookingItems
                        ?.map((e) => Text(
                              '${e.name} - ${e.price}/hr',
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 16,
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ))
                        .toList()
                        .reversed
                        .toList() ??
                    [];
              },
              items: bookingItems
                      ?.map((e) => DropdownMenuItem<BookingItem>(
                            value: e,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: ColorConsts.kCardsColor,
                                borderRadius: BorderRadius.circular(6),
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
                      .toList()
                      .reversed
                      .toList() ??
                  [],
              onChanged: (value) {
                if (value != null) {
                  createBookingController.selectedPkg!.value = value;
                }
              },
            ),
          )
        ],
      ),
    );
  }

  static Widget divider() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Divider(
          thickness: 1,
          color: ColorConsts.kBodyTextColor,
        ),
      );
  static verticalDivider() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 10),
        width: 1,
        height: 60,
        color: ColorConsts.kBodyTextColor,
      );
}
