import 'dart:async' show Completer, Future;

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart'
    show Placemark, placemarkFromCoordinates;
import 'package:geolocator/geolocator.dart'
    show Geolocator, LocationAccuracy, LocationPermission, Position;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/widgets/search_bar.dart';

typedef OnLocationSelected = void Function(String location);

class MapScreen extends StatefulWidget {
  final OnLocationSelected? onLocationSelected;
  const MapScreen({Key? key, this.onLocationSelected}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  //input field controller
  final TextEditingController _searchController = TextEditingController();
  bool serviceEnabled = false;
  //my location
  LatLng _myLocation = const LatLng(25.270192, 51.528550);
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
        _myLocation = LatLng(position.latitude, position.longitude);
      });
      print('my location: ${_myLocation.latitude}, ${_myLocation.longitude}');
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    //if i have location permission
    //then show my location
    //else show the default location
    return Scaffold(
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
                  height: MediaQuery.of(context).size.width,
                  width: MediaQuery.of(context).size.width,
                  color: ColorConsts.kCardsColor,
                  child: Stack(
                    children: <Widget>[
                      GoogleMap(
                        mapType: MapType.normal,
                        liteModeEnabled: false,
                        initialCameraPosition: CameraPosition(
                          target: _myLocation,
                          zoom: 15,
                        ),
                        mapToolbarEnabled: false,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        buildingsEnabled: false,
                        scrollGesturesEnabled: true,
                        zoomControlsEnabled: false,
                        zoomGesturesEnabled: true,
                        cameraTargetBounds: CameraTargetBounds.unbounded,
                        onCameraMove: (position) {
                          // Make center of the map as the picked location
                          setState(() {
                            _myLocation = _searchController.text.isNotEmpty
                                ? LatLng(
                                    position.target.latitude,
                                    position.target.longitude,
                                  )
                                : _myLocation;
                          });
                        },
                        onCameraIdle: () async {
                          // Get the current camera position
                          final GoogleMapController controller =
                              await _controller.future;

                          final LatLng latLng = await controller.getLatLng(
                            ScreenCoordinate(
                              x: (MediaQuery.of(context).size.width * 0.5)
                                  .floor(),
                              y: ((MediaQuery.of(context).size.height) *
                                      0.70 /
                                      2)
                                  .floor(),
                            ),
                          );

                          // Get the location address
                          final List<Placemark> placemarks =
                              await placemarkFromCoordinates(
                                  latLng.latitude, latLng.longitude);
                          setState(() {
                            // ignore: unnecessary_null_comparison
                            _searchController.text = placemarks.first != null
                                ? '${placemarks.first.street},${placemarks.first.locality},${placemarks.first.name}'
                                : '';
                          });
                        },
                        onMapCreated: (GoogleMapController controller) {
                          setState(() {
                            controller.moveCamera(
                              CameraUpdate.newCameraPosition(
                                CameraPosition(
                                  target: _myLocation,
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
                height: 10,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  "SELECTED LOCATION",
                  style: TextStyle(
                    fontSize: 12,
                    color: ColorConsts.kBodyTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(_searchController.text),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: SizedBox(
                  height: 70,
                  width: double.infinity,
                  child: Row(
                    children: [
                      Expanded(
                          child: searchBar(
                        context,
                        hintText: _searchController.text.isNotEmpty
                            ? _searchController.text
                            : 'Search Location',
                        controller: _searchController,
                        inSubmit: (value) {
                          setState(() {});
                        },
                      )),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              //Confirm button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onLocationSelected!(_searchController.text);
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
            ],
          ),
        ),
      ),
    );
  }
}
