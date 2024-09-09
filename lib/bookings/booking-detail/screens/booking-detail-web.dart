import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/widgets/header.dart';
import 'package:nyoko/bookings/create-booking/widgets/search_location_filed.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class BookingDetailWeb {
  static BookingDetailController bookingDetailController = Get.find();

  static show({
    context,
  }) {
    return showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
              backgroundColor: ColorConsts.kCardsColor,
              content: StatefulBuilder(builder: (context, setState) {
                return Obx(() => SingleChildScrollView(
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.4,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            Positioned(
                              right: 10,
                              top: 10,
                              child: InkResponse(
                                onTap: () {
                                  Navigator.of(context).pop();
                                },
                                child: const Icon(
                                  Icons.close,
                                  color: ColorConsts.kBodyTextColor,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const SizedBox(
                                  height: 20,
                                ),
                                BookingDetailWidgets.errorCard(),
                                ProfileController().isVerifiedPhotographer == false
                                    ? BookingDetailWidgets.topCard(
                                        isWeb: true,
                                        context: context,
                                        id: bookingDetailController
                                            .selectedBooking!
                                            .value
                                            .photographer
                                            ?.id,
                                        profilePicture: bookingDetailController
                                            .selectedBooking!
                                            .value
                                            .photographer
                                            ?.profilePhoto,
                                        name: bookingDetailController
                                            .selectedBooking!
                                            .value
                                            .bookingItemId
                                            ?.name,
                                        name2:
                                            '${bookingDetailController.selectedBooking!.value.photographer!.firstName!} ${bookingDetailController.selectedBooking!.value.photographer!.lastName!}')
                                    : BookingDetailWidgets.topCard(
                                        isWeb: true,
                                        context: context,
                                        id: bookingDetailController
                                            .selectedBooking!
                                            .value
                                            .photographer
                                            ?.id,
                                        profilePicture: bookingDetailController
                                            .selectedBooking!
                                            .value
                                            .user!
                                            .profilePhoto,
                                        name: bookingDetailController
                                            .selectedBooking!
                                            .value
                                            .bookingItemId
                                            ?.name,
                                        name2: "${bookingDetailController.selectedBooking!.value.user!.firstName!} ${bookingDetailController.selectedBooking!.value.user!.lastName!}"),

                                BookingDetailWidgets.dateTimeDurationCard(
                                    context),
                                //devider line
                                BookingDetailWidgets.dividerLine(),
                                BookingDetailWidgets.locationWidget(context),
                                BookingDetailWidgets.dividerLine(),

                                BookingDetailWidgets.description(),

                                BookingDetailWidgets.dividerLine(),
                                BookingDetailWidgets.paymentMethod(),
                                BookingDetailWidgets.dividerLine(),
                                BookingDetailWidgets.statusCard(),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ));
              }),
            ));
  }
}
