import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/revise-booking.dart';
import 'package:nyoko/bookings/create-booking/widgets/CreateReusedWidget.dart';
import 'package:nyoko/bookings/create-booking/widgets/search_location_filed.dart';
import 'package:nyoko/bookings/create-booking/widgets/select-location-screen.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class CreateBookingWidgets {
  CreateBooking({context, required PhotographerFullProfile profile}) {
    CreateBookingController createBookingController = Get.find();
    createBookingController.getCurrency();

    return showDialog<void>(
        context: context,
        builder: (context) {
          return CustomDialog(
            padding: 0.0,
            width: MediaQuery.of(context).size.width * 0.45,
            widget: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CreateReusedWidget.header(
                    isWeb: true,
                    profilePhoto: profile.profilePhoto,
                    name:
                        '${profile.firstName ?? ''} ${profile.lastName ?? ''}'),
                CreateReusedWidget.divider(),
                CreateReusedWidget.ratingAndPrice(
                    isWeb: true,
                    price: profile.bookingItems!.first.price!,
                    totalRating: profile.totalRating!,
                    totalReview: profile.totalReviews!),
                CreateReusedWidget.errorSuccess(),
                CreateReusedWidget.dateTimePackageForm(context, profile, true),
                CreateReusedWidget.locationWidget(
                    context,
                    () => onLocationTap(
                        context: context,
                        myLocation: createBookingController.myLocation.value,
                        isMapDragged:
                            createBookingController.location.value == ""
                                ? true
                                : false,
                        location: createBookingController.location.value,
                        onLocationSelected: (value, _myLocation) {
                          String lat = _myLocation.latitude.toString();
                          String lng = _myLocation.longitude.toString();
                          createBookingController.location.value = value;
                          createBookingController.myLocation.value = LatLng(
                              double.parse(
                                  lat.length > 9 ? lat.substring(0, 9) : lat),
                              double.parse(
                                  lng.length > 9 ? lng.substring(0, 9) : lng));
                        })),
                CreateReusedWidget.bookingDescriptionWidget(context),
                CreateReusedWidget.paymentMethod(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child:
                      CreateReusedWidget.requestABookingButton(context, true),
                ),
                CreateReusedWidget.divider(),
                CreateReusedWidget.PriceWidget(),
              ],
            ),
          );
        });
  }

  reviseBooking({context, required BookingModel bookingModel, int? chatId}) {
    CreateBookingController createBookingController = Get.find();
    createBookingController.getCurrency();

    return showDialog<void>(
        context: context,
        builder: (context) {
          return CustomDialog(
            padding: 0.0,
            width: MediaQuery.of(context).size.width * 0.4,
            widget: reviseBookingForm(bookingModel, context, true, chatId),
          );
        });
  }

  onLocationTap(
      {context,
      LatLng? myLocation,
      final OnLocationSelected? onLocationSelected,
      String? location,
      bool? isMapDragged}) {
    CreateBookingController createBookingController = Get.find();
    Completer<GoogleMapController> _controller =
        Completer<GoogleMapController>();
    double height = MediaQuery.of(context).size.height;

    showDialog<void>(
        context: context,
        builder: (context) => CustomDialog(
              widget: StatefulBuilder(builder: (context, setState) {
                return Column(children: [
                  Container(
                    height: height * 0.09,
                    width: MediaQuery.of(context).size.width * 0.42,
                    child: autoCompleteTextField(false, isWeb: true),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 10,
                    ),
                    child: Stack(children: [
                      Container(
                        height: height * 0.5,
                        width: MediaQuery.of(context).size.width * 0.4,
                        color: ColorConsts.kCardsColor,
                        child: Stack(
                          children: <Widget>[
                            GoogleMap(
                              mapType: MapType.normal,
                              liteModeEnabled: false,
                              initialCameraPosition: CameraPosition(
                                target: myLocation!,
                                zoom: 15,
                              ),
                              mapToolbarEnabled: false,
                              myLocationEnabled: false,
                              myLocationButtonEnabled: false,
                              buildingsEnabled: false,
                              scrollGesturesEnabled: true,
                              zoomControlsEnabled: false,
                              zoomGesturesEnabled: true,
                              cameraTargetBounds: CameraTargetBounds.unbounded,
                              onCameraMove: (position) async {
                                FocusManager.instance.primaryFocus?.unfocus();
                                // Make center of the map as the picked location
                                setState(() {
                                  myLocation = createBookingController
                                          .searchController.text.isNotEmpty
                                      ? LatLng(
                                          position.target.latitude,
                                          position.target.longitude,
                                        )
                                      : myLocation;
                                });
                              },
                              onCameraIdle: () async {
                                FocusManager.instance.primaryFocus?.unfocus();
                              },
                              onMapCreated: (GoogleMapController controller) {
                                setState(() {
                                  createBookingController.mapController =
                                      controller;
                                  controller.moveCamera(
                                    CameraUpdate.newCameraPosition(
                                      CameraPosition(
                                        target: myLocation!,
                                        zoom: 15,
                                      ),
                                    ),
                                  );
                                });
                                _controller.complete(controller);
                              },
                            ),

                            //pick icon in center
                            Positioned(
                              top: height * 0.2 - 25,
                              left:
                                  MediaQuery.of(context).size.width * 0.2 - 25,
                              child: Container(
                                height: 50,
                                width: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(50),
                                  //little shadow
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      spreadRadius: 0.5,
                                      blurRadius: 10,
                                      offset: const Offset(
                                          0, 25), // changes position of shadow
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.location_on,
                                  size: 50,
                                  color: ColorConsts.kCancelButtonColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  //Confirm button
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 10,
                    ),
                    child: WebbuttonCustom(
                        title: "Select Location",
                        onPressed: () {
                          onLocationSelected!(
                            createBookingController.searchController.text,
                            myLocation!,
                          );
                          Navigator.of(context).pop();
                        },
                        context: context),
                  )
                ]);
              }),
            ));

    //  AlertDialog(
    //     backgroundColor: ColorConsts.popupColor,
    //     content: StatefulBuilder(builder: (context, setState) {
    //       return SizedBox(
    //           width: MediaQuery.of(context).size.width * 0.4,
    //           child:
    //               Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
    //             Row(
    //               mainAxisAlignment: MainAxisAlignment.end,
    //               children: [
    //                 InkResponse(
    //                   onTap: () {
    //                     Navigator.of(context).pop();
    //                   },
    //                   child: const Icon(
    //                     Icons.close,
    //                     color: ColorConsts.kBodyTextColor,
    //                   ),
    //                 )
    //               ],
    //             ),
    //             ListView.builder(
    //               shrinkWrap: true,
    //               itemCount: 1,
    //               itemBuilder: (context, snapshot) {
    //                 return Column(
    //                   children: [
    //                     Container(
    //                       height: height * 0.09,
    //                       width: MediaQuery.of(context).size.width * 0.42,
    //                       child: autoCompleteTextField(false, isWeb: true),
    //                     ),
    //                     // Container(
    //                     //   padding: const EdgeInsets.symmetric(
    //                     //     vertical: 0,
    //                     //     horizontal: 10,
    //                     //   ),
    //                     //   child: Stack(children: [
    //                     //     Container(
    //                     //       height: height * 0.5,
    //                     //       width:
    //                     //           MediaQuery.of(context).size.width * 0.4,
    //                     //       color: ColorConsts.kCardsColor,
    //                     //       child: Stack(
    //                     //         children: <Widget>[
    //                     //           GoogleMap(
    //                     //             mapType: MapType.normal,
    //                     //             liteModeEnabled: false,
    //                     //             initialCameraPosition: CameraPosition(
    //                     //               target: myLocation!,
    //                     //               zoom: 15,
    //                     //             ),
    //                     //             mapToolbarEnabled: false,
    //                     //             myLocationEnabled: false,
    //                     //             myLocationButtonEnabled: false,
    //                     //             buildingsEnabled: false,
    //                     //             scrollGesturesEnabled: true,
    //                     //             zoomControlsEnabled: false,
    //                     //             zoomGesturesEnabled: true,
    //                     //             cameraTargetBounds:
    //                     //                 CameraTargetBounds.unbounded,
    //                     //             onCameraMove: (position) async {
    //                     //               FocusManager.instance.primaryFocus
    //                     //                   ?.unfocus();
    //                     //               // Make center of the map as the picked location
    //                     //               setState(() {
    //                     //                 myLocation = createBookingController
    //                     //                         .searchController
    //                     //                         .text
    //                     //                         .isNotEmpty
    //                     //                     ? LatLng(
    //                     //                         position.target.latitude,
    //                     //                         position.target.longitude,
    //                     //                       )
    //                     //                     : myLocation;
    //                     //               });
    //                     //             },
    //                     //             onCameraIdle: () async {
    //                     //               FocusManager.instance.primaryFocus
    //                     //                   ?.unfocus();
    //                     //             },
    //                     //             onMapCreated:
    //                     //                 (GoogleMapController controller) {
    //                     //               setState(() {
    //                     //                 createBookingController
    //                     //                     .mapController = controller;
    //                     //                 controller.moveCamera(
    //                     //                   CameraUpdate.newCameraPosition(
    //                     //                     CameraPosition(
    //                     //                       target: myLocation!,
    //                     //                       zoom: 15,
    //                     //                     ),
    //                     //                   ),
    //                     //                 );
    //                     //               });
    //                     //               _controller.complete(controller);
    //                     //             },
    //                     //           ),

    //                     //           //pick icon in center
    //                     //           Positioned(
    //                     //             top: height * 0.2 - 25,
    //                     //             left:
    //                     //                 MediaQuery.of(context).size.width *
    //                     //                         0.2 -
    //                     //                     25,
    //                     //             child: Container(
    //                     //               height: 50,
    //                     //               width: 50,
    //                     //               decoration: BoxDecoration(
    //                     //                 borderRadius:
    //                     //                     BorderRadius.circular(50),
    //                     //                 //little shadow
    //                     //                 boxShadow: [
    //                     //                   BoxShadow(
    //                     //                     color: Colors.black
    //                     //                         .withOpacity(0.3),
    //                     //                     spreadRadius: 0.5,
    //                     //                     blurRadius: 10,
    //                     //                     offset: const Offset(0,
    //                     //                         25), // changes position of shadow
    //                     //                   ),
    //                     //                 ],
    //                     //               ),
    //                     //               child: const Icon(
    //                     //                 Icons.location_on,
    //                     //                 size: 50,
    //                     //                 color:
    //                     //                     ColorConsts.kCancelButtonColor,
    //                     //               ),
    //                     //             ),
    //                     //           ),
    //                     //         ],
    //                     //       ),
    //                     //     ),
    //                     //   ]),
    //                     // ),
    //                     // const SizedBox(
    //                     //   height: 20,
    //                     // ),
    //                     // //Confirm button
    //                     // Container(
    //                     //   padding: const EdgeInsets.symmetric(
    //                     //     vertical: 0,
    //                     //     horizontal: 10,
    //                     //   ),
    //                     //   child: WebbuttonCustom(
    //                     //       title: "Select Location",
    //                     //       onPressed: () {
    //                     //         onLocationSelected!(
    //                     //           createBookingController
    //                     //               .searchController.text,
    //                     //           myLocation!,
    //                     //         );
    //                     //         Navigator.of(context).pop();
    //                     //       },
    //                     //       context: context),
    //                     // )

    //                   ],
    //                 );
    //               },
    //             )
    //           ]));
    //     })));
  }
}
