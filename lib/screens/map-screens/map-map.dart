// ignore_for_file: file_names

import 'dart:async';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:qpc/Utils/consts/app_styles.dart';
import 'package:qpc/Utils/widgets/map-theme.dart';
import 'package:qpc/screens/common-widgets/appbar-with-notification.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/screens/map-screens/widgets/map_filter_modal.dart';
import 'controller/map_controller.dart';
import 'package:qpc/not-used-screen/homescreen/models/mapLocation.dart';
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
    zoom: 9, // Start zoomed out to show heatmap
  );

  // Cache for place name icons
  final Map<String, BitmapDescriptor> _placeNameIconCache = {};
  // Cache for category icons
  final Map<String, BitmapDescriptor> _categoryIconCache = {};
  // Track icons currently being loaded to prevent duplicates
  final Set<String> _loadingCategoryIcons = {};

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
    // Listen for when locations are loaded and auto-select location with ID 38
    ever(controller.mapLocations, (locations) {
      if (locations.isNotEmpty && controller.selectedLocation == null) {
        // Delay to ensure map is ready
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_isMapReady) {}
        });
        // Pre-generate category icons for new locations
        _preGenerateCategoryIcons();
      }
    });
  }

  void _showSearchOverlay() {
    if (!_showSearchResults) {
      setState(() {
        _showSearchResults = true;
      });
    }
    if (controller.showMap.value) {
      controller.showMap.value = false;
    }
  }

  void _hideSearchOverlay() {
    if (!mounted) return;
    if (_showSearchResults || !controller.showMap.value) {
      setState(() {
        _showSearchResults = false;
      });
    }
    if (!controller.showMap.value) {
      controller.showMap.value = true;
    }
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }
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
    await _prepareCategoryIcons();
  }

  Future<void> _prepareCategoryIcons() async {
    // Pre-generate category icons for common categories

    for (final category in controller.mapLocationCategories) {
      if (category.name != null && category.icon != null) {
        // Use lowercase for consistent caching
        final categoryName = category.name!.toLowerCase();
        _categoryIconCache[categoryName] = await _createCategoryIcon(
          icon: category.icon!,
        );
      }
    }
  }

  Future<BitmapDescriptor> _createCategoryIcon({
    required String icon,
    double targetWidth = 54, // you can tune this for visual size
  }) async {
    try {
      final String assetPath = 'assets/map-icons/$icon';

      // Load image bytes
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();

      // Decode image
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image originalImage = frameInfo.image;

      // Compute proportional height
      final double aspectRatio = originalImage.width / originalImage.height;
      final double targetHeight = targetWidth / aspectRatio;

      // Resize proportionally
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);
      final Paint paint = Paint()..isAntiAlias = true;

      canvas.drawImageRect(
        originalImage,
        Rect.fromLTWH(0, 0, originalImage.width.toDouble(),
            originalImage.height.toDouble()),
        Rect.fromLTWH(0, 0, targetWidth, targetHeight),
        paint,
      );

      final ui.Image resized = await recorder
          .endRecording()
          .toImage(targetWidth.toInt(), targetHeight.toInt());
      final ByteData? resizedBytes =
          await resized.toByteData(format: ui.ImageByteFormat.png);

      return BitmapDescriptor.fromBytes(resizedBytes!.buffer.asUint8List());
    } catch (e) {
      print('❌ Error loading category icon: $e');
      return BitmapDescriptor.defaultMarker;
    }
  }

  // Get visible locations based on current viewport bounds
  List<ExploreLocation> _getVisibleLocations(
      List<ExploreLocation> allLocations) {
    if (_visibleBounds == null) {
      // If bounds not available yet, return all locations (will be filtered on next update)
      return allLocations;
    }

    return allLocations.where((location) {
      final lat = location.latitude;
      final lng = location.longitude;

      // Check if location is within visible bounds
      return lat >= _visibleBounds!.southwest.latitude &&
          lat <= _visibleBounds!.northeast.latitude &&
          lng >= _visibleBounds!.southwest.longitude &&
          lng <= _visibleBounds!.northeast.longitude;
    }).toList();
  }

  Set<Marker> _buildMarkers(List<ExploreLocation> locations) {
    // If showing heatmap, return empty markers
    if (controller.showHeatmap.value) return {};

    // Filter to only visible locations
    final visibleLocations = _getVisibleLocations(locations);

    // Build individual markers only for visible locations
    Set<Marker> markers = visibleLocations.asMap().entries.map((entry) {
      final location = entry.value;
      final zoom = controller.currentZoom.value;

      // At zoom 18+, show place name with icon
      final showPlaceName = zoom >= MapController.placeNameZoomThreshold;

      // Get appropriate icon based on zoom level and category
      BitmapDescriptor markerIcon;
      if (showPlaceName) {
        markerIcon = _getPlaceNameIcon(location);
      } else {
        markerIcon = _getCategoryIcon(location);
      }

      return Marker(
        markerId: MarkerId('marker_${entry.key}_${location.id}'),
        position: LatLng(location.latitude, location.longitude),
        icon: markerIcon,
        // infoWindow: InfoWindow(title: location.name, snippet: location.address),
        onTap: () {
          setState(() {
            controller.selectedLocation = location;
          });
        },
      );
    }).toSet();
    return markers;
  }

  Set<Heatmap> _buildHeatmaps() {
    if (!controller.showHeatmap.value || controller.heatmapPoints.isEmpty) {
      return {};
    }

    // Convert HeatmapPoint to WeightedLatLng
    // Create multiple WeightedLatLng points based on intensity to represent density
    List<WeightedLatLng> weightedPoints = [];
    for (final point in controller.heatmapPoints) {
      // Create multiple points based on intensity (density)
      // Higher intensity = more points at the same location = higher heatmap intensity
      int pointCount = (point.intensity * 25).round().clamp(1, 25);

      for (int i = 0; i < pointCount; i++) {
        weightedPoints.add(WeightedLatLng(point.center));
      }
    }

    // Calculate radius based on platform (similar to map_screen.dart example)
    final int radius;

    radius = switch (defaultTargetPlatform) {
      TargetPlatform.android => 50,
      TargetPlatform.iOS => 60,
      _ => 50,
    };

    return {
      Heatmap(
        heatmapId: const HeatmapId('locations_heatmap'),
        data: weightedPoints,
        gradient: const HeatmapGradient(<HeatmapGradientColor>[
          HeatmapGradientColor(
              Color.fromRGBO(112, 196, 188, 0.0), 0.0), // transparent teal
          HeatmapGradientColor(Color.fromRGBO(112, 196, 188, 1.0), 0.2), // teal
          HeatmapGradientColor(Color.fromRGBO(255, 255, 0, 1.0), 0.5), // yellow
          HeatmapGradientColor(Color.fromRGBO(0, 255, 0, 1.0), 0.7), // green
          HeatmapGradientColor(
              Color.fromARGB(255, 255, 0, 0), 1.0), // red (visible)
        ]),
        maxIntensity: 1,
        radius: HeatmapRadius.fromPixels(radius),
      ),
    };
  }

  // Get place name icon (synchronous, returns cached or default)
  BitmapDescriptor _getPlaceNameIcon(ExploreLocation location) {
    final placeName = location.name;
    final categoryIcon = location.category?.icon;
    final cacheKey =
        categoryIcon != null ? '${placeName}_${categoryIcon}' : placeName;

    // If not cached, trigger async loading
    if (!_placeNameIconCache.containsKey(cacheKey)) {
      _buildPlaceNameIcon(location).then((icon) {
        if (mounted) {
          setState(() {
            // Trigger rebuild to show new icon
          });
        }
      });
    }

    return _placeNameIconCache[cacheKey] ?? BitmapDescriptor.defaultMarker;
  }

  // Get category icon (synchronous, returns cached or default)
  BitmapDescriptor _getCategoryIcon(ExploreLocation location) {
    if (location.category?.name != null && location.category?.icon != null) {
      final categoryName = location.category!.name!.toLowerCase();
      final cachedIcon = _categoryIconCache[categoryName];
      if (cachedIcon != null) {
        return cachedIcon;
      }
      // If not cached, load it asynchronously and trigger rebuild
      _loadCategoryIconForLocation(location);
    }
    return BitmapDescriptor.defaultMarker;
  }

  // Load category icon for a location asynchronously
  void _loadCategoryIconForLocation(ExploreLocation location) {
    if (location.category?.name == null || location.category?.icon == null)
      return;

    final categoryName = location.category!.name!.toLowerCase();
    // Don't load if already cached or currently loading
    if (_categoryIconCache.containsKey(categoryName) ||
        _loadingCategoryIcons.contains(categoryName)) return;

    _loadingCategoryIcons.add(categoryName);
    _createCategoryIcon(icon: location.category!.icon!).then((icon) {
      if (mounted) {
        _categoryIconCache[categoryName] = icon;
        _loadingCategoryIcons.remove(categoryName);
        setState(() {
          // Trigger rebuild to show new icon
        });
      }
    }).catchError((e) {
      _loadingCategoryIcons.remove(categoryName);
      print('Error loading category icon for ${location.category!.name}: $e');
    });
  }

  // Pre-generate place name icons for visible locations only
  void _preGeneratePlaceNameIcons() {
    // Only generate icons for locations visible in current viewport
    final visibleLocations = _getVisibleLocations(controller.mapLocations);

    for (final location in visibleLocations) {
      final placeName = location.name;
      final categoryIcon = location.category?.icon;
      final cacheKey =
          categoryIcon != null ? '${placeName}_${categoryIcon}' : placeName;

      if (!_placeNameIconCache.containsKey(cacheKey)) {
        _buildPlaceNameIcon(location).then((icon) {
          if (mounted) {
            setState(() {
              // Trigger rebuild to show new icons
            });
          }
        });
      }
    }
  }

  // Pre-generate category icons for all locations
  void _preGenerateCategoryIcons() {
    for (final location in controller.mapLocations) {
      if (location.category?.name != null && location.category?.icon != null) {
        final categoryName = location.category!.name!.toLowerCase();
        if (!_categoryIconCache.containsKey(categoryName) &&
            !_loadingCategoryIcons.contains(categoryName)) {
          _loadingCategoryIcons.add(categoryName);
          _createCategoryIconForLocation(location).then((icon) {
            _loadingCategoryIcons.remove(categoryName);
            if (mounted) {
              setState(() {
                // Trigger rebuild to show new icons
              });
            }
          }).catchError((e) {
            _loadingCategoryIcons.remove(categoryName);
            print(
                'Error pre-generating category icon for ${location.category!.name}: $e');
          });
        }
      }
    }
  }

  Future<BitmapDescriptor> _createCategoryIconForLocation(
      ExploreLocation location) async {
    if (location.category?.name == null || location.category?.icon == null) {
      return BitmapDescriptor.defaultMarker;
    }

    final categoryName = location.category!.name!.toLowerCase();
    // Check if already cached
    if (_categoryIconCache.containsKey(categoryName)) {
      return _categoryIconCache[categoryName]!;
    }

    final icon = location.category!.icon!;
    final uiIcon = await _createCategoryIcon(icon: icon);
    _categoryIconCache[categoryName] = uiIcon;
    return uiIcon;
  }

  Future<BitmapDescriptor> _buildPlaceNameIcon(ExploreLocation location) async {
    final placeName = location.name;
    final categoryIcon = location.category?.icon;

    final cacheKey =
        categoryIcon != null ? '${placeName}_${categoryIcon}' : placeName;
    if (_placeNameIconCache.containsKey(cacheKey)) {
      return _placeNameIconCache[cacheKey]!;
    }

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    // Load category icon if available
    ui.Image? categoryImage;
    if (categoryIcon != null) {
      try {
        final String assetPath = 'assets/map-icons/$categoryIcon';
        final ByteData iconData = await rootBundle.load(assetPath);
        final Uint8List bytes = iconData.buffer.asUint8List();
        final ui.Codec codec = await ui.instantiateImageCodec(bytes);
        final ui.FrameInfo frameInfo = await codec.getNextFrame();
        categoryImage = frameInfo.image;
      } catch (e) {
        print('Error loading category icon for place name: $e');
      }
    }

    // Layout and size setup
    const double iconSize = 80.0;
    const double iconPadding = 10.0;
    const double verticalPadding = 8.0;
    const double horizontalPadding = 12.0;

    // Prepare text
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: placeName,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final double textWidth = textPainter.width;
    final double textHeight = textPainter.height;

    // Maintain category icon aspect ratio
    double drawWidth = 0, drawHeight = 0;
    if (categoryImage != null) {
      final double aspectRatio =
          categoryImage.width.toDouble() / categoryImage.height.toDouble();

      if (aspectRatio > 1) {
        // Landscape icon
        drawWidth = iconSize;
        drawHeight = iconSize / aspectRatio;
      } else {
        // Portrait or square icon
        drawWidth = iconSize * aspectRatio;
        drawHeight = iconSize;
      }
    }

    // Calculate total dimensions
    final double totalContentWidth =
        (categoryImage != null ? drawWidth + iconPadding : 0) + textWidth;
    final double contentHeight = max(drawHeight, textHeight);
    final double iconWidth = totalContentWidth + (horizontalPadding * 2);
    final double iconHeight = contentHeight + (verticalPadding * 2);

    // Draw category icon (if available)
    if (categoryImage != null) {
      final double iconX = horizontalPadding;
      final double iconY = (iconHeight - drawHeight) / 2;

      canvas.drawImageRect(
        categoryImage,
        Rect.fromLTWH(
          0,
          0,
          categoryImage.width.toDouble(),
          categoryImage.height.toDouble(),
        ),
        Rect.fromLTWH(iconX, iconY, drawWidth, drawHeight),
        Paint(),
      );
    }

    // Draw text beside the icon
    final double textX = horizontalPadding +
        (categoryImage != null ? drawWidth + iconPadding : 0);
    final double textY = (iconHeight - textHeight) / 2;
    textPainter.paint(canvas, Offset(textX, textY));

    // Convert to BitmapDescriptor
    final ui.Image img = await recorder.endRecording().toImage(
          iconWidth.toInt(),
          iconHeight.toInt(),
        );
    final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
    final BitmapDescriptor bitmap =
        BitmapDescriptor.fromBytes(data!.buffer.asUint8List());

    // Clean up and cache
    categoryImage?.dispose();
    _placeNameIconCache[cacheKey] = bitmap;

    return bitmap;
  }

  void _dismissLocationCard() {
    setState(() {
      controller.selectedLocation = null;
    });
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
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
                                      child: GestureDetector(
                                          onTap: () {
                                            _hideSearchOverlay();
                                            _dismissLocationCard();
                                          },
                                          behavior: HitTestBehavior.translucent,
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
                                                    MapController
                                                        .placeNameZoomThreshold) {
                                                  _preGeneratePlaceNameIcons();
                                                } else if (position.zoom >=
                                                    MapController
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
                                                      15,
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
                                                  _isMapReady = true;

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
                                              myLocationButtonEnabled: true,
                                              zoomControlsEnabled: false,
                                              buildingsEnabled: false,
                                              mapToolbarEnabled: false,
                                              scrollGesturesEnabled: true,
                                              zoomGesturesEnabled: true,
                                            );
                                          }))),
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
                                                              '/home/location/${controller.selectedLocation!.slug}?place_id=${controller.selectedLocation!.googlePlacesId}');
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
              onShowResults: (locationId) {
                // _autoSelectLocationWithId(locationId);
              },
            ),
          // )
          // ]);
        ]));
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
              focusNode: _searchFocusNode,
              controller: controller.searchController.value,
              onChanged: (value) async {
                _showSearchOverlay();
                if (value.isNotEmpty) {
                  controller.showMap.value = false;
                  await controller.searchLocation(value,
                      latitude: controller.currentLatitude.value,
                      longitude: controller.currentLongitude.value);
                } else {
                  controller.mapLocations.clear();
                }
              },
              onTap: _showSearchOverlay,
              onSubmitted: (value) {
                controller.searchLocation(value,
                    latitude: controller.currentLatitude.value,
                    longitude: controller.currentLongitude.value);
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
                // suffixText:
                suffixIcon: Obx(() => !controller.showMap.value ||
                        controller.searchController.value.text.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          controller.searchController.value.clear();
                          controller.fetchMapLocations("",
                              categoryId: "",
                              mood: controller.selectedMood.value);

                          controller.mapSearchLocations.clear();
                          controller.selectedLocation = null;
                          _hideSearchOverlay();
                        },
                        child: const Icon(
                          Icons.close,
                          color: ColorConsts.kBodyTextColor,
                        ),
                      )
                    : SizedBox()),

                // '${controller.mapLocations.length} locations',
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

              final hasSearchText =
                  controller.searchController.value.text.isNotEmpty;
              final hasResults = controller.mapSearchLocations.isNotEmpty;
              final shouldShowPanel =
                  _showSearchResults || !controller.showMap.value;

              if (!shouldShowPanel) {
                return const SizedBox();
              }

              final children = <Widget>[];

              children.add(
                InkWell(
                  onTap: () async {
                    final currentLocation1 =
                        await controller.getCurrentLocation();
                    if (currentLocation1 != null) {
                      controller.searchController.value.clear();
                      controller.mapSearchLocations.clear();
                      controller.selectedLocation = null;
                      FocusManager.instance.primaryFocus?.unfocus();
                      final LatLng newPosition = LatLng(
                          currentLocation1.latitude,
                          currentLocation1.longitude);

                      setState(() {
                        currentLocation = newPosition;
                      });
                      await controller.fetchMapLocations("",
                          categoryId: controller.selectedCategoryId.value,
                          mood: controller.selectedMood.value.isNotEmpty
                              ? controller.selectedMood.value
                              : null,
                          demographic:
                              controller.selectedDemographic.value.isNotEmpty
                                  ? controller.selectedDemographic.value
                                  : null,
                          type: controller.selectedType.value.isNotEmpty
                              ? controller.selectedType.value
                              : null,
                          budget: controller.selectedBudget.value.isNotEmpty
                              ? controller.selectedBudget.value
                              : null,
                          time: controller.selectedTime.value.isNotEmpty
                              ? controller.selectedTime.value
                              : null,
                          timeOfTheDay:
                              controller.selectedTimeOfTheDay.value.isNotEmpty
                                  ? controller.selectedTimeOfTheDay.value
                                  : null,
                          latitude: currentLocation1.latitude,
                          longitude: currentLocation1.longitude);
                      controller.showMap.value = true;
                      if (_mapController != null) {
                        await _mapController!.animateCamera(
                          CameraUpdate.newLatLngZoom(newPosition, 15),
                        );
                      }
                    }

                    _hideSearchOverlay();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: ColorConsts.kBackgroundColor,
                      border: Border(
                        bottom: BorderSide(
                          color:
                              ColorConsts.kBodyTextColor.withValues(alpha: 0.1),
                          width: 1,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Icon(
                          Icons.my_location,
                          color: ColorConsts.blueColor,
                          size: 18,
                        ),
                        const SizedBox(width: 7),
                        Obx(() => controller.isGettingCurrentLocation.value
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: ColorConsts.blueColor,
                                ),
                              )
                            : Container(
                                width: MediaQuery.of(context).size.width * 0.8,
                                child: const Text(
                                  'Use my current location',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                              )),
                      ],
                    ),
                  ),
                ),
              );

              if (hasResults) {
                children.add(
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding:
                        const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                    itemCount: controller.mapSearchLocations.length > 6
                        ? 6
                        : controller.mapSearchLocations.length,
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
                            if (mounted) {
                              setState(() {
                                controller.selectedLocation = location;
                              });
                            }
                            FocusManager.instance.primaryFocus?.unfocus();
                            _hideSearchOverlay();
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
                                  width:
                                      MediaQuery.of(context).size.width * 0.8,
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
                  ),
                );
              } else if (hasSearchText) {
                children.add(
                  Container(
                    height: 100,
                    alignment: Alignment.center,
                    child: const Text('No locations found'),
                  ),
                );
              }

              return Column(children: children);
            }),
          ],
        ));
  }
}
