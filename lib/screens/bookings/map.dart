import 'dart:async';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/screens/bookings/search.dart';
import 'package:nyoko/widgets/search_bar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  static const CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );
  //input field controller
  TextEditingController _searchController = TextEditingController();
  LatLng? _pickedLocation;
  bool _mapLoading = true;
  bool serviceEnabled = false;
  String? _pickedLocationAddress = '';
  //my location
  LatLng _myLocation = const LatLng(37.42796133580664, -122.085749655962);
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
          desiredAccuracy: LocationAccuracy.high);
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
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: MediaQuery.of(context).size.height * 0.1,
                width: double.infinity,
                child: Row(
                  children: [
                    Expanded(
                        child: searchBar(
                      context,
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _pickedLocationAddress = value;
                        });
                      },
                      inSubmit: (value) {
                        setState(() {
                          _pickedLocationAddress = value;
                        });
                      },
                    )),
                  ],
                ),
              ),
              //map
              Container(
                height: MediaQuery.of(context).size.height * 0.85,
                width: double.infinity,
                color: kPrimaryColor,
                child: Stack(
                  children: <Widget>[
                    GoogleMap(
                      mapType: MapType.terrain,
                      liteModeEnabled: false,
                      initialCameraPosition: CameraPosition(
                        target: _myLocation,
                        zoom: 15,
                      ),
                      mapToolbarEnabled: false,
                      myLocationEnabled: true,
                      buildingsEnabled: false,
                      scrollGesturesEnabled: true,
                      cameraTargetBounds: CameraTargetBounds.unbounded,
                      onCameraMove: (position) {
                        // Make center of the map as the picked location
                        setState(() {
                          _pickedLocation = position.target;
                        });
                      },
                      onCameraIdle: () async {
                        // Get the current camera position
                        final GoogleMapController controller =
                            await _controller.future;
                        final LatLng latLng = await controller.getLatLng(
                          ScreenCoordinate(
                            x: (MediaQuery.of(context).size.width / 2).floor(),
                            y: ((MediaQuery.of(context).size.height -
                                        kToolbarHeight -
                                        kBottomNavigationBarHeight) /
                                    2)
                                .floor(),
                          ),
                        );

                        // Get the location address
                        final List<Placemark> placemarks =
                            await placemarkFromCoordinates(
                                latLng.latitude, latLng.longitude);
                        setState(() {
                          _searchController.text = placemarks.first != null
                              ? '${placemarks.first.subLocality},${placemarks.first.locality},${placemarks.first.administrativeArea},${placemarks.first.country}'
                              : '';
                        });
                      },
                      onMapCreated: (GoogleMapController controller) {
                        _controller.complete(controller);
                      },
                    ),

                    //pick icon in center
                    Positioned(
                      top: MediaQuery.of(context).size.height * 0.4,
                      left: MediaQuery.of(context).size.width * 0.4,
                      child: Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: const Icon(
                          Icons.location_on,
                          color: kPrimaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: SearcedScreen(_searchController.text),
            withNavBar: true,
            pageTransitionAnimation: PageTransitionAnimation.cupertino,
          );
        },
        label: const Text('Pick'),
        icon: const Icon(Icons.check),
        backgroundColor: kPrimaryColor,
      ),
    );
  }
}
