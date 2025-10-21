// ignore_for_file: file_names

import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/widgets/map-theme.dart';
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

  BitmapDescriptor? _cameraIcon;

  final MapController controller = Get.put(MapController());

  // --- New state for selected location ---

  // --- Category selection state ---

  // --- Mood options ---
  final List<String> moodOptions = [
    'Relaxation',
    'Adventure',
    'Family',
    'Sightseeing',
    'Exploring',
    'Date'
  ];

  // --- Filter modal state ---
  bool _isFilterModalOpen = false;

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

  IconData _getMoodIcon(String mood) {
    switch (mood) {
      case 'Relaxation':
        return Icons.spa;
      case 'Adventure':
        return Icons.hiking;
      case 'Family':
        return Icons.family_restroom;
      case 'Sightseeing':
        return Icons.camera_alt;
      case 'Exploring':
        return Icons.explore;
      case 'Date':
        return Icons.favorite;
      default:
        return Icons.help;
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
      appBar: _isFilterModalOpen ? null : appBarWithNotification(context),
      body: Stack(
        children: [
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
                  Obx(() => controller.showMap.value &&
                          (controller.selectedCategoryId.value.isNotEmpty ||
                              controller.selectedMood.value.isNotEmpty)
                      ? Container(
                          margin: const EdgeInsets.only(top: 16, bottom: 8),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (controller
                                  .selectedCategoryId.value.isNotEmpty)
                                _buildFilterTag(
                                  label: _getCategoryName(
                                      controller.selectedCategoryId.value),
                                  onRemove: () {
                                    controller.selectedCategoryId.value = "";
                                    controller.fetchMapLocations("",
                                        categoryId: "",
                                        mood: controller.selectedMood.value);
                                  },
                                ),
                              if (controller.selectedMood.value.isNotEmpty)
                                _buildFilterTag(
                                  label: controller.selectedMood.value,
                                  onRemove: () {
                                    controller.selectedMood.value = "";
                                    controller.fetchMapLocations("",
                                        categoryId:
                                            controller.selectedCategoryId.value,
                                        mood: "");
                                  },
                                ),
                            ],
                          ),
                        )
                      : SizedBox()),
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
                                  setState(() {
                                    controller.selectedSegment =
                                        controller.selectedSegment == 0 ? 1 : 0;
                                    // Dismiss card when switching
                                    controller.selectedLocation = null;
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
                                  setState(() {
                                    _isFilterModalOpen = !_isFilterModalOpen;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(isTablet ? 12 : 8),
                                  decoration: BoxDecoration(
                                    color: (controller.selectedCategoryId.value
                                                .isNotEmpty ||
                                            controller
                                                .selectedMood.value.isNotEmpty)
                                        ? ColorConsts.blueColor
                                        : ColorConsts.kInputFieldColor,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: (controller.selectedCategoryId
                                                  .value.isNotEmpty ||
                                              controller.selectedMood.value
                                                  .isNotEmpty)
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
                                                    .isNotEmpty)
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
                                    color: (controller.selectedCategoryId.value
                                                .isNotEmpty ||
                                            controller
                                                .selectedMood.value.isNotEmpty)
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
                                              constraints: const BoxConstraints(
                                                  maxWidth: 400),
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 24),
                                              child: Material(
                                                color: Colors.transparent,
                                                child: Stack(
                                                  children: [
                                                    Container(
                                                      decoration: BoxDecoration(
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
                                                          GoRouter.of(context).go(
                                                              '/home/location/${controller.selectedLocation!.slug}');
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
                                                            color: Colors.black
                                                                .withOpacity(
                                                                    0.5),
                                                            shape:
                                                                BoxShape.circle,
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
              )),

          // Filter Modal
          if (_isFilterModalOpen) _buildFilterModal(),
        ],
      ),
    );
  }

  Widget autoCompleteTextField() {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final fontSize = isTablet ? 20.0 : 16.0;
    final padding = isTablet ? 24.0 : 16.0;
    final verticalPadding = isTablet ? 20.0 : 12.0;

    return Obx(() => Column(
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
                suffixText:
                    // suffixIcon:
                    // Obx(() => controller.searchController.value.text.isNotEmpty
                    //     ? GestureDetector(
                    //         onTap: () {
                    //           controller.searchController.value.clear();
                    //           controller.fetchMapLocations("",
                    //               categoryId: "", mood: controller.selectedMood.value);
                    //           controller.mapSearchLocations.clear();
                    //           controller.showMap.value = true;
                    //         },
                    //         child: const Icon(
                    //           Icons.close,
                    //           color: ColorConsts.kBodyTextColor,
                    //         ),
                    //       )
                    //     :

                    '${controller.mapLocations.length} locations',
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
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 0),
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.mapSearchLocations.length,
                      itemBuilder: (context, index) {
                        final location = controller.mapSearchLocations[index];

                        return InkWell(
                            onTap: () {
                              controller.searchController.value.text =
                                  location.name;
                              controller.mapLocations.value = [location];
                              controller.selectedLocation = location;
                              controller.mapLocationsLoading.value = false;
                              controller.mapSearchLocations.clear();
                              controller.mapSearchLocationsLoading.value =
                                  false;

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
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Row(children: [
                                  Icon(
                                    Icons.search,
                                    color: ColorConsts.kBodyTextColor,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 7),
                                  Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.8,
                                    child: Text(
                                      location.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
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
        ));
  }

  // Helper method to build filter tags
  Widget _buildFilterTag({
    required String label,
    required VoidCallback onRemove,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: ColorConsts.blueColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ColorConsts.blueColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close,
              size: 16,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to get category name by ID
  String _getCategoryName(String categoryId) {
    if (categoryId.isEmpty) return 'All';
    try {
      final category = controller.mapLocationCategories.firstWhere(
        (cat) => cat.id == categoryId,
      );
      return category.name ?? 'Category';
    } catch (e) {
      return 'Category';
    }
  }

  // Filter Modal
  Widget _buildFilterModal() {
    return Positioned.fill(
      child: Container(
        color: ColorConsts.kBackgroundColor,
        child: Column(
          children: [
            // Header with status bar spacing
            Container(
              padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 15,
                  right: 15,
                  bottom: 10),
              decoration: BoxDecoration(
                color: ColorConsts.kBackgroundColor,
                border: Border(
                  bottom: BorderSide(
                    color: ColorConsts.kTextColor.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Close button (X)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isFilterModalOpen = false;
                      });
                    },
                    child: Container(
                      child: const Icon(
                        Icons.close,
                        size: 24,
                        color: ColorConsts.kTextColor,
                      ),
                    ),
                  ),
                  // Title
                  Text(
                    'Filter by',
                    style: TextStyle(
                      color: ColorConsts.kTextColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  // Reset button
                  GestureDetector(
                    onTap: () {
                      controller.selectedCategoryId.value = "";
                      controller.selectedMood.value = "";
                      controller.fetchMapLocations("",
                          categoryId: "", mood: "");
                    },
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        color: ColorConsts.blueColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Filter Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Categories',
                      style: TextStyle(
                        color: ColorConsts.kTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // All option
                        Obx(() => _buildModalCategoryChip(
                              label: 'All',
                              icon: Icons.apps,
                              isSelected:
                                  controller.selectedCategoryId.value == "",
                              onTap: () {
                                controller.selectedCategoryId.value = "";
                                controller.fetchMapLocations("",
                                    categoryId: "",
                                    mood: controller.selectedMood.value);
                              },
                            )),
                        // Category options
                        ...controller.mapLocationCategories.map((category) {
                          return Obx(() => _buildModalCategoryChip(
                                label: category.name ?? 'Category',
                                icon: null,
                                categoryIcon: category.icon,
                                isSelected:
                                    controller.selectedCategoryId.value ==
                                        category.id,
                                onTap: () async {
                                  controller.selectedMood.value = "";
                                  controller.selectedCategoryId.value =
                                      category.id!;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                  );
                                },
                              ));
                        }).toList(),
                      ],
                    ),

                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color:
                                ColorConsts.kTextColor.withValues(alpha: 0.1),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    // Mood Section
                    Text(
                      'Mood',
                      style: TextStyle(
                        color: ColorConsts.kTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // All mood option
                        Obx(() => _buildModalMoodChip(
                              label: 'All',
                              icon: Icons.mood,
                              isSelected: controller.selectedMood.value == "",
                              onTap: () {
                                controller.selectedMood.value = "";
                                controller.fetchMapLocations("",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: "");
                              },
                            )),
                        // Mood options
                        ...moodOptions.map((mood) {
                          return Obx(() => _buildModalMoodChip(
                                label: mood,
                                icon: _getMoodIcon(mood),
                                isSelected:
                                    controller.selectedMood.value == mood,
                                onTap: () async {
                                  controller.selectedMood.value = mood;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: mood,
                                  );
                                },
                              ));
                        }).toList(),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Footer with results count and show results button
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: ColorConsts.kInputFieldColor,
                border: Border(
                  top: BorderSide(
                    color: ColorConsts.kTextColor.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  // Results count
                  Obx(
                    () => Text(
                      '${controller.mapLocations.length} matching results',
                      style: const TextStyle(
                        color: ColorConsts.kTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Show results button
                  SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: () {
                        // if (controller.selectedLocation != null) {
                        if (controller.mapLocations.isNotEmpty) {
                          _autoSelectLocationWithId(
                              int.parse(controller.mapLocations.first.id));
                        } else {
                          controller.selectedLocation = null;
                        }
                        // }
                        setState(() {
                          _isFilterModalOpen = false;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: ColorConsts.blueColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            'Show results',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build modal category chips
  Widget _buildModalCategoryChip({
    required String label,
    IconData? icon,
    String? categoryIcon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected ? ColorConsts.blueColor : ColorConsts.kInputFieldColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? ColorConsts.blueColor
                : ColorConsts.kTextColor.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (categoryIcon != null && categoryIcon.isNotEmpty)
              Image.asset(
                'assets/category-icons/$categoryIcon',
                width: 12,
                height: 12,
                color: isSelected ? Colors.white : ColorConsts.kTextColor,
              )
            else if (icon != null)
              Icon(
                icon,
                size: 12,
                color: isSelected ? Colors.white : ColorConsts.kTextColor,
              ),
            if ((categoryIcon != null && categoryIcon.isNotEmpty) ||
                icon != null)
              const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : ColorConsts.kTextColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build modal mood chips
  Widget _buildModalMoodChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color:
              isSelected ? ColorConsts.blueColor : ColorConsts.kInputFieldColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? ColorConsts.blueColor
                : ColorConsts.kTextColor.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : ColorConsts.kTextColor,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : ColorConsts.kTextColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
