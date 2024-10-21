import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/becomeaph/become-photographer-web.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/widgets/CreateReusedWidget.dart';
import 'package:nyoko/bookings/create-booking/widgets/search_location_filed.dart';
import 'package:nyoko/bookings/create-booking/widgets/select-location-screen.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class CreateBookingWidgets {
  CreateBooking({context, required PhotographerFullProfile profile}) {
    CreateBookingController createBookingController = Get.find();
    createBookingController.getCurrency();

    return alertBox1(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CreateReusedWidget.header(
                profilePhoto: profile.profilePhoto,
                name: '${profile.firstName ?? ''} ${profile.lastName ?? ''}'),
            CreateReusedWidget.divider(),
            CreateReusedWidget.ratingAndPrice(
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
                    isMapDragged: createBookingController.location.value == ""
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
              child: CreateReusedWidget.requestABookingButton(context, true),
            ),
            CreateReusedWidget.divider(),
            CreateReusedWidget.PriceWidget(),
          ],
        ),
        context);
  }

  reviseBooking({context, required BookingModel profile}) {
    CreateBookingController createBookingController = Get.find();
    createBookingController.getCurrency();

    return alertBox1(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CreateReusedWidget.header(
                profilePhoto: profile.photographer!.profilePhoto,
                name:
                    '${profile.photographer!.firstName ?? ''} ${profile.photographer!.lastName ?? ''}'),
            CreateReusedWidget.divider(),
            CreateReusedWidget.ratingAndPrice(
                price: createBookingController.profileController
                        .photographerProfile.value.bookingItems?.first.price ??
                    "",
                totalRating: createBookingController
                    .profileController.photographerProfile.value.totalRating,
                totalReview: createBookingController
                    .profileController.photographerProfile.value.totalReviews!),
            CreateReusedWidget.errorSuccess(),
            // CreateReusedWidget.dateTimePackageForm(
            //     context, profile.photographer!, true),
            CreateReusedWidget.locationWidget(
                context,
                () => onLocationTap(
                    context: context,
                    myLocation: createBookingController.myLocation.value,
                    isMapDragged: createBookingController.location.value == ""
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
              child: CreateReusedWidget.requestABookingButton(context, true),
            ),
            CreateReusedWidget.divider(),
            CreateReusedWidget.PriceWidget(),
          ],
        ),
        context);
  }

  alertBox1(Widget widget, context) {
    final yourScrollController = ScrollController();

    return showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
              contentPadding: EdgeInsets.all(0),
              backgroundColor: ColorConsts.kBackgroundColor,
              content: StatefulBuilder(builder: (context, setState) {
                return RawScrollbar(
                  thumbColor: ColorConsts.kCardsColor,
                  radius: const Radius.circular(20),
                  thumbVisibility: true,
                  controller: yourScrollController,
                  thickness: 10,
                  trackVisibility: true,
                  child: SingleChildScrollView(
                    controller: yourScrollController,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.4,
                      padding: EdgeInsets.all(20),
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
                          widget
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ));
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

    showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
            backgroundColor: ColorConsts.popupColor,
            content: StatefulBuilder(builder: (context, setState) {
              return SizedBox(
                  width: MediaQuery.of(context).size.width * 0.4,
                  child: Column(children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        InkResponse(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: const Icon(
                            Icons.close,
                            color: ColorConsts.kBodyTextColor,
                          ),
                        )
                      ],
                    ),
                    Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 0,
                          horizontal: 15,
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: 1,
                          itemBuilder: (context, snapshot) {
                            return Column(
                              children: [
                                SizedBox(
                                  height: 70,
                                  width:
                                      MediaQuery.of(context).size.width * 0.4,
                                  child:
                                      autoCompleteTextField(false, isWeb: true),
                                ),

                                Stack(children: [
                                  Container(
                                    height: MediaQuery.of(context).size.height *
                                        0.53,
                                    width:
                                        MediaQuery.of(context).size.width * 0.4,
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
                                          cameraTargetBounds:
                                              CameraTargetBounds.unbounded,
                                          onCameraMove: (position) async {
                                            FocusManager.instance.primaryFocus
                                                ?.unfocus();
                                            // Make center of the map as the picked location
                                            setState(() {
                                              myLocation =
                                                  createBookingController
                                                          .searchController
                                                          .text
                                                          .isNotEmpty
                                                      ? LatLng(
                                                          position
                                                              .target.latitude,
                                                          position
                                                              .target.longitude,
                                                        )
                                                      : myLocation;
                                            });
                                          },
                                          onCameraIdle: () async {
                                            FocusManager.instance.primaryFocus
                                                ?.unfocus();
                                            //user dragged map
                                            if (isMapDragged!) {
                                              final GoogleMapController
                                                  controller =
                                                  await _controller.future;

                                              final LatLng latLng =
                                                  await controller.getLatLng(
                                                ScreenCoordinate(
                                                  x: (MediaQuery.of(context)
                                                              .size
                                                              .width *
                                                          0.5)
                                                      .floor(),
                                                  y: ((MediaQuery.of(context)
                                                              .size
                                                              .height) *
                                                          0.70 /
                                                          2)
                                                      .floor(),
                                                ),
                                              );
                                              print('placemark1212s');

                                              final List<Placemark> placemarks =
                                                  await placemarkFromCoordinates(
                                                      latLng.latitude,
                                                      latLng.longitude);
                                              print('placemarks');
                                              setState(() {
                                                // ignore: unnecessary_null_comparison
                                                createBookingController
                                                    .searchController
                                                    .text = placemarks.first !=
                                                        ""
                                                    ? '${placemarks.first.street},${placemarks.first.locality},${placemarks.first.name}'
                                                    : '';
                                              });
                                            }
                                            //location changed programatically
                                            else {
                                              isMapDragged = true;
                                            }
                                          },
                                          onMapCreated:
                                              (GoogleMapController controller) {
                                            setState(() {
                                              createBookingController
                                                  .mapController = controller;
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
                                          top: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.2 -
                                              25,
                                          left: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.2 -
                                              25,
                                          child: Container(
                                            height: 50,
                                            width: 50,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(50),
                                              //little shadow
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.3),
                                                  spreadRadius: 0.5,
                                                  blurRadius: 10,
                                                  offset: const Offset(0,
                                                      25), // changes position of shadow
                                                ),
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.location_on,
                                              size: 50,
                                              color: ColorConsts
                                                  .kCancelButtonColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ]),
                                const SizedBox(
                                  height: 20,
                                ),
                                //Confirm button
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: SizedBox(
                                    height: 50,
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        onLocationSelected!(
                                          createBookingController
                                              .searchController.text,
                                          myLocation!,
                                        );
                                        Navigator.of(context).pop();
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            ColorConsts.kHeadingsAndLogosColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: const Text(
                                        'Select Location',
                                        style: TextStyle(
                                          color: ColorConsts.kBackgroundColor,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ))
                  ]));
            })));

    // showDialog<void>(
    //     context: context,
    //     builder: (context) => AlertDialog(
    //           backgroundColor: ColorConsts.popupColor,
    //           content: StatefulBuilder(builder: (context, setState) {
    //             return SizedBox(
    //                 width: MediaQuery.of(context).size.width * 0.4,
    //                 child: Column(
    //                   mainAxisSize: MainAxisSize.min,
    //                   children: <Widget>[
    //                     Row(
    //                       mainAxisAlignment: MainAxisAlignment.end,
    //                       children: [
    //                         WebReusedWidgets().backButton(context),
    //                       ],
    //                     ),
    //                     const SizedBox(height: 10),
    //                     //     ListView.builder(
    //                     //       shrinkWrap: true,
    //                     //       itemCount: 1,
    //                     //       itemBuilder: (context, snapshot) {
    //                     //         return Column(
    //                     //           children: [
    //                     //             SizedBox(
    //                     //               height: 70,
    //                     //               width: MediaQuery.of(context).size.width,
    //                     //               child: autoCompleteTextField(false),
    //                     //             ),

    //                     //     //         Stack(children: [
    //                     //     //           Container(
    //                     //     //             height: MediaQuery.of(context).size.height *
    //                     //     //                 0.53,
    //                     //     //             width:
    //                     //     //                 MediaQuery.of(context).size.width * 0.4,
    //                     //     //             color: ColorConsts.kCardsColor,
    //                     //     //             child: Stack(
    //                     //     //               children: <Widget>[
    //                     //     //                 GoogleMap(
    //                     //     //                   mapType: MapType.normal,
    //                     //     //                   liteModeEnabled: false,
    //                     //     //                   initialCameraPosition: CameraPosition(
    //                     //     //                     target: myLocation!,
    //                     //     //                     zoom: 15,
    //                     //     //                   ),
    //                     //     //                   mapToolbarEnabled: false,
    //                     //     //                   myLocationEnabled: false,
    //                     //     //                   myLocationButtonEnabled: false,
    //                     //     //                   buildingsEnabled: false,
    //                     //     //                   scrollGesturesEnabled: true,
    //                     //     //                   zoomControlsEnabled: false,
    //                     //     //                   zoomGesturesEnabled: true,
    //                     //     //                   cameraTargetBounds:
    //                     //     //                       CameraTargetBounds.unbounded,
    //                     //     //                   onCameraMove: (position) async {
    //                     //     //                     FocusManager.instance.primaryFocus
    //                     //     //                         ?.unfocus();
    //                     //     //                     // Make center of the map as the picked location
    //                     //     //                     setState(() {
    //                     //     //                       myLocation =
    //                     //     //                           createBookingController
    //                     //     //                                   .searchController
    //                     //     //                                   .text
    //                     //     //                                   .isNotEmpty
    //                     //     //                               ? LatLng(
    //                     //     //                                   position
    //                     //     //                                       .target.latitude,
    //                     //     //                                   position
    //                     //     //                                       .target.longitude,
    //                     //     //                                 )
    //                     //     //                               : myLocation;
    //                     //     //                     });
    //                     //     //                   },
    //                     //     //                   onCameraIdle: () async {
    //                     //     //                     FocusManager.instance.primaryFocus
    //                     //     //                         ?.unfocus();
    //                     //     //                     //user dragged map
    //                     //     //                     if (isMapDragged!) {
    //                     //     //                       final GoogleMapController
    //                     //     //                           controller =
    //                     //     //                           await _controller.future;

    //                     //     //                       final LatLng latLng =
    //                     //     //                           await controller.getLatLng(
    //                     //     //                         ScreenCoordinate(
    //                     //     //                           x: (MediaQuery.of(context)
    //                     //     //                                       .size
    //                     //     //                                       .width *
    //                     //     //                                   0.5)
    //                     //     //                               .floor(),
    //                     //     //                           y: ((MediaQuery.of(context)
    //                     //     //                                       .size
    //                     //     //                                       .height) *
    //                     //     //                                   0.70 /
    //                     //     //                                   2)
    //                     //     //                               .floor(),
    //                     //     //                         ),
    //                     //     //                       );
    //                     //     //                       print('placemark1212s');

    //                     //     //                       final List<Placemark> placemarks =
    //                     //     //                           await placemarkFromCoordinates(
    //                     //     //                               latLng.latitude,
    //                     //     //                               latLng.longitude);
    //                     //     //                       print('placemarks');
    //                     //     //                       setState(() {
    //                     //     //                         // ignore: unnecessary_null_comparison
    //                     //     //                         createBookingController
    //                     //     //                             .searchController
    //                     //     //                             .text = placemarks.first !=
    //                     //     //                                 ""
    //                     //     //                             ? '${placemarks.first.street},${placemarks.first.locality},${placemarks.first.name}'
    //                     //     //                             : '';
    //                     //     //                       });
    //                     //     //                     }
    //                     //     //                     //location changed programatically
    //                     //     //                     else {
    //                     //     //                       isMapDragged = true;
    //                     //     //                     }
    //                     //     //                   },
    //                     //     //                   onMapCreated:
    //                     //     //                       (GoogleMapController controller) {
    //                     //     //                     setState(() {
    //                     //     //                       createBookingController
    //                     //     //                           .mapController = controller;
    //                     //     //                       controller.moveCamera(
    //                     //     //                         CameraUpdate.newCameraPosition(
    //                     //     //                           CameraPosition(
    //                     //     //                             target: myLocation!,
    //                     //     //                             zoom: 15,
    //                     //     //                           ),
    //                     //     //                         ),
    //                     //     //                       );
    //                     //     //                     });
    //                     //     //                     _controller.complete(controller);
    //                     //     //                   },
    //                     //     //                 ),

    //                     //     //                 //pick icon in center
    //                     //     //                 Positioned(
    //                     //     //                   top: MediaQuery.of(context)
    //                     //     //                               .size
    //                     //     //                               .width *
    //                     //     //                           0.2 -
    //                     //     //                       25,
    //                     //     //                   left: MediaQuery.of(context)
    //                     //     //                               .size
    //                     //     //                               .width *
    //                     //     //                           0.2 -
    //                     //     //                       25,
    //                     //     //                   child: Container(
    //                     //     //                     height: 50,
    //                     //     //                     width: 50,
    //                     //     //                     decoration: BoxDecoration(
    //                     //     //                       borderRadius:
    //                     //     //                           BorderRadius.circular(50),
    //                     //     //                       //little shadow
    //                     //     //                       boxShadow: [
    //                     //     //                         BoxShadow(
    //                     //     //                           color: Colors.black
    //                     //     //                               .withOpacity(0.3),
    //                     //     //                           spreadRadius: 0.5,
    //                     //     //                           blurRadius: 10,
    //                     //     //                           offset: const Offset(0,
    //                     //     //                               25), // changes position of shadow
    //                     //     //                         ),
    //                     //     //                       ],
    //                     //     //                     ),
    //                     //     //                     child: const Icon(
    //                     //     //                       Icons.location_on,
    //                     //     //                       size: 50,
    //                     //     //                       color: ColorConsts
    //                     //     //                           .kCancelButtonColor,
    //                     //     //                     ),
    //                     //     //                   ),
    //                     //     //                 ),
    //                     //     //               ],
    //                     //     //             ),
    //                     //     //           ),
    //                     //     //         ]),
    //                     //     //         const SizedBox(
    //                     //     //           height: 20,
    //                     //     //         ),
    //                     //     //         //Confirm button
    //                     //     //         Padding(
    //                     //     //           padding: const EdgeInsets.symmetric(
    //                     //     //               horizontal: 10),
    //                     //     //           child: SizedBox(
    //                     //     //             height: 50,
    //                     //     //             width: double.infinity,
    //                     //     //             child: ElevatedButton(
    //                     //     //               onPressed: () {
    //                     //     //                 onLocationSelected!(
    //                     //     //                   createBookingController
    //                     //     //                       .searchController.text,
    //                     //     //                   myLocation!,
    //                     //     //                 );
    //                     //     //                 Navigator.of(context).pop();
    //                     //     //               },
    //                     //     //               style: ElevatedButton.styleFrom(
    //                     //     //                 backgroundColor:
    //                     //     //                     ColorConsts.kHeadingsAndLogosColor,
    //                     //     //                 shape: RoundedRectangleBorder(
    //                     //     //                   borderRadius:
    //                     //     //                       BorderRadius.circular(10),
    //                     //     //                 ),
    //                     //     //               ),
    //                     //     //               child: const Text(
    //                     //     //                 'Select Location',
    //                     //     //                 style: TextStyle(
    //                     //     //                   color: ColorConsts.kBackgroundColor,
    //                     //     //                   fontSize: 18,
    //                     //     //                   fontWeight: FontWeight.w600,
    //                     //     //                 ),
    //                     //     //               ),
    //                     //     //             ),
    //                     //     //           ),
    //                     //     //         ),
    //                     //     //       ],
    //                     //     //     );
    //                     //     //   },
    //                     //     // )
    //                   ],
    //                 ));
    //           }),
    //         ));
  }
}
