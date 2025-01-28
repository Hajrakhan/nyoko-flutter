import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/widgets/CreateReusedWidget.dart';
import 'package:nyoko/bookings/create-booking/widgets/timerangepick.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:shimmer/shimmer.dart';

class CreateWebReusedWidget {
  PhotoshootController photoshootController = Get.find();

  static Widget widgetBorder(Widget widget, {double padding = 7}) {
    return Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: ColorConsts.kBodyTextColor,
            width: 0.7,
          ),
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: padding),
        child: widget);
  }

  firstWidget(profile) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CreateReusedWidget.header(
              isWeb: true,
              profilePhoto: profile!.profilePhoto,
              name: '${profile!.firstName ?? ''} ${profile!.lastName ?? ''}'),
          CreateWebReusedWidget.ratingAndPriceWeb(
              price:
                  '${profile!.bookingItems!.first.price!.split(" ").first} ${profile!.minPrice!}',
              totalRating: profile!.totalRating!,
              totalReview: profile!.totalReviews!),
        ],
      );

  static ratingAndPriceWeb({
    required String price,
    double? totalRating,
    required int totalReview,
  }) =>
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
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
      ]);

  static Widget locationWidget(context, Function() onTap) {
    CreateBookingController createBookingController = Get.find();

    return Expanded(
      child: widgetBorder(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("LOCATION", style: AppStyles.h10SemiBold()),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: ColorConsts.kCancelButtonColor,
                  size: 18,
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
          ],
        ),
      ),
    );
  }

  static Widget bookingDescriptionWidget(
    context,
  ) {
    CreateBookingController createBookingController = Get.find();

    return widgetBorder(
      TextFormField(
          controller: createBookingController.descriptionController.value,
          maxLines: 10,
          minLines: 3,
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
                const EdgeInsets.only(top: 8, bottom: 10, right: 20),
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
    PhotographerController photographerController = Get.find();
    return Expanded(
      child: widgetBorder(
        padding: 9,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("TIME", style: AppStyles.h10SemiBold()),
                const SizedBox(height: 5),
                photographerController.loading.value == true
                    ? Shimmer.fromColors(
                        baseColor: ColorConsts.kCardsColor,
                        highlightColor:
                            ColorConsts.kBodyTextColor.withOpacity(0.3),
                        child: Container(
                          color: ColorConsts.kCardsColor,
                          height: 20,
                          width: 100,
                        ))
                    : GestureDetector(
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

                                // Add each hour between startDateTime and endDateTime to busyHoursList
                                DateTime currentHour = currentStartDateTime;
                                while (currentHour
                                        .isBefore(currentEndDateTime) ||
                                    currentHour
                                        .isAtSameMomentAs(currentEndDateTime)) {
                                  busyHoursList.add(currentHour);
                                  currentHour =
                                      currentHour.add(const Duration(hours: 1));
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

                              return TimeRangePickCustom(
                                isWeb: isWeb,
                                busyHours: busyHoursList,
                                selectedDate:
                                    createBookingController.isToday.value
                                        ? DateTime.now()
                                        : createBookingController
                                            .startDateTime.value,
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
            const Icon(
              Icons.access_time,
              size: 20,
              color: ColorConsts.kBodyTextColor,
            ),
          ],
        ),
      ),
    );
  }

  static Widget paymentMethod() {
    return widgetBorder(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("PAYMENT METHOD", style: AppStyles.h10SemiBold()),
          const SizedBox(height: 5),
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
        ],
      ),
    );
  }

  static Widget PriceWidget() {
    CreateBookingController createBookingController = Get.find();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TOTAL PRICE: ',
          style: TextStyle(
            fontSize: 18,
            color: ColorConsts.kBodyTextColor,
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
    );
  }

  static Widget datePickerWeb(context) {
    CreateBookingController createBookingController = Get.find();

    return Expanded(
      child: widgetBorder(
        padding: 9,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("DATE", style: AppStyles.h10SemiBold()),
                const SizedBox(height: 5),
                Obx(
                  () => GestureDetector(
                    onTap: () => {
                      showDatePicker(
                          context: context,
                          initialDate:
                              createBookingController.startDateTime.value,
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
            const Icon(
              Icons.date_range_outlined,
              size: 20,
              color: ColorConsts.kBodyTextColor,
            ),
          ],
        ),
      ),
    );
  }

  static Widget packagedropdown(List<BookingItem> bookingItems) {
    CreateBookingController createBookingController = Get.find();
    PhotographerController photographerController = Get.find();

    return Expanded(
      child: widgetBorder(
          padding: 3,
          photographerController.loading.value == true
              ? Shimmer.fromColors(
                  baseColor: ColorConsts.kCardsColor,
                  highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
                  child: Container(
                      color: ColorConsts.kCardsColor, height: 40, width: 100))
              : DropdownButtonFormField<BookingItem>(
                  dropdownColor: ColorConsts.kCardsColor.withOpacity(0.9),
                  value: createBookingController.selectedPkg!.value.id == null
                      ? null
                      : createBookingController.selectedPkg!.value,
                  decoration: InputDecoration(
                    labelText: "PACKAGE",
                    labelStyle: AppStyles.h10SemiBold(),
                    floatingLabelStyle: const TextStyle(
                      color: ColorConsts.kBodyTextColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.0,
                    ),
                    border: InputBorder.none,
                  ),
                  hint: Text(
                    'Select Package',
                    style:
                        AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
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
                )),
    );
  }

  static Widget divider() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Divider(
          thickness: 1,
          color: ColorConsts.kBodyTextColor,
        ),
      );
}
