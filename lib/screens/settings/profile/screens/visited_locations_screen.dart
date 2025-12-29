import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/Utils/widgets/map-theme.dart';
import 'package:qap/models/visited_location.dart';
import 'package:qap/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:qap/not-used-screen/homescreen/models/mapLocation.dart';
import 'package:qap/screens/itinaries/screens/location-picker-modal.dart';
import 'package:qap/screens/map-screens/controller/map_controller.dart';
import 'package:qap/screens/map-screens/utils/map_marker_icon_factory.dart';
import 'package:qap/screens/map-screens/widgets/location_card.dart';
import 'package:qap/screens/settings/profile/controller/visited_locations_controller.dart';

class VisitedLocationsScreen extends StatefulWidget {
  const VisitedLocationsScreen({super.key});

  @override
  State<VisitedLocationsScreen> createState() => _VisitedLocationsScreenState();
}

class _VisitedLocationsScreenState extends State<VisitedLocationsScreen> {
  final MapController controller = Get.put(MapController());
  final MapMarkerIconFactory _markerIcons = MapMarkerIconFactory();
  RxBool showMap = true.obs;
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target:
        LatLng(25.281997503328135, 51.5314921608459), // Custom Doha location
    zoom: 9, // Start zoomed out to show heatmap
  );
  GoogleMapController? _mapController;
  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  bool _isMapCreated = false;
  late final VisitedLocationsController visitedLocationsController;
  RxDouble currentZoom = 9.0.obs;
  final PageController _locationCardController =
      PageController(viewportFraction: 0.82);
  @override
  void initState() {
    super.initState();

    visitedLocationsController = Get.put(
      VisitedLocationsController(),
      tag: 'visited_locations_screen',
    );
    visitedLocationsController.loadVisitedLocations();
    _loadCustomMarker();
    ever(visitedLocationsController.visitedLocationsLocations, (locations) {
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

  Future<void> _loadCustomMarker() async {
    await _markerIcons.preloadCategoryIcons(controller.mapLocationCategories);
  }

  void _preGeneratePlaceNameIcons() {
    for (final location
        in visitedLocationsController.visitedLocationsLocations) {
      _markerIcons.prefetchPlaceNameIcon(
        location,
        onIconReady: _onMarkerIconsUpdated,
      );
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    Get.delete<VisitedLocationsController>(tag: 'visited_locations_screen');
    super.dispose();
  }

  Set<Marker> _buildMarkers(List<ExploreLocation> locations) {
    return locations.asMap().entries.map((entry) {
      final location = entry.value;
      final zoom = controller.currentZoom.value;
      final showPlaceName = zoom >= controller.placeNameZoomThreshold;

      final BitmapDescriptor markerIcon = showPlaceName
          ? _getPlaceNameIcon(location)
          : _getCategoryIcon(location);

      return Marker(
        markerId: MarkerId('marker_${entry.key}_${location.id}'),
        position: LatLng(location.latitude, location.longitude),
        icon: markerIcon,
        onTap: () => _onLocationSelected(location),
      );
    }).toSet();
  }

  void _onLocationSelected(ExploreLocation location) {
    if (!mounted) return;
    _safeSetState(() {
      controller.selectedLocation = location;
    });
    _centerLocationInCarousel(location.id);
  }

  void _safeSetState(VoidCallback fn) {
    if (!mounted) return;
    setState(fn);
  }

  List<ExploreLocation> _getLocationsForCarousel() {
    final selectedLocation = controller.selectedLocation;

    if (selectedLocation == null) {
      return visitedLocationsController.visitedLocationsLocations;
    }

    final alreadyVisible = visitedLocationsController.visitedLocationsLocations
        .any((location) => location.id == selectedLocation.id);

    if (alreadyVisible) {
      return visitedLocationsController.visitedLocationsLocations;
    }

    return [
      ...visitedLocationsController.visitedLocationsLocations,
      selectedLocation
    ];
  }

  void _centerLocationInCarousel(String locationId) {
    final carouselLocations = _getLocationsForCarousel();
    final targetIndex =
        carouselLocations.indexWhere((location) => location.id == locationId);

    if (targetIndex == -1) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_locationCardController.hasClients) return;

      final currentPage = _locationCardController.page?.round();
      if (currentPage == targetIndex) return;

      _locationCardController.animateToPage(
        targetIndex,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _buildLocationCarouselOverlay(
      BuildContext context, List<ExploreLocation> locations) {
    final selectedLocation = controller.selectedLocation;
    if (selectedLocation == null || locations.isEmpty) {
      return const SizedBox.shrink();
    }

    final double maxCardWidth =
        min(420.w, MediaQuery.of(context).size.width - 24.w);

    return Positioned(
        left: 0,
        right: 0,
        bottom: 1.h,
        child: Dismissible(
          key: const ValueKey('visited_locations_carousel'),
          direction: DismissDirection.down,
          onDismissed: (_) => _dismissLocationCard(),
          child: SizedBox(
            height: 230,
            child: PageView.builder(
              controller: _locationCardController,
              itemCount: locations.length,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) {
                final location = locations[index];
                if (controller.selectedLocation?.id == location.id) return;
                if (!mounted) return;
                _safeSetState(() {
                  controller.selectedLocation = location;
                });
              },
              itemBuilder: (context, index) {
                final location = locations[index];
                final isSelected = location.id == selectedLocation.id;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  padding: EdgeInsets.symmetric(horizontal: 0.w),
                  margin: EdgeInsets.only(
                    top: isSelected ? 0 : 10.h,
                    bottom: isSelected ? 0 : 10.h,
                  ),
                  child: Stack(
                    children: [
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: maxCardWidth,
                          minWidth: 240.w,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: const [
                            BoxShadow(
                              blurRadius: 24,
                              spreadRadius: 2,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: LocationCard(
                          location: location,
                          onTap: () async {
                            GoRouter.of(context).go(
                                '/${AppRoutes.userProfileRoute}/location/${location.slug}?place_id=${location.googlePlacesId}');
                          },
                          smallCard: true,
                          animateOnBuild: false,
                        ),
                      ),
                      Positioned(
                        top: 10.h,
                        right: 10.w,
                        child: GestureDetector(
                          onTap: _dismissLocationCard,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            padding: EdgeInsets.all(4.w),
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: ColorConsts.kTextColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ));
  }

  void _dismissLocationCard() {
    _safeSetState(() {
      controller.selectedLocation = null;
    });
  }

  BitmapDescriptor _getPlaceNameIcon(ExploreLocation location) {
    return _markerIcons.getPlaceNameIcon(
      location,
      onIconReady: _onMarkerIconsUpdated,
    );
  }

  void _onMarkerIconsUpdated() {
    if (!mounted) return;
    setState(() {});
  }

  void _preGenerateCategoryIcons() {
    for (final location in controller.mapLocations) {
      _markerIcons.prefetchCategoryIcon(
        location,
        onIconReady: _onMarkerIconsUpdated,
      );
    }
  }

  BitmapDescriptor _getCategoryIcon(ExploreLocation location) {
    return _markerIcons.getCategoryIcon(
      location,
      onIconReady: _onMarkerIconsUpdated,
    );
  }

  void _openAddVisitedLocationModal() {
    showDialog(
      context: context,
      builder: (dialogContext) => LocationPickerModal(
        onLocationAdded: () {
          visitedLocationsController.refreshVisitedLocations();
        },
        purpose: LocationPickerPurpose.markVisited,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(() {
      if (visitedLocationsController.isLoading.value &&
          visitedLocationsController.visitedLocations.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(
            color: ColorConsts.blueColor,
          ),
        );
      }

      if (visitedLocationsController.visitedLocations.isEmpty) {
        return RefreshIndicator(
          onRefresh: visitedLocationsController.refreshVisitedLocations,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
            children: [
              Icon(
                Icons.travel_explore,
                color: ColorConsts.kBodyTextColor,
                size: 48.w,
              ),
              SizedBox(height: 16.h),
              Text(
                'No visited locations yet',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: ColorConsts.kTextColor),
              ),
              SizedBox(height: 8.h),
              Text(
                'Mark a location as visited from its detail page to build your travel map.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: ColorConsts.kBodyTextColor,
                ),
              ),
              SizedBox(height: 24.h),
              Align(
                child: TextButton.icon(
                  onPressed: _openAddVisitedLocationModal,
                  style: TextButton.styleFrom(
                    padding:
                        EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
                    foregroundColor: ColorConsts.blueColor,
                    side: BorderSide(
                      color: ColorConsts.blueColor.withOpacity(0.4),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  icon: Icon(Icons.add, size: 20.sp),
                  label: Text(
                    'Add visited place',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: ColorConsts.blueColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Obx(() => RefreshIndicator(
            onRefresh: visitedLocationsController.refreshVisitedLocations,
            child: Column(
              children: [
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Places you have visited',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: ColorConsts.kTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Obx(() => IconButton(
                            onPressed: () => showMap.value = !showMap.value,
                            icon: Icon(
                              showMap.value ? Icons.list : Icons.map,
                              size: 22.sp,
                              color: ColorConsts.blueColor,
                            ),
                            tooltip: showMap.value ? 'Show list' : 'Show map',
                            style: IconButton.styleFrom(
                              padding: EdgeInsets.all(8.w),
                            ),
                          )),
                      SizedBox(width: 8.w),
                      TextButton.icon(
                        onPressed: _openAddVisitedLocationModal,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14.w, vertical: 6.h),
                          foregroundColor: ColorConsts.blueColor,
                          side: BorderSide(
                            color: ColorConsts.blueColor.withOpacity(0.4),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        icon: Icon(Icons.add, size: 18.sp),
                        label: Text(
                          'Add',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: ColorConsts.blueColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showMap.value)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24.r),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.5,
                        child: Obx(() {
                          // Access reactive values to ensure Obx rebuilds when they change
                          final _ = controller.currentZoom.value;

                          return Stack(children: [
                            GoogleMap(
                              mapType: MapType.normal,
                              initialCameraPosition: _initialCameraPosition,
                              minMaxZoomPreference:
                                  const MinMaxZoomPreference(7, 20),
                              markers: _buildMarkers(visitedLocationsController
                                  .visitedLocationsLocations),
                              onCameraMove: (CameraPosition position) async {
                                controller.updateZoomLevel(position.zoom);
                                controller.updateMapCenter(
                                    position.target.latitude,
                                    position.target.longitude);

                                // Pre-generate place name icons for visible locations when zooming to 18+
                                if (position.zoom >=
                                    controller.placeNameZoomThreshold) {
                                  _preGeneratePlaceNameIcons();
                                } else if (position.zoom >=
                                    controller.heatmapZoomThreshold) {
                                  // Pre-generate category icons when showing individual markers
                                  _preGenerateCategoryIcons();
                                }
                              },
                              onMapCreated: (controllerMap) async {
                                await controllerMap.setMapStyle(darkMapStyle);

                                if (!_isMapCreated &&
                                    !_controller.isCompleted) {
                                  _isMapCreated = true;
                                  _mapController = controllerMap;
                                  _controller.complete(controllerMap);
                                }
                              },
                              myLocationEnabled: true,
                              myLocationButtonEnabled: false,
                              zoomControlsEnabled: false,
                              buildingsEnabled: false,
                              mapToolbarEnabled: false,
                              scrollGesturesEnabled: true,
                              zoomGesturesEnabled: true,
                              tiltGesturesEnabled: true,
                              rotateGesturesEnabled: true,
                            ),
                            if (visitedLocationsController
                                .visitedLocationsLocations.isNotEmpty)
                              _buildLocationCarouselOverlay(
                                  context,
                                  visitedLocationsController
                                      .visitedLocationsLocations),
                          ]);
                        }),
                      ),
                    ),
                  ),
                if (!showMap.value)
                  Expanded(
                    child: Obx(() => ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          itemCount: visitedLocationsController
                              .visitedLocations.length,
                          itemBuilder: (context, index) {
                            final visited = visitedLocationsController
                                .visitedLocations[index];
                            return _VisitedLocationTile(
                              visitedLocation: visited,
                              isDeleting: visitedLocationsController.deletingIds
                                  .contains(visited.id),
                              onView: () {
                                GoRouter.of(context).go(
                                  '/${AppRoutes.userProfileRoute}/location/${visited.location.slug}?place_id=${visited.location.googlePlacesId}',
                                );
                              },
                              onDelete: () async {
                                // Show confirmation dialog
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: Text(
                                      'Remove visited location?',
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w600,
                                        color: ColorConsts.kTextColor,
                                      ),
                                    ),
                                    content: Text(
                                      'Are you sure you want to remove "${visited.location.name}" from your visited locations?',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: ColorConsts.kBodyTextColor,
                                      ),
                                    ),
                                    backgroundColor: ColorConsts.kCardsColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(false),
                                        child: Text(
                                          'Cancel',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: ColorConsts.kBodyTextColor,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(true),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.red,
                                        ),
                                        child: Text(
                                          'Remove',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirmed != true || !mounted) return;

                                final success = await visitedLocationsController
                                    .removeVisitedLocation(
                                        int.parse(visited.location.id!));
                                if (mounted) {
                                  showSnackBar(
                                      success
                                          ? 'Location removed from visited list'
                                          : 'Failed to remove location. Please try again.',
                                      success,
                                      context);
                                }
                              },
                            );
                          },
                        )),
                  ),
              ],
            ),
          ));
    });
  }
}

class _VisitedLocationTile extends StatelessWidget {
  const _VisitedLocationTile({
    required this.visitedLocation,
    required this.onView,
    required this.onDelete,
    required this.isDeleting,
  });

  final VisitedLocation visitedLocation;
  final VoidCallback onView;
  final VoidCallback onDelete;
  final bool isDeleting;

  String get _visitedLabel {
    if (visitedLocation.visitedAt == null) return 'Visited';
    final formatter = DateFormat('MMM d, yyyy');
    return 'Visited on ${formatter.format(visitedLocation.visitedAt!.toLocal())}';
  }

  @override
  Widget build(BuildContext context) {
    final location = visitedLocation.location;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 0.w, vertical: 8.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: ColorConsts.kBodyTextColor.withOpacity(0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            location.name,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: ColorConsts.kTextColor,
            ),
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: ColorConsts.kBodyTextColor,
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  location.address ?? '—',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Chip(
                backgroundColor: ColorConsts.blueColor.withOpacity(0.15),
                label: Text(
                  _visitedLabel,
                  style: TextStyle(
                    color: ColorConsts.blueColor,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onView,
                child: Text(
                  'View',
                  style: TextStyle(fontSize: 13.sp),
                ),
              ),
              SizedBox(width: 8.w),
              IconButton(
                onPressed: isDeleting ? null : onDelete,
                icon: isDeleting
                    ? SizedBox(
                        width: 20.w,
                        height: 20.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.red.withOpacity(0.7),
                          ),
                        ),
                      )
                    : Icon(
                        Icons.delete_outline,
                        size: 20.sp,
                        color: Colors.red.withOpacity(0.7),
                      ),
                tooltip: 'Remove from visited',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
