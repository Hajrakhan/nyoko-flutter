import 'dart:async' show Completer, Future;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:url_launcher/url_launcher.dart';

class MapViewScreen extends StatefulWidget {
  LatLng? myLocation;

  MapViewScreen({
    Key? key,
    this.myLocation,
  }) : super(key: key);

  @override
  State<MapViewScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapViewScreen> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  GoogleMapController? mapController;
  bool serviceEnabled = false;

  //my location
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
          appBar: AppBar(),
          body: MapViewWidget(
            myLocation: widget.myLocation,
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height * 0.67,
          )),
    );
  }
}

class MapViewWidget extends StatefulWidget {
  LatLng? myLocation;
  double width;
  double height;

  MapViewWidget({
    Key? key,
    this.myLocation,
    required this.height,
    required this.width,
  }) : super(key: key);

  @override
  State<MapViewWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapViewWidget> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  GoogleMapController? mapController;
  bool serviceEnabled = false;

  //my location
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //map
            Stack(children: [
              Container(
                height: widget.height,
                width: widget.width,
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
                      scrollGesturesEnabled: false,
                      zoomControlsEnabled: false,
                      zoomGesturesEnabled: true,
                      cameraTargetBounds: CameraTargetBounds.unbounded,
                      onCameraMove: (position) async {
                        FocusManager.instance.primaryFocus?.unfocus();
                        // Make center of the map as the picked location
                      },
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
                      top: widget.height * 0.7 - 25,
                      left: widget.width * 0.5 - 25,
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
              height: 10,
            ),
            //Confirm button
            SizedBox(
              height: 50,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  String googleUrl =
                      'https://www.google.com/maps/search/?api=1&query=${widget.myLocation!.latitude},${widget.myLocation!.longitude}';
                  if (await canLaunchUrl(Uri.parse(googleUrl))) {
                    await launchUrl(Uri.parse(googleUrl));
                  } else {
                    throw 'Could not open the map';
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
          ],
        ),
      ),
    );
  }
}
