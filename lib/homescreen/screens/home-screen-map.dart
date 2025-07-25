// ignore_for_file: file_names

import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/functions/autocompletetextfieldplaces.dart';
import 'package:nyoko/models/prediction.dart';
import '../../Utils/consts/color_consts.dart';
import '../controller/home_controller.dart';
import '../models/mapLocation.dart';
import '../widgets/location_card.dart';
import '../widgets/explore_app_bar.dart';

class HomeScreenMap extends StatefulWidget {
  const HomeScreenMap({super.key});

  @override
  State<HomeScreenMap> createState() => _HomeScreenMapState();
}

class _HomeScreenMapState extends State<HomeScreenMap> {
  GoogleMapController? _mapController;
  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  Key _mapKey = UniqueKey();
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(25.2854, 51.5310), // Doha, Qatar
    zoom: 13, // or 14
  );

  final String _darkMapStyle = '''
  [
    {"elementType": "geometry","stylers": [{"color": "#212121"}]},
    {"elementType": "labels.icon","stylers": [{"visibility": "off"}]},
    {"elementType": "labels.text.fill","stylers": [{"color": "#757575"}]},
    {"elementType": "labels.text.stroke","stylers": [{"color": "#212121"}]},
    {"featureType": "administrative","elementType": "geometry","stylers": [{"color": "#757575"}]},
    {"featureType": "administrative.country","elementType": "labels.text.fill","stylers": [{"color": "#9e9e9e"}]},
    {"featureType": "administrative.land_parcel","stylers": [{"visibility": "off"}]},
    {"featureType": "administrative.locality","elementType": "labels.text.fill","stylers": [{"color": "#bdbdbd"}]},
    {"featureType": "poi","elementType": "labels.text.fill","stylers": [{"color": "#757575"}]},
    {"featureType": "poi.park","elementType": "geometry","stylers": [{"color": "#181818"}]},
    {"featureType": "poi.park","elementType": "labels.text.fill","stylers": [{"color": "#616161"}]},
    {"featureType": "poi.park","elementType": "labels.text.stroke","stylers": [{"color": "#1b1b1b"}]},
    {"featureType": "road","elementType": "geometry.fill","stylers": [{"color": "#2c2c2c"}]},
    {"featureType": "road","elementType": "labels.text.fill","stylers": [{"color": "#8a8a8a"}]},
    {"featureType": "road.arterial","elementType": "geometry","stylers": [{"color": "#373737"}]},
    {"featureType": "road.highway","elementType": "geometry","stylers": [{"color": "#3c3c3c"}]},
    {"featureType": "road.highway.controlled_access","elementType": "geometry","stylers": [{"color": "#4e4e4e"}]},
    {"featureType": "road.local","elementType": "labels.text.fill","stylers": [{"color": "#616161"}]},
    {"featureType": "transit","elementType": "labels.text.fill","stylers": [{"color": "#757575"}]},
    {"featureType": "water","elementType": "geometry","stylers": [{"color": "#000000"}]},
    {"featureType": "water","elementType": "labels.text.fill","stylers": [{"color": "#3d3d3d"}]}
  ]
  ''';

  BitmapDescriptor? _cameraIcon;
  int _selectedSegment = 0; // 0: Map, 1: List

  final HomeController controller = Get.put(HomeController());

  // --- New state for selected location ---
  ExploreLocation? _selectedLocation;

  @override
  void initState() {
    super.initState();
    _loadCustomMarker();
  }

  Future<void> _loadCustomMarker() async {
    final icon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(48, 48)),
      'assets/icons/camera_marker.png',
    );
    setState(() {
      _cameraIcon = icon;
    });
  }

  Set<Marker> _buildMarkers(List<ExploreLocation> locations) {
    if (_cameraIcon == null) return {};
    return locations
        .asMap()
        .entries
        .map((entry) => Marker(
              markerId: MarkerId('marker_${entry.key}_${entry.value.id}'),
              position: LatLng(entry.value.latitude, entry.value.longitude),
              icon: _cameraIcon!,
              infoWindow: InfoWindow(
                  title: entry.value.name, snippet: entry.value.address),
              onTap: () {
                setState(() {
                  _selectedLocation = entry.value;
                });
              },
            ))
        .toSet();
  }

  void _dismissLocationCard() {
    setState(() {
      _selectedLocation = null;
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      // appBar: PreferredSize(
      //   preferredSize: const Size.fromHeight(56),
      //   child: Obx(() {
      //     final locations = controller.mapLocations;
      //     final String? eid =
      //         locations.isNotEmpty ? locations.first.id.toString() : null;
      //     if (eid != null) {
      //       // ignore: avoid_print
      //       print('First ExploreLocation eid: $eid');
      //     }
      //     return ExploreAppBar(
      //       selectedSegment: _selectedSegment,
      //       onSwitch: () {
      //         setState(() {
      //           _selectedSegment = _selectedSegment == 0 ? 1 : 0;
      //           // Dismiss card when switching
      //           _selectedLocation = null;
      //         });
      //       },
      //       totalLocations: locations.length,
      //       city: 'Doha',
      //     );
      //   }),
      // ),
      body: Obx(() {
        if (controller.mapLocationsLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final locations = controller.mapLocations;
        return IndexedStack(
          index: _selectedSegment,
          children: [
            // Map view
            Stack(
              children: [
                Padding(
                    padding: const EdgeInsets.only(
                      top: 50,
                    ),
                    child: Column(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        height: 70,
                        width: MediaQuery.of(context).size.width,
                        child: autoCompleteTextField(),
                      ),
                      Stack(children: [
                        Container(
                          padding: const EdgeInsets.only(
                            top: 20,
                          ),
                          height: MediaQuery.of(context).size.height - 200,
                          width: MediaQuery.of(context).size.width,
                          child: GestureDetector(
                            onTap: _dismissLocationCard,
                            behavior: HitTestBehavior.translucent,
                            child: GoogleMap(
                              mapType: MapType.normal,
                              initialCameraPosition: locations.isNotEmpty
                                  ? CameraPosition(
                                      target: LatLng(locations.first.latitude,
                                          locations.first.longitude),
                                      zoom: 14)
                                  : _initialCameraPosition,
                              markers: _buildMarkers(locations),
                              onMapCreated: (controllerMap) async {
                                _mapController = controllerMap;
                                _controller.complete(controllerMap);
                                // ignore: deprecated_member_use
                                await controllerMap.setMapStyle(_darkMapStyle);
                              },
                              myLocationEnabled: false,
                              myLocationButtonEnabled: false,
                              zoomControlsEnabled: false,
                              buildingsEnabled: false,
                              mapToolbarEnabled: false,
                              scrollGesturesEnabled: true,
                              zoomGesturesEnabled: true,
                            ),
                          ),
                        ),
                        Container(
                          height: 56,
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: ColorConsts.kBackgroundColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: ColorConsts.kBackgroundColor
                                    .withOpacity(0.8),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedSegment =
                                        _selectedSegment == 0 ? 1 : 0;
                                    // Dismiss card when switching
                                    _selectedLocation = null;
                                  });
                                },
                                child: Container(
                                  height: 40,
                                  width: 130,
                                  decoration: BoxDecoration(
                                    color: ColorConsts.kBackgroundColor,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: ColorConsts.kTextColor
                                          .withOpacity(0.15),
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: ColorConsts.kBackgroundColor
                                            .withOpacity(0.12),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        _selectedSegment == 0
                                            ? Icons.location_on_outlined
                                            : CupertinoIcons.map,
                                        size: 22,
                                        color: ColorConsts.kTextColor,
                                      ),
                                      const SizedBox(
                                        width: 10,
                                      ),
                                      Text(
                                        _selectedSegment == 0
                                            ? "Locations"
                                            : "Map",
                                        style: const TextStyle(
                                          color: ColorConsts.kTextColor,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Padding(
                                padding: const EdgeInsets.only(right: 16.0),
                                child: Text(
                                  '${locations.length} locations',
                                  style: const TextStyle(
                                    color: ColorConsts.kBodyTextColor,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ])
                    ])),
                if (_selectedLocation != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 32,
                    child: Center(
                      child: GestureDetector(
                        onTap: () {},
                        child: Dismissible(
                          key: ValueKey(_selectedLocation!.id),
                          direction: DismissDirection.down,
                          onDismissed: (_) => _dismissLocationCard(),
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 400),
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            child: Material(
                              color: Colors.transparent,
                              child: Stack(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          // color: Colors.black
                                          //     .withValues(alpha: 0.25),
                                          blurRadius: 24,
                                          spreadRadius: 2,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: LocationCard(
                                      location: _selectedLocation!,
                                      onTap: () async {
                                        GoRouter.of(context).go(
                                            '/home/location/${_selectedLocation!.slug}');
                                      },
                                      animateOnBuild: false,
                                    ),
                                  ),
                                  Positioned(
                                    top: 20,
                                    right: 30,
                                    child: GestureDetector(
                                      onTap: _dismissLocationCard,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          // color: ColorConsts.kBackgroundColor
                                          //     .withValues(alpha: 0.8),
                                          shape: BoxShape.circle,
                                        ),
                                        padding: const EdgeInsets.all(4),
                                        child: const Icon(Icons.close,
                                            size: 18,
                                            color: ColorConsts.kTextColor),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            // List view
            locations.isEmpty
                ? const Center(child: Text('No locations found'))
                : SafeArea(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100, top: 16),
                      itemCount: locations.length,
                      itemBuilder: (context, index) {
                        final location = locations[index];
                        return LocationCard(
                          location: location,
                          onTap: () async {
                            GoRouter.of(context)
                                .go('/home/location/${location.slug}');
                          },
                          // Default: animateOnBuild is true
                        );
                      },
                    ),
                  ),
          ],
        );
        // )
        // ]);
      }),
    );
  }

  autoCompleteTextField() => GooglePlaceAutoCompleteTextField(
        textEditingController: controller.searchController.value,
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
          hintText: controller.searchController.value.text == ""
              ? 'Search Location'
              : controller.searchController.value.text,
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
          // createBookingController.mapController?.animateCamera(
          //     CameraUpdate.newCameraPosition(CameraPosition(
          //         target: LatLng(double.parse(prediction.lat!),
          //             double.parse(prediction.lng!)),
          //         zoom: 17)));

          FocusManager.instance.primaryFocus?.unfocus();

          // setState(() {
          // createBookingController.searchController.text =
          //     prediction.description!;
          // });
        }, // this callback is called when isLatLngRzequired is true

        //if user searched the location then it would take that location, if he drags it, it would detect location from the map.
        itemClick: (Prediction prediction) {
          controller.searchController.value.text = prediction.description!;
          controller.fetchMapLocations(prediction.description!);
          // widget.isMapDragged = false;
          // createBookingController.searchController.text =
          //     prediction.description!;
          // FocusManager.instance.primaryFocus?.unfocus();
          // createBookingController.searchController.selection =
          //     TextSelection.fromPosition(
          //         TextPosition(offset: prediction.description!.length));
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

class _ExploreAppBar extends StatelessWidget {
  final int selectedSegment; // 0: Map, 1: List
  final VoidCallback onSwitch;
  final int totalLocations;
  final String city;

  const _ExploreAppBar({
    Key? key,
    required this.selectedSegment,
    required this.onSwitch,
    required this.totalLocations,
    required this.city,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isMap = selectedSegment == 0;
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        boxShadow: [
          BoxShadow(
            // color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 56,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: ColorConsts.kBackgroundColor.withOpacity(0.8),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 8),
              IconButton.outlined(
                style: TextButton.styleFrom(
                  foregroundColor: ColorConsts.kTextColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onSwitch,
                icon: Icon(
                  isMap ? Icons.list : Icons.map_rounded,
                  size: 22,
                  color: ColorConsts.kTextColor,
                ),
              ),
              const Spacer(),
              Text(
                city,
                style: const TextStyle(
                  color: ColorConsts.kTextColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Text(
                  '$totalLocations locations',
                  style: const TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 15,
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
