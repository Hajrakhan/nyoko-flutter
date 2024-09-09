import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/widgets/header.dart';
import 'package:nyoko/bookings/create-booking/widgets/search_location_filed.dart';
import 'package:nyoko/models/photogapherProfile.dart';

CreateBookingWeb({context, required PhotographerFullProfile profile}) {
  CreateBookingController createBookingController = Get.find();
  createBookingController.getCurrency();

  return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
            backgroundColor: ColorConsts.kBackgroundColor,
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
                              CreateReusedWidget.header(
                                  profilePhoto: profile.profilePhoto,
                                  name:
                                      '${profile.firstName ?? ''} ${profile.lastName ?? ''}'),
                              CreateReusedWidget.divider(),
                              CreateReusedWidget.ratingAndPrice(
                                  price: profile.bookingItems!.first.price!,
                                  totalRating: profile.totalRating!,
                                  totalReview: profile.totalReviews!),
                              CreateReusedWidget.errorSuccess(),
                              CreateReusedWidget.dateTimePackageForm(
                                  context, profile, true),
                              CreateReusedWidget.locationWidget(
                                  context, () => onLocationTap(context)),
                              CreateReusedWidget.bookingDescriptionWidget(
                                  context),
                              CreateReusedWidget.paymentMethod(),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: CreateReusedWidget.requestABookingButton(
                                    context, true),
                              ),
                              CreateReusedWidget.divider(),
                              CreateReusedWidget.PriceWidget(),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ));
            }),
          ));
}

onLocationTap(context) {
  print("hey");
  return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
          backgroundColor: ColorConsts.kBackgroundColor,
          content: StatefulBuilder(builder: (context, setState) {
            return Container(
              width: MediaQuery.of(context).size.width * 0.3,
              child: Column(
                children: [
                  SizedBox(
                    height: 70,
                    width: MediaQuery.of(context).size.width,
                    child: autoCompleteTextField(false),
                  ),
                ],
              ),
            );
          })));
}
