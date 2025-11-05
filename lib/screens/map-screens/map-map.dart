// ignore_for_file: file_names

import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/widgets/map-theme.dart';
import 'package:nyoko/screens/common-widgets/appbar-with-notification.dart';
import 'package:nyoko/screens/location/screen/location.dart';
import '../../Utils/consts/color_consts.dart';
import 'controller/map_controller.dart';
import '../../not-used-screen/homescreen/models/mapLocation.dart';
import 'widgets/location_card.dart';
import 'package:nyoko/backend/analytics.dart';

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

  BitmapDescriptor? _cameraIcon;

  final MapController controller = Get.put(MapController());

  // --- New state for selected location ---

  // --- Category selection state ---

  @override
  void initState() {
    controller.mapLocations.clear();
    controller.searchController.value.text = "";
    controller.showMap.value = true;
    controller.mapSearchLocations.clear();
    controller.selectedLocation = null;
    controller.selectedCategoryId.value = "";
    controller.selectedSegment = 0;

    controller.fetchLocationAndCategories();
    super.initState();
    _loadCustomMarker();

    // Listen for when locations are loaded and auto-select location with ID 38
    ever(controller.mapLocations, (locations) {
      if (locations.isNotEmpty && controller.selectedLocation == null) {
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
        controller.selectedLocation = targetLocation;
      });

      // Animate camera to the selected location
      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(targetLocation.latitude, targetLocation.longitude),
            12, // Closer zoom for selected location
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
                  controller.selectedLocation = entry.value;
                });
              },
            ))
        .toSet();
  }

  void _dismissLocationCard() {
    setState(() {
      controller.selectedLocation = null;
    });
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
                                        final isSelected = controller
                                                .selectedCategoryId.value ==
                                            "";
                                        return Container(
                                          margin:
                                              const EdgeInsets.only(right: 12),
                                          child: GestureDetector(
                                            onTap: () {
                                              EasyLoading.show(
                                                  status: "Loading");
                                              controller.selectedCategoryId
                                                  .value = "";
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
                                          onTap: () async {
                                            // setState(() {
                                            EasyLoading.show(status: "Loading");
                                            controller.selectedCategoryId
                                                .value = category.id!;
                                            // });
                                            // TODO: Filter locations by selected category
                                            // For now, we'll just refresh the current locations
                                            await controller.fetchMapLocations(
                                              "",
                                              categoryId: controller
                                                  .selectedCategoryId.value,
                                            );

                                            if (controller.selectedLocation !=
                                                null) {
                                              if (controller
                                                  .mapLocations.isNotEmpty) {
                                                _autoSelectLocationWithId(
                                                    int.parse(controller
                                                        .mapLocations
                                                        .first
                                                        .id));
                                              } else {
                                                controller.selectedLocation =
                                                    null;
                                              }
                                            }

                                            EasyLoading.dismiss();
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 14, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: controller
                                                          .selectedCategoryId
                                                          .value ==
                                                      category.id
                                                  ? ColorConsts.blueColor
                                                  : ColorConsts
                                                      .kInputFieldColor,
                                              borderRadius:
                                                  BorderRadius.circular(25),
                                              border: Border.all(
                                                color: controller
                                                            .selectedCategoryId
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
                                                  Image.asset(
                                                    'assets/category-icons/${category.icon}',
                                                    width: 14,
                                                    color: controller
                                                                .selectedCategoryId
                                                                .value ==
                                                            category.id
                                                        ? Colors.black
                                                        : Colors
                                                            .white, // 👈 works only if the PNG is single-color (acts like a tint)
                                                  ),
                                                SizedBox(width: 4),
                                                Text(
                                                  category.name ?? 'Category',
                                                  style: TextStyle(
                                                    color: controller
                                                                .selectedCategoryId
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
                                      controller.selectedSegment =
                                          controller.selectedSegment == 0
                                              ? 1
                                              : 0;
                                      // Dismiss card when switching
                                      controller.selectedLocation = null;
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
                                          controller.selectedSegment == 0
                                              ? Icons.location_on_outlined
                                              : CupertinoIcons.map,
                                          size: isTablet ? 30 : 22,
                                          color: ColorConsts.kTextColor,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          controller.selectedSegment == 0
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
                              index: controller.selectedSegment,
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
                                              .setMapStyle(darkMapStyle);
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
                                                controller.selectedLocation ==
                                                    null) {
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
                                    if (controller.selectedLocation != null)
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        bottom: 32,
                                        child: Center(
                                          child: GestureDetector(
                                            onTap: () {},
                                            child: Dismissible(
                                              key: ValueKey(controller
                                                  .selectedLocation!.id),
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
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              blurRadius: 24,
                                                              spreadRadius: 2,
                                                              offset:
                                                                  Offset(0, 8),
                                                            ),
                                                          ],
                                                        ),
                                                        child: LocationCard(
                                                          location: controller
                                                              .selectedLocation!,
                                                          onTap: () async {
                                                            GoRouter.of(context)
                                                                .go('/home/location/${controller.selectedLocation!.slug}');
                                                          },
                                                          smallCard: true,
                                                          animateOnBuild: false,
                                                        ),
                                                      ),
                                                      Positioned(
                                                        top: 10,
                                                        right: 10,
                                                        child: GestureDetector(
                                                          onTap:
                                                              _dismissLocationCard,
                                                          child: Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Colors
                                                                  .black
                                                                  .withOpacity(
                                                                      0.5),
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
                                                // Track location list tap
                                                try {
                                                  Analytics.trackCustomEvent(
                                                      'location_list_tap',
                                                      'other',
                                                      metadata: {
                                                        'location_id':
                                                            location.id,
                                                        'location_name':
                                                            location.name,
                                                        'location_slug':
                                                            location.slug,
                                                        'action':
                                                            'navigate_from_list',
                                                        'source': 'map_screen',
                                                      });
                                                } catch (e) {
                                                  print(
                                                      'Error tracking location list tap: $e');
                                                }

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
                          // Track search result tap
                          try {
                            Analytics.trackCustomEvent(
                                'location_search_result_tap', 'search',
                                metadata: {
                                  'location_id': location.id,
                                  'location_name': location.name,
                                  'location_slug': location.slug,
                                  'action': 'select_from_search',
                                  'search_query':
                                      controller.searchController.value.text,
                                });
                          } catch (e) {
                            print('Error tracking search result tap: $e');
                          }

                          controller.searchController.value.text =
                              location.name;
                          controller.mapLocations.value = [location];
                          controller.selectedLocation = location;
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
