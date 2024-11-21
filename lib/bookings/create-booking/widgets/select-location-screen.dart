import 'dart:async' show Completer, Future;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/Utils/functions/autocompletetextfieldplaces.dart';
import 'package:nyoko/models/prediction.dart';

import '../controller/create-booking-controller.dart';

typedef OnLocationSelected = void Function(
  String location,
  LatLng myLocation,
);

// ignore: must_be_immutable
class MapScreen extends StatefulWidget {
  final OnLocationSelected? onLocationSelected;
  LatLng? myLocation;
  String? location;
  bool? isMapDragged;

  MapScreen(
      {Key? key,
      this.onLocationSelected,
      this.myLocation,
      this.location,
      this.isMapDragged})
      : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  //input field controller
  bool serviceEnabled = false;
  CreateBookingController createBookingController = Get.find();

  //my location
  @override
  void initState() {
    if (widget.location != null) {
      createBookingController.searchController.text = widget.location!;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 70,
                  width: MediaQuery.of(context).size.width,
                  child: autoCompleteTextField(),
                ),
                //map
                Stack(children: [
                  Container(
                    height: MediaQuery.of(context).size.height * 0.53,
                    width: MediaQuery.of(context).size.width,
                    color: ColorConsts.kCardsColor,
                    child: Stack(
                      children: <Widget>[
                        GoogleMap(
                          mapType: MapType.normal,
                          liteModeEnabled: false,
                          initialCameraPosition: CameraPosition(
                            target: widget.myLocation!,
                            zoom: 15,
                          ),
                          mapToolbarEnabled: false,
                          myLocationEnabled: false,
                          myLocationButtonEnabled: false,
                          buildingsEnabled: false,
                          scrollGesturesEnabled: kIsWeb ? false : true,
                          zoomControlsEnabled: false,
                          zoomGesturesEnabled: true,
                          cameraTargetBounds: CameraTargetBounds.unbounded,
                          onCameraMove: (position) async {
                            FocusManager.instance.primaryFocus?.unfocus();
                            // Make center of the map as the picked location
                            setState(() {
                              widget.myLocation = createBookingController
                                      .searchController.text.isNotEmpty
                                  ? LatLng(
                                      position.target.latitude,
                                      position.target.longitude,
                                    )
                                  : widget.myLocation;
                            });
                          },
                          // onCameraMoveStarted: () {
                          //   isMapDragged = true;
                          // },
                          onCameraIdle: () async {
                            FocusManager.instance.primaryFocus?.unfocus();
                            //user dragged map
                            if (widget.isMapDragged!) {
                              final GoogleMapController controller =
                                  await _controller.future;

                              final LatLng latLng = await controller.getLatLng(
                                ScreenCoordinate(
                                  x: (Get.size.width * 0.5).floor(),
                                  y: ((Get.size.height) * 0.70 / 2).floor(),
                                ),
                              );
                              if (!kIsWeb) {
                                final List<Placemark> placemarks =
                                    await placemarkFromCoordinates(
                                        latLng.latitude, latLng.longitude);

                                String address = '';
                                if (placemarks.first.street != null &&
                                    placemarks.first.street!.isNotEmpty) {
                                  address += '${placemarks.first.street!}, ';
                                }

                                if (placemarks.first.subLocality != null &&
                                    placemarks.first.subLocality!.isNotEmpty) {
                                  address +=
                                      '${placemarks.first.subLocality!}, ';
                                }

                                if (placemarks.first.locality != null &&
                                    placemarks.first.locality!.isNotEmpty) {
                                  address += '${placemarks.first.locality!}, ';
                                }

                                if (placemarks.first.administrativeArea !=
                                        null &&
                                    placemarks
                                        .first.administrativeArea!.isNotEmpty) {
                                  address +=
                                      '${placemarks.first.administrativeArea!}, ';
                                }

                                if (placemarks.first.country != null) {
                                  address += placemarks.first.country!;
                                }
                                // if between , two names are same, remove one
                                List<String> addressList = address.split(', ');
                                addressList = addressList.toSet().toList();
                                setState(() {
                                  // ignore: unnecessary_null_comparison
                                  createBookingController.searchController
                                      .text = placemarks.first !=
                                          ""
                                      ? '${placemarks.first.street},${placemarks.first.locality},${placemarks.first.name}'
                                      : '';
                                });
                              }
                              //location changed programatically
                              else {
                                widget.isMapDragged = true;
                              }
                            }
                          },
                          onMapCreated: (GoogleMapController controller) {
                            setState(() {
                              createBookingController.mapController =
                                  controller;
                              controller.moveCamera(
                                CameraUpdate.newCameraPosition(
                                  CameraPosition(
                                    target: widget.myLocation!,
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
                          top: MediaQuery.of(context).size.width * 0.5 - 25,
                          left: MediaQuery.of(context).size.width * 0.5 - 25,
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
                const SizedBox(
                  height: 20,
                ),
                //Confirm button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: SizedBox(
                    height: 50,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        widget.onLocationSelected!(
                          createBookingController.searchController.text,
                          widget.myLocation!,
                        );
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorConsts.kHeadingsAndLogosColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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
                const SizedBox(height: 20)
              ],
            ),
          ),
        ),
      ),
    );
  }

  autoCompleteTextField() => GooglePlaceAutoCompleteTextField(
        textEditingController: createBookingController.searchController,
        googleAPIKey: envConsts().GOOGLE_MAP_API_KEY, showError: false,
        inputDecoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
          fillColor: ColorConsts.kInputFieldColor,
          filled: true,
          focusedBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            borderSide: const BorderSide(
              color: ColorConsts.kInputFieldColor,
            ),
          ),
          hintText: createBookingController.searchController.text == ""
              ? 'Search Location'
              : createBookingController.searchController.text,
          hintStyle: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
          prefixIcon: const Icon(
            Icons.search,
            color: ColorConsts.kHeadingsAndLogosColor,
          ),
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            borderSide: const BorderSide(
              color: ColorConsts.kInputFieldColor,
            ),
          ),
        ),
        boxDecoration: BoxDecoration(
          // color: ColorConsts.kCardsColor,
          border: Border.all(color: ColorConsts.kBackgroundColor),
        ),
        debounceTime: 500, // default 600 ms,
        isLatLngRequired: true, // if you required coordinates from place detail
        getPlaceDetailWithLatLng: (Prediction prediction) async {
          widget.isMapDragged = false;
          createBookingController.mapController?.animateCamera(
              CameraUpdate.newCameraPosition(CameraPosition(
                  target: LatLng(double.parse(prediction.lat!),
                      double.parse(prediction.lng!)),
                  zoom: 17)));

          FocusManager.instance.primaryFocus?.unfocus();

          setState(() {
            createBookingController.searchController.text =
                prediction.description!;
          });
        }, // this callback is called when isLatLngRzequired is true

        //if user searched the location then it would take that location, if he drags it, it would detect location from the map.
        itemClick: (Prediction prediction) {
          widget.isMapDragged = false;
          createBookingController.searchController.text =
              prediction.description!;
          FocusManager.instance.primaryFocus?.unfocus();
          createBookingController.searchController.selection =
              TextSelection.fromPosition(
                  TextPosition(offset: prediction.description!.length));
        },
        // if we want to make custom list item builder
        itemBuilder: (context, index, Prediction prediction) {
          return Container(
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor.withOpacity(0.8),
              ),
              padding: const EdgeInsets.all(0),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.all(0),
                leading: const Icon(
                  Icons.location_on_outlined,
                  color: ColorConsts.kCancelButtonColor,
                ),
                title: Text(
                  prediction.description!,
                  style: const TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    fontFamily: kFontFamily,
                    letterSpacing: 1,
                  ),
                ),
              ));
        },
        // want to show close icon
        isCrossBtnShown: false,
      );
}
