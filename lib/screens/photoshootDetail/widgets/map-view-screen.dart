import 'dart:async' show Completer, Future;

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geocoding/geocoding.dart'
    show Placemark, placemarkFromCoordinates;
import 'package:geolocator/geolocator.dart'
    show Geolocator, LocationAccuracy, LocationPermission, Position;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:url_launcher/url_launcher.dart';

class MapViewScreen extends StatefulWidget {
  LatLng? myLocation;
  String? location;
  bool? isMapDragged;

  MapViewScreen({Key? key, this.myLocation, this.location, this.isMapDragged})
      : super(key: key);

  @override
  State<MapViewScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapViewScreen> {
  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  GoogleMapController? mapController;
  //input field controller
  bool serviceEnabled = false;

  //my location
  @override
  void initState() {
    locationService();
    super.initState();
  }

  locationService() async {
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return Future.error('Location services are disabled.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return Future.error(
          'Location permissions are permantly denied, we cannot request permissions.');
    }
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error(
            'Location permissions are denied (actual value: $permission).');
      }
    }
    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      //get my location
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.bestForNavigation);
      setState(() {
        widget.myLocation = LatLng(position.latitude, position.longitude);
      });
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    //if i have location permission
    //then show my location
    //else show the default location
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
                //map
                Stack(children: [
                  Container(
                    height: MediaQuery.of(context).size.height * 0.75,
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
                          myLocationEnabled: true,
                          myLocationButtonEnabled: false,
                          buildingsEnabled: false,
                          scrollGesturesEnabled: false,
                          zoomControlsEnabled: false,
                          zoomGesturesEnabled: true,
                          cameraTargetBounds: CameraTargetBounds.unbounded,
                          onCameraMove: (position) async {
                            FocusManager.instance.primaryFocus?.unfocus();
                            // Make center of the map as the picked location
                          },
                          // onCameraMoveStarted: () {
                          //   isMapDragged = true;
                          // },
                          onCameraIdle: () async {
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                          onMapCreated: (GoogleMapController controller) {
                            setState(() {
                              mapController = controller;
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
                          top: MediaQuery.of(context).size.width * 0.7 - 25,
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
                              size: 40,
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
                      onPressed: () async {
                        String googleUrl =
                            'https://www.google.com/maps/search/?api=1&query=${widget.myLocation!.latitude},${widget.myLocation!.longitude}';
                        if (await canLaunchUrl(Uri.parse(googleUrl))) {
                          await launchUrl(Uri.parse(googleUrl));
                        } else {
                          throw 'Could not open the map.';
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorConsts.kHeadingsAndLogosColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Get Directions',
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
            ),
          ),
        ),
      ),
    );
  }
}
