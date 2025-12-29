// ignore_for_file: file_names

import 'dart:async';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:qpc/Utils/consts/app_styles.dart';
import 'package:qpc/Utils/widgets/map-theme.dart';
import 'package:qpc/screens/common-widgets/appbar-with-notification.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/screens/map-screens/widgets/map_filter_modal.dart';
import 'package:qpc/screens/map-screens/utils/map_marker_icon_factory.dart';
import 'controller/map_controller.dart';
import 'package:qpc/not-used-screen/homescreen/models/mapLocation.dart';
import 'widgets/location_card.dart';

part 'parts/map_map_markers.dart';
part 'parts/map_map_carousel.dart';
part 'parts/map_map_search.dart';

class HomeScreenMap extends StatefulWidget {
  const HomeScreenMap({super.key});

  @override
  State<HomeScreenMap> createState() => _HomeScreenMapState();
}

class _HomeScreenMapState extends State<HomeScreenMap> {
  final MapMarkerIconFactory _markerIcons = MapMarkerIconFactory();
  GoogleMapController? _mapController;
  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  bool _isMapCreated = false;
  final PageController _locationCardController =
      PageController(viewportFraction: 0.82);
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target:
        LatLng(25.281997503328135, 51.5314921608459), // Custom Doha location
    zoom: 9, // Start zoomed out to show heatmap
  );

  final MapController controller = Get.put(MapController());
  LatLng? currentLocation = null;
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchResults = false;

  // --- Filter modal state ---
  bool _isFilterModalOpen = false;

  // Track visible bounds for filtering locations
  LatLngBounds? _visibleBounds;
  DateTime? _lastBoundsUpdate;
  static const Duration _boundsUpdateInterval = Duration(milliseconds: 500);

  // Double tap zoom handling
  Timer? _singleTapTimer;
  static const Duration _doubleTapDelay = Duration(milliseconds: 300);
  LatLng? _lastTapLocation;
  DateTime? _lastTapTime;
  static const Duration _doubleTapTimeWindow = Duration(milliseconds: 400);

  void _safeSetState(VoidCallback fn) {
    if (!mounted) return;
    setState(fn);
  }

  void _onMarkerIconsUpdated() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void initState() {
    controller.mapLocations.clear();
    controller.searchController.value.text = "";
    controller.showMap.value = true;
    controller.mapSearchLocations.clear();
    controller.selectedLocation = null;
    controller.selectedCategoryId.value = "";
    controller.selectedMood.value = "";
    controller.selectedSegment = 0;
    controller.fetchLocationAndCategories();
    super.initState();
    _loadCustomMarker();
    _searchFocusNode.addListener(() {
      if (_searchFocusNode.hasFocus) {
        _showSearchOverlay();
      } else {
        _hideSearchOverlay();
      }
    });
    // Listen for when locations are loaded and pre-generate icons
    ever(controller.mapLocations, (locations) {
      if (locations.isNotEmpty) {
        // Delay to ensure locations are fully set
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) {
            // Pre-generate category icons for new locations
            _preGenerateCategoryIcons();
            // Pre-generate place name icons if zoom level is high enough
            if (controller.currentZoom.value >=
                controller.placeNameZoomThreshold) {
              _preGeneratePlaceNameIcons();
            }
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _locationCardController.dispose();
    _mapController?.dispose();
    _controller = Completer<GoogleMapController>();
    _isMapCreated = false;
    _singleTapTimer?.cancel();
    super.dispose();
  }

  // Handle tap on map - detects double tap for zoom
  void _handleMapTap(LatLng location) {
    final now = DateTime.now();
    
    // Check if this is a double tap (same location within time window)
    if (_lastTapLocation != null &&
        _lastTapTime != null &&
        now.difference(_lastTapTime!) < _doubleTapTimeWindow) {
      // Calculate distance between taps (in degrees, approximate)
      final distance = _calculateDistance(_lastTapLocation!, location);
      
      // If taps are close enough (within ~100 meters), treat as double tap
      if (distance < 0.001) {
        _singleTapTimer?.cancel();
        _handleDoubleTapZoom(location);
        _lastTapLocation = null;
        _lastTapTime = null;
        return;
      }
    }
    
    // Store this tap for potential double tap detection
    _lastTapLocation = location;
    _lastTapTime = now;
    
    // Cancel any pending single tap and schedule new one
    _singleTapTimer?.cancel();
    _singleTapTimer = Timer(_doubleTapDelay, () {
      _hideSearchOverlay();
      _dismissLocationCard();
      _lastTapLocation = null;
      _lastTapTime = null;
    });
  }

  // Calculate approximate distance between two LatLng points (in degrees)
  double _calculateDistance(LatLng point1, LatLng point2) {
    final latDiff = (point1.latitude - point2.latitude).abs();
    final lngDiff = (point1.longitude - point2.longitude).abs();
    return latDiff + lngDiff; // Simple Manhattan distance approximation
  }

  // Handle double tap to zoom
  void _handleDoubleTapZoom(LatLng location) async {
    if (_mapController == null) return;

    try {
      // Get current zoom level and zoom in by 2 levels (or to max if close)
      final currentZoom = controller.currentZoom.value;
      final newZoom = (currentZoom + 2).clamp(7.0, 20.0);

      // Animate camera to the tapped location with increased zoom
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(location, newZoom),
      );

      // Update zoom level in controller
      controller.updateZoomLevel(newZoom);
    } catch (e) {
      print('Error handling double tap zoom: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final List<ExploreLocation> carouselLocations =
        controller.selectedLocation != null
            ? _getLocationsForCarousel()
            : <ExploreLocation>[];

    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        extendBodyBehindAppBar: true,
        appBar: _isFilterModalOpen ? null : appBarWithNotification(context),
        body: Stack(children: [
          // Main content
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Top spacing
                  SizedBox(
                      height:
                          kToolbarHeight + MediaQuery.of(context).padding.top),
                  // Search bar - always visible
                  Container(
                    width: MediaQuery.of(context).size.width,
                    child: autoCompleteTextField(),
                  ),
                  // Selected Filters Tags
                  FilterTags(controller: controller),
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
                              // Map/List Toggle
                              GestureDetector(
                                onTap: () {
                                  _hideSearchOverlay();
                                  setState(() {
                                    controller.selectedSegment =
                                        controller.selectedSegment == 0 ? 1 : 0;
                                    // Dismiss card when switching
                                    // controller.selectedLocation = null;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: isTablet ? 20 : 10,
                                      vertical: isTablet ? 10 : 7),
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
                                    mainAxisAlignment: MainAxisAlignment.center,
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

                              // Filter Icon
                              GestureDetector(
                                onTap: () {
                                  _hideSearchOverlay();
                                  setState(() {
                                    _isFilterModalOpen = !_isFilterModalOpen;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(isTablet ? 12 : 8),
                                  decoration: BoxDecoration(
                                    color:
                                        (controller.selectedCategoryId.value
                                                    .isNotEmpty ||
                                                controller.selectedMood.value
                                                    .isNotEmpty ||
                                                controller.selectedDemographic
                                                    .value.isNotEmpty ||
                                                controller.selectedType.value
                                                    .isNotEmpty ||
                                                controller.selectedBudget.value
                                                    .isNotEmpty ||
                                                controller.selectedTime.value
                                                    .isNotEmpty ||
                                                controller.selectedTimeOfTheDay
                                                    .value.isNotEmpty)
                                            ? ColorConsts.blueColor
                                            : ColorConsts.kInputFieldColor,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: (controller.selectedCategoryId
                                                  .value.isNotEmpty ||
                                              controller.selectedMood.value
                                                  .isNotEmpty ||
                                              controller.selectedDemographic
                                                  .value.isNotEmpty ||
                                              controller.selectedType.value
                                                  .isNotEmpty ||
                                              controller.selectedBudget.value
                                                  .isNotEmpty ||
                                              controller.selectedTime.value
                                                  .isNotEmpty ||
                                              controller.selectedTimeOfTheDay
                                                  .value.isNotEmpty)
                                          ? ColorConsts.blueColor
                                          : ColorConsts.kTextColor
                                              .withValues(alpha: 0.15),
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (controller.selectedCategoryId
                                                    .value.isNotEmpty ||
                                                controller.selectedMood.value
                                                    .isNotEmpty ||
                                                controller.selectedDemographic
                                                    .value.isNotEmpty ||
                                                controller.selectedType.value
                                                    .isNotEmpty ||
                                                controller.selectedBudget.value
                                                    .isNotEmpty ||
                                                controller.selectedTime.value
                                                    .isNotEmpty ||
                                                controller.selectedTimeOfTheDay
                                                    .value.isNotEmpty)
                                            ? ColorConsts.blueColor
                                                .withValues(alpha: 0.3)
                                            : ColorConsts.kBackgroundColor
                                                .withValues(alpha: 0.12),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.tune,
                                    size: isTablet ? 24 : 20,
                                    color:
                                        (controller.selectedCategoryId.value
                                                    .isNotEmpty ||
                                                controller.selectedMood.value
                                                    .isNotEmpty ||
                                                controller.selectedDemographic
                                                    .value.isNotEmpty ||
                                                controller.selectedType.value
                                                    .isNotEmpty ||
                                                controller.selectedBudget.value
                                                    .isNotEmpty ||
                                                controller.selectedTime.value
                                                    .isNotEmpty ||
                                                controller.selectedTimeOfTheDay
                                                    .value.isNotEmpty)
                                            ? Colors.white
                                            : ColorConsts.kTextColor,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              // Location Count
                              // Obx(
                              //   () => Text(
                              //     '${controller.mapLocations.length} locations',
                              //     style: TextStyle(
                              //         color: ColorConsts.kBodyTextColor,
                              //         fontSize: isTablet ? 22 : 15,
                              //         fontWeight: FontWeight.bold),
                              //   ),
                              // )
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
                                      child: Obx(() {
                                            // Access reactive values to ensure Obx rebuilds when they change
                                            final _ =
                                                controller.currentZoom.value;
                                            final __ =
                                                controller.showHeatmap.value;
                                            final ___ =
                                                controller.heatmapPoints.length;
                                            final ____ =
                                                controller.mapLocations.length;
                                            // Access visible bounds to trigger rebuild when it changes
                                            final _____ = _visibleBounds;
                                            return GoogleMap(
                                              mapType: MapType.normal,
                                              initialCameraPosition:
                                                  _initialCameraPosition,
                                              // Qatar-only bounds

                                              minMaxZoomPreference:
                                                  const MinMaxZoomPreference(
                                                      7, 20),
                                              markers: _buildMarkers(
                                                  controller.mapLocations),
                                              heatmaps: _buildHeatmaps(),
                                              onTap: (LatLng location) {
                                                _handleMapTap(location);
                                              },
                                              onCameraMove: (CameraPosition
                                                  position) async {
                                                controller.updateZoomLevel(
                                                    position.zoom);
                                                controller.updateMapCenter(
                                                    position.target.latitude,
                                                    position.target.longitude);

                                                // Update visible bounds for filtering locations (throttled)
                                                final now = DateTime.now();
                                                if (_mapController != null &&
                                                    (_lastBoundsUpdate ==
                                                            null ||
                                                        now.difference(
                                                                _lastBoundsUpdate!) >
                                                            _boundsUpdateInterval)) {
                                                  try {
                                                    final bounds =
                                                        await _mapController!
                                                            .getVisibleRegion();
                                                    setState(() {
                                                      _visibleBounds = bounds;
                                                      _lastBoundsUpdate = now;
                                                    });
                                                  } catch (e) {
                                                    // If getting bounds fails, continue without filtering
                                                    print(
                                                        'Error getting visible bounds: $e');
                                                  }
                                                }

                                                // Pre-generate place name icons for visible locations when zooming to 18+
                                                if (position.zoom >=
                                                    controller
                                                        .placeNameZoomThreshold) {
                                                  _preGeneratePlaceNameIcons();
                                                } else if (position.zoom >=
                                                    controller
                                                        .heatmapZoomThreshold) {
                                                  // Pre-generate category icons when showing individual markers
                                                  _preGenerateCategoryIcons();
                                                }
                                              },
                                              onMapCreated:
                                                  (controllerMap) async {
                                                await controllerMap
                                                    .setMapStyle(darkMapStyle);

                                                // Get initial visible bounds
                                                try {
                                                  final bounds =
                                                      await controllerMap
                                                          .getVisibleRegion();
                                                  setState(() {
                                                    _visibleBounds = bounds;
                                                  });
                                                } catch (e) {
                                                  print(
                                                      'Error getting initial visible bounds: $e');
                                                }

                                                if (currentLocation != null) {
                                                  controllerMap.animateCamera(
                                                    CameraUpdate.newLatLngZoom(
                                                      currentLocation!,
                                                      12,
                                                    ),
                                                  );
                                                  currentLocation = null;
                                                } else if (controller
                                                        .selectedLocation !=
                                                    null) {
                                                  if (controller
                                                              .selectedLocation!
                                                              .latitude !=
                                                          0.0 &&
                                                      controller
                                                              .selectedLocation!
                                                              .longitude !=
                                                          0.0) {
                                                    controllerMap.animateCamera(
                                                      CameraUpdate
                                                          .newLatLngZoom(
                                                        LatLng(
                                                            controller
                                                                .selectedLocation!
                                                                .latitude,
                                                            controller
                                                                .selectedLocation!
                                                                .longitude),
                                                        15,
                                                      ),
                                                    );
                                                  }
                                                }

                                                if (!_isMapCreated &&
                                                    !_controller.isCompleted) {
                                                  _isMapCreated = true;
                                                  _mapController =
                                                      controllerMap;
                                                  _controller
                                                      .complete(controllerMap);

                                                  // Update visible bounds after map is ready
                                                  try {
                                                    final bounds =
                                                        await controllerMap
                                                            .getVisibleRegion();
                                                    setState(() {
                                                      _visibleBounds = bounds;
                                                    });
                                                  } catch (e) {
                                                    print(
                                                        'Error getting visible bounds after map ready: $e');
                                                  }
                                                }
                                              },
                                              myLocationEnabled: true,
                                              myLocationButtonEnabled: false,
                                              zoomControlsEnabled: false,
                                              buildingsEnabled: false,
                                              mapToolbarEnabled: false,
                                              scrollGesturesEnabled: true,
                                              zoomGesturesEnabled: true,
                                            );
                                          })),
                                  Positioned(
                                    bottom: 20,
                                    right: 20,
                                    child: FloatingActionButton(
                                      backgroundColor: Colors.white,
                                      shape: const CircleBorder(),
                                      onPressed: _goToMyLocation,
                                      child: const Icon(Icons.my_location,
                                          color: Colors.black),
                                    ),
                                  ),
                                  if (carouselLocations.isNotEmpty)
                                    _buildLocationCarouselOverlay(
                                        context, carouselLocations),
                                  Positioned(
                                    bottom: 0,
                                    child: Container(
                                      color: ColorConsts.kBackgroundColor,
                                      height: 2,
                                      width: MediaQuery.of(context).size.width,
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
                                                  '/home/location/${location.slug}?place_id=${location.googlePlacesId}');
                                            },
                                          );
                                        },
                                      )),
                            ],
                          ),
                        )
                      : Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _hideSearchOverlay,
                            child: const SizedBox(),
                          ),
                        )),
                ],
              )),

          if (_isFilterModalOpen)
            MapFilterModal(
              controller: controller,
              onClose: () {
                setState(() {
                  _isFilterModalOpen = false;
                });
              },
              onShowResults: () {
                // _autoSelectLocationWithId(locationId);
              },
            ),
          // )
          // ]);
        ]));
  }
}
