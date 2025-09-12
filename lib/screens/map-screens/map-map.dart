// ignore_for_file: file_names

import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/screens/common-widgets/appbar-with-notification.dart';
import '../../Utils/consts/color_consts.dart';
import 'controller/map_controller.dart';
import '../../not-used-screen/homescreen/models/mapLocation.dart';
import 'widgets/location_card.dart';

class HomeScreenMap extends StatefulWidget {
  const HomeScreenMap({super.key});

  @override
  State<HomeScreenMap> createState() => _HomeScreenMapState();
}

class _HomeScreenMapState extends State<HomeScreenMap> {
  GoogleMapController? _mapController;
  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  bool _isMapReady = false;
  bool _isMapCreated = false;
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target:
        LatLng(25.281997503328135, 51.5314921608459), // Custom Doha location
    zoom: 12, // Zoomed out a bit for better overview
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

  final MapController controller = Get.put(MapController());

  // --- New state for selected location ---
  ExploreLocation? _selectedLocation;

  // --- Category selection state ---
  RxString _selectedCategoryId = "".obs;

  @override
  void initState() {
    controller.searchController.value.text = "";
    controller.showMap.value = true;
    controller.mapSearchLocations.clear();

    controller.fetchLocationAndCategories();
    super.initState();
    _loadCustomMarker();

    // Listen for when locations are loaded and auto-select location with ID 38
    ever(controller.mapLocations, (locations) {
      if (locations.isNotEmpty && _selectedLocation == null) {
        // Delay to ensure map is ready
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_isMapReady) {
            _autoSelectLocationWithId(38);
          }
        });
      }
    });
  }

  void _autoSelectLocationWithId(int locationId) {
    final locations = controller.mapLocations;

    ExploreLocation? targetLocation;

    try {
      targetLocation = locations.firstWhere(
        (location) => location.id == locationId.toString(),
      );
    } catch (e) {
      return; // Don't select anything if the specific ID is not found
    }

    // Ensure we're in the correct widget context
    if (mounted) {
      setState(() {
        _selectedLocation = targetLocation;
      });

      // Animate camera to the selected location
      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(targetLocation.latitude, targetLocation.longitude),
            16, // Closer zoom for selected location
          ),
        );
      }
    }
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

  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'restaurant':
      case 'food':
        return Icons.restaurant;
      case 'hotel':
      case 'accommodation':
        return Icons.hotel;
      case 'tourist':
      case 'attraction':
        return Icons.attractions;
      case 'beach':
        return Icons.beach_access;
      case 'museum':
        return Icons.museum;
      case 'park':
        return Icons.park;
      case 'shopping':
      case 'mall':
        return Icons.shopping_bag;
      case 'entertainment':
        return Icons.local_activity;
      case 'sport':
      case 'sports':
        return Icons.sports;
      case 'nature':
        return Icons.nature;
      case 'historic':
      case 'historical':
        return Icons.account_balance;
      default:
        return Icons.location_on;
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _controller = Completer<GoogleMapController>();
    _isMapCreated = false;
    _isMapReady = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        extendBodyBehindAppBar: true,
        appBar: appBarWithNotification(context),
        body:
            // if (controller.mapLocationsLoading.value) {
            //   return const Center(child: CircularProgressIndicator());
            // }
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // Top spacing
                    const SizedBox(height: kToolbarHeight + 80),
                    // Search bar - always visible
                    Container(
                      width: MediaQuery.of(context).size.width,
                      child: autoCompleteTextField(),
                    ),
                    // Categories list - horizontal scroll

                    Container(
                        height: 35,
                        margin: const EdgeInsets.only(top: 12, bottom: 8),
                        child: Obx(
                          () => controller.showMap.value
                              ? ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 0),
                                  itemCount:
                                      controller.mapLocationCategories.length +
                                          1, // +1 for "All" option
                                  itemBuilder: (context, index) {
                                    // First item is "All"
                                    return Obx(() {
                                      if (index == 0) {
                                        final isSelected =
                                            _selectedCategoryId.value == "";
                                        return Container(
                                          margin:
                                              const EdgeInsets.only(right: 12),
                                          child: GestureDetector(
                                            onTap: () {
                                              EasyLoading.show(
                                                  status: "Loading");
                                              _selectedCategoryId.value = "";
                                              // Show all locations

                                              controller.fetchMapLocations("",
                                                  categoryId: "");
                                              EasyLoading.dismiss();
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 4),
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? ColorConsts.blueColor
                                                    : ColorConsts
                                                        .kInputFieldColor,
                                                borderRadius:
                                                    BorderRadius.circular(25),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? ColorConsts.blueColor
                                                      : ColorConsts.kTextColor
                                                          .withValues(
                                                              alpha: 0.2),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    margin:
                                                        const EdgeInsets.only(
                                                            right: 6),
                                                    child: Icon(
                                                      Icons.apps,
                                                      size: 16,
                                                      color: isSelected
                                                          ? Colors.white
                                                          : ColorConsts
                                                              .kTextColor,
                                                    ),
                                                  ),
                                                  Text(
                                                    'All',
                                                    style: TextStyle(
                                                      color: isSelected
                                                          ? Colors.white
                                                          : ColorConsts
                                                              .kTextColor,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                      final category = controller
                                          .mapLocationCategories[index - 1];

                                      // Category items

                                      return Container(
                                        margin:
                                            const EdgeInsets.only(right: 12),
                                        child: GestureDetector(
                                          onTap: () {
                                            // setState(() {
                                            EasyLoading.show(status: "Loading");
                                            _selectedCategoryId.value =
                                                category.id!;
                                            // });
                                            // TODO: Filter locations by selected category
                                            // For now, we'll just refresh the current locations
                                            controller.fetchMapLocations(
                                              "",
                                              categoryId:
                                                  _selectedCategoryId.value,
                                            );
                                            EasyLoading.dismiss();
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 14, vertical: 1),
                                            decoration: BoxDecoration(
                                              color:
                                                  _selectedCategoryId.value ==
                                                          category.id
                                                      ? ColorConsts.blueColor
                                                      : ColorConsts
                                                          .kInputFieldColor,
                                              borderRadius:
                                                  BorderRadius.circular(25),
                                              border: Border.all(
                                                color: _selectedCategoryId
                                                            .value ==
                                                        category.id
                                                    ? ColorConsts.blueColor
                                                    : ColorConsts.kTextColor
                                                        .withValues(alpha: 0.2),
                                                width: 1,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (category.icon != null &&
                                                    category.icon!.isNotEmpty)
                                                  Container(
                                                    margin:
                                                        const EdgeInsets.only(
                                                            right: 6),
                                                    child: Icon(
                                                      _getCategoryIcon(
                                                          category.name ?? ''),
                                                      size: 11,
                                                      color: _selectedCategoryId
                                                                  .value ==
                                                              category.id
                                                          ? Colors.white
                                                          : ColorConsts
                                                              .kTextColor,
                                                    ),
                                                  ),
                                                Text(
                                                  category.name ?? 'Category',
                                                  style: TextStyle(
                                                    color: _selectedCategoryId
                                                                .value ==
                                                            category.id
                                                        ? Colors.white
                                                        : ColorConsts
                                                            .kTextColor,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    });
                                  },
                                )
                              : SizedBox(),
                        )),
                    // Map/List switch - always visible
                    Obx(() => controller.showMap.value
                        ? Container(
                            height: 56,
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            margin: EdgeInsets.symmetric(
                                vertical: isTablet ? 20 : 0, horizontal: 0),
                            decoration: BoxDecoration(
                              color: ColorConsts.kBackgroundColor,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: ColorConsts.kBackgroundColor
                                      .withValues(alpha: 0.8),
                                  blurRadius: 20,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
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
                                    padding: EdgeInsets.symmetric(
                                        horizontal: isTablet ? 20 : 10,
                                        vertical: isTablet ? 10 : 7),
                                    // height: isTablet ? 60 : 40,
                                    // width: isTablet ? 190 : 130,
                                    decoration: BoxDecoration(
                                      color: ColorConsts.kBackgroundColor,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: ColorConsts.kTextColor
                                            .withValues(alpha: 0.15),
                                        width: 1.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: ColorConsts.kBackgroundColor
                                              .withValues(alpha: 0.12),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          _selectedSegment == 0
                                              ? Icons.location_on_outlined
                                              : CupertinoIcons.map,
                                          size: isTablet ? 30 : 22,
                                          color: ColorConsts.kTextColor,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          _selectedSegment == 0
                                              ? "Locations"
                                              : "Map",
                                          style: TextStyle(
                                            color: ColorConsts.kTextColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: isTablet ? 22 : 15,
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Obx(
                                  () => Text(
                                    '${controller.mapLocations.length} locations',
                                    style: TextStyle(
                                        color: ColorConsts.kBodyTextColor,
                                        fontSize: isTablet ? 22 : 15,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          )
                        : SizedBox()),
                    // Content area with IndexedStack
                    Obx(() => controller.showMap.value
                        ? Expanded(
                            child: IndexedStack(
                              index: _selectedSegment,
                              children: [
                                // Map view
                                Stack(
                                  children: [
                                    Positioned.fill(
                                        child: GestureDetector(
                                      onTap: _dismissLocationCard,
                                      behavior: HitTestBehavior.translucent,
                                      child: GoogleMap(
                                        mapType: MapType.normal,
                                        initialCameraPosition:
                                            _initialCameraPosition,
                                        markers: _buildMarkers(
                                            controller.mapLocations),
                                        onMapCreated: (controllerMap) async {
                                          await controllerMap
                                              .setMapStyle(_darkMapStyle);
                                          if (!_isMapCreated &&
                                              !_controller.isCompleted) {
                                            _isMapCreated = true;
                                            _mapController = controllerMap;
                                            _controller.complete(controllerMap);
                                            // ignore: deprecated_member_use

                                            // Set map ready without triggering rebuild
                                            _isMapReady = true;

                                            // Auto-select location if locations are already loaded
                                            final locations =
                                                controller.mapLocations;
                                            if (locations.isNotEmpty &&
                                                _selectedLocation == null) {
                                              // Small delay to ensure map is fully ready
                                              Future.delayed(
                                                  const Duration(
                                                      milliseconds: 200), () {
                                                _autoSelectLocationWithId(38);
                                              });
                                            }
                                          }
                                        },
                                        myLocationEnabled: false,
                                        myLocationButtonEnabled: false,
                                        zoomControlsEnabled: false,
                                        buildingsEnabled: false,
                                        mapToolbarEnabled: false,
                                        scrollGesturesEnabled: true,
                                        zoomGesturesEnabled: true,
                                      ),
                                    )),
                                    if (_selectedLocation != null)
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        bottom: 32,
                                        child: Center(
                                          child: GestureDetector(
                                            onTap: () {},
                                            child: Dismissible(
                                              key: ValueKey(
                                                  _selectedLocation!.id),
                                              direction: DismissDirection.down,
                                              onDismissed: (_) =>
                                                  _dismissLocationCard(),
                                              child: Container(
                                                constraints:
                                                    const BoxConstraints(
                                                        maxWidth: 400),
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 24),
                                                child: Material(
                                                  color: Colors.transparent,
                                                  child: Stack(
                                                    children: [
                                                      Container(
                                                        decoration:
                                                            BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(16),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              blurRadius: 24,
                                                              spreadRadius: 2,
                                                              offset:
                                                                  const Offset(
                                                                      0, 8),
                                                            ),
                                                          ],
                                                        ),
                                                        child: LocationCard(
                                                          location:
                                                              _selectedLocation!,
                                                          onTap: () async {
                                                            GoRouter.of(context)
                                                                .go('/home/location/${_selectedLocation!.slug}');
                                                          },
                                                          animateOnBuild: false,
                                                        ),
                                                      ),
                                                      Positioned(
                                                        top: 20,
                                                        right: 30,
                                                        child: GestureDetector(
                                                          onTap:
                                                              _dismissLocationCard,
                                                          child: Container(
                                                            decoration:
                                                                const BoxDecoration(
                                                              shape: BoxShape
                                                                  .circle,
                                                            ),
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(4),
                                                            child: const Icon(
                                                                Icons.close,
                                                                size: 18,
                                                                color: ColorConsts
                                                                    .kTextColor),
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
                                    Positioned(
                                      bottom: 0,
                                      child: Container(
                                        color: ColorConsts.kBackgroundColor,
                                        height: 2,
                                        width:
                                            MediaQuery.of(context).size.width,
                                      ),
                                    )
                                  ],
                                ),
                                // List view
                                controller.mapLocations.isEmpty
                                    ? const Center(
                                        child: Text('No locations found'))
                                    : Obx(() => ListView.builder(
                                          padding: const EdgeInsets.only(
                                              bottom: 100, top: 16),
                                          itemCount:
                                              controller.mapLocations.length,
                                          itemBuilder: (context, index) {
                                            final location =
                                                controller.mapLocations[index];
                                            return LocationCard(
                                              location: location,
                                              onTap: () async {
                                                GoRouter.of(context).go(
                                                    '/home/location/${location.slug}');
                                              },
                                            );
                                          },
                                        )),
                              ],
                            ),
                          )
                        : SizedBox())
                  ],
                ))
        // )
        // ]);

        );
  }

  Widget autoCompleteTextField() {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final fontSize = isTablet ? 20.0 : 16.0;
    final padding = isTablet ? 24.0 : 16.0;
    final verticalPadding = isTablet ? 20.0 : 12.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🔍 Search TextField
        TextField(
          controller: controller.searchController.value,
          onChanged: (value) {
            if (value.isNotEmpty) {
              controller.showMap.value = false;
              controller.searchLocation(value);
            } else {
              controller.mapLocations.clear();
            }
          },
          onSubmitted: (value) {
            controller.searchLocation(value);
            FocusManager.instance.primaryFocus?.unfocus();
          },
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(
                horizontal: padding, vertical: verticalPadding),
            fillColor: ColorConsts.kInputFieldColor,
            filled: true,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: ColorConsts.kInputFieldColor,
              ),
            ),
            hintText: 'Search Location',
            hintStyle: isTablet
                ? TextStyle(
                    color: Colors.white,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    fontFamily: kFontFamily,
                  )
                : AppStyles.smallBodySemiBold(
                    ColorConsts.kHeadingsAndLogosColor,
                  ),
            prefixIcon: const Icon(
              Icons.search,
              color: ColorConsts.kHeadingsAndLogosColor,
            ),
            suffixIcon: controller.searchController.value.text.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      controller.searchController.value.clear();
                      controller.fetchMapLocations("", categoryId: "");
                      controller.mapSearchLocations.clear();
                      controller.showMap.value = true;
                    },
                    child: const Icon(
                      Icons.close,
                      color: ColorConsts.kBodyTextColor,
                    ),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: ColorConsts.kInputFieldColor,
              ),
            ),
          ),
        ),

        const SizedBox(height: 3),
        // 📍 Results List
        Obx(() {
          if (controller.mapSearchLocationsLoading.value) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  color: ColorConsts.blueColor,
                  strokeWidth: 2,
                ),
              ),
            );
          }

          if (controller.mapSearchLocations.isEmpty &&
              !controller.showMap.value) {
            return Container(
              height: 100,
              child: const Center(
                child: Text('No locations found'),
              ),
            );
          }
          // return

          return controller.mapSearchLocations.isEmpty
              ? SizedBox()
              : ListView.builder(
                  shrinkWrap: true,
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.mapSearchLocations.length,
                  itemBuilder: (context, index) {
                    final location = controller.mapSearchLocations[index];
                    return InkWell(
                        onTap: () {
                          controller.searchController.value.text =
                              location.name;
                          controller.mapLocations.value = [location];
                          controller.mapLocationsLoading.value = false;
                          controller.mapSearchLocations.clear();
                          controller.mapSearchLocationsLoading.value = false;

                          controller.showMap.value = true;
                          FocusManager.instance.primaryFocus?.unfocus();
                        },
                        child: Container(
                            decoration: BoxDecoration(
                              color: ColorConsts.kBackgroundColor,
                              border: Border(
                                bottom: BorderSide(
                                  color: ColorConsts.kBodyTextColor
                                      .withValues(alpha: 0.1),
                                  width: 1,
                                ),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(children: [
                              Icon(
                                Icons.search,
                                color: ColorConsts.kBodyTextColor,
                                size: 18,
                              ),
                              const SizedBox(width: 7),
                              Container(
                                width: MediaQuery.of(context).size.width * 0.8,
                                child: Text(
                                  location.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                              )
                            ])));
                  },
                );
        }),
      ],
    );
  }
}
