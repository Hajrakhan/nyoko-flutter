// ignore_for_file: file_names

import 'dart:async';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/widgets/map-theme.dart';
import 'package:nyoko/backend/search.dart';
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
    zoom: 9, // Start zoomed out to show heatmap
  );

  BitmapDescriptor? _cameraIcon;
  // Cache for cluster icons keyed by bucket name
  final Map<String, BitmapDescriptor> _clusterIconCache = {};
  // Cache for place name icons
  final Map<String, BitmapDescriptor> _placeNameIconCache = {};
  // Cache for category icons
  final Map<String, BitmapDescriptor> _categoryIconCache = {};
  // Track icons currently being loaded to prevent duplicates
  final Set<String> _loadingCategoryIcons = {};

  final MapController controller = Get.put(MapController());
  LatLng? currentLocation = null;

  final List<String> moodOptions = [
    'Relaxation',
    'Adventure',
    'Family',
    'Sightseeing',
    'Exploring',
    'Date'
  ];

  final List<String> demographicOptions = [
    'Little Children',
    'Older Kids',
    'Teens',
    'Adults',
  ];
  final List<String> typeOptions = [
    'Arcade',
    'Beach',
    'Restaurant',
    'Mall',
  ];
  final List<String> budgetOptions = [
    'Low',
    'Medium',
    'High',
  ];
  final List<String> timeOptions = [
    'Quick',
    'Half Day',
    'Full Day',
  ];
  final List<String> timeOftheDayOptions = [
    'Morning',
    'Afternoon',
    'Evening',
    'Night',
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
            // _autoSelectLocationWithId(38);
          }
        });
        // Pre-generate category icons for new locations
        _preGenerateCategoryIcons();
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
    await _prepareClusterIcons();
    await _prepareCategoryIcons();
  }

  Future<void> _prepareClusterIcons() async {
    // Pre-generate common cluster icons (small/medium/large)
    _clusterIconCache['s'] = await _createClusterIcon(
        size: 39, color: Colors.green, textColor: Colors.black);
    _clusterIconCache['m'] = await _createClusterIcon(
        size: 56, color: Colors.orange, textColor: Colors.black);
    _clusterIconCache['l'] = await _createClusterIcon(
        size: 76, color: Colors.red, textColor: Colors.white);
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

  Future<BitmapDescriptor> _createClusterIcon(
      {required double size,
      required Color color,
      required Color textColor,
      int? count}) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final double radius = size / 2;

    // Outer glow circle
    final Paint glowPaint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(radius, radius), radius, glowPaint);

    // Solid circle
    final Paint circlePaint = Paint()..color = color;
    canvas.drawCircle(Offset(radius, radius), radius * 0.82, circlePaint);

    // Count text
    if (count != null && count > 0) {
      final TextPainter textPainter = TextPainter(
        text: TextSpan(
          text: count.toString(),
          style: TextStyle(
            color: textColor,
            fontSize: size * 0.38,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final Offset textOffset = Offset(
        radius - textPainter.width / 2,
        radius - textPainter.height / 2,
      );
      textPainter.paint(canvas, textOffset);
    }

    final ui.Image img =
        await recorder.endRecording().toImage(size.toInt(), size.toInt());
    final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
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

  Set<Marker> _buildMarkers(List<ExploreLocation> locations) {
    if (_cameraIcon == null) return {};

    // If showing heatmap, return empty markers
    if (controller.showHeatmap.value) return {};

    // Build individual markers
    Set<Marker> markers = locations.asMap().entries.map((entry) {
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

    return _placeNameIconCache[cacheKey] ?? _cameraIcon!;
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
    return _cameraIcon!;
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

  // Pre-generate place name icons for all locations
  void _preGeneratePlaceNameIcons() {
    for (final location in controller.mapLocations) {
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
      return _cameraIcon!;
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

    // 🔸 Match category icon size
    const double iconSize = 80.0;
    const double iconPadding = 10.0;
    const double verticalPadding = 8.0;
    const double horizontalPadding = 8.0;

    // Text painter — increased font size for better visibility
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: placeName,
        style: const TextStyle(
          color: Colors.white, // text visible without dark background
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final double textWidth = textPainter.width;
    final double textHeight = textPainter.height;

    final double totalIconWidth =
        categoryImage != null ? iconSize + iconPadding : 0;
    final double contentWidth = totalIconWidth + textWidth;
    final double iconWidth = contentWidth + (horizontalPadding * 2);
    final double iconHeight = max(iconSize, textHeight) + (verticalPadding * 2);

    // Draw category icon if available
    if (categoryImage != null) {
      final double iconX = horizontalPadding;
      final double iconY = (iconHeight - iconSize) / 2;
      canvas.drawImageRect(
        categoryImage,
        Rect.fromLTWH(
          0,
          0,
          categoryImage.width.toDouble(),
          categoryImage.height.toDouble(),
        ),
        Rect.fromLTWH(iconX, iconY, iconSize, iconSize),
        Paint(),
      );
    }

    // Draw text (beside icon)
    final double textX = categoryImage != null
        ? horizontalPadding + iconSize + iconPadding
        : horizontalPadding;
    final double textY = (iconHeight - textHeight) / 2;
    textPainter.paint(canvas, Offset(textX, textY));

    // Convert to Bitmap
    final ui.Image img = await recorder.endRecording().toImage(
          iconWidth.toInt(),
          iconHeight.toInt(),
        );
    final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
    final BitmapDescriptor bitmap =
        BitmapDescriptor.fromBytes(data!.buffer.asUint8List());

    categoryImage?.dispose();

    _placeNameIconCache[cacheKey] = bitmap;
    return bitmap;
  }

  // Build heatmap circles with varying sizes and intensities
  Set<Circle> _buildHeatmapCircles(List<ExploreLocation> locations) {
    if (!controller.showHeatmap.value) return {};

    // Get current zoom level for dynamic scaling
    final double zoom = controller.currentZoom.value;

    // Base zoom for reference (zoom 12 feels natural city-level)
    const double baseZoom = 12.0;

    // Calculate zoom scale factor
    // When zoomed out (zoom < baseZoom), circles are smaller
    // When zoomed in (zoom > baseZoom), circles are larger
    final double zoomScale = pow(2, zoom - baseZoom).toDouble();

    Set<Circle> circles = {};

    for (HeatmapPoint point in controller.heatmapPoints) {
      // Calculate color based on intensity (green -> yellow -> red)
      Color heatmapColor = _getHeatmapColor(point.intensity);

      // Scale radius based on zoom level
      // Multiply by zoomScale: higher zoom = larger circles, lower zoom = smaller circles
      // When zoomed in (zoom > baseZoom), zoomScale > 1, so circles expand
      // When zoomed out (zoom < baseZoom), zoomScale < 1, so circles shrink
      double basePointRadius = point.radius * zoomScale;

      // Create more overlapping circles for Snapchat-like gradient effect
      for (int i = 0; i < 6; i++) {
        double circleRadius = basePointRadius * (0.1 + i * 0.15);

        // Optional: Adjust opacity based on zoom for smoother transitions
        // Fade out slightly when zoomed very far out
        double zoomAlphaFactor = (zoom / 20.0).clamp(0.5, 1.0);

        double circleAlpha =
            (0.4 + point.intensity * 0.5) * (1.0 - i * 0.15) * zoomAlphaFactor;

        circles.add(Circle(
          circleId: CircleId(
              'heatmap_${point.center.latitude}_${point.center.longitude}_$i'),
          center: point.center,
          radius: circleRadius,
          fillColor: heatmapColor.withValues(alpha: circleAlpha),
          strokeColor: Colors.transparent,
          strokeWidth: 0,
        ));
      }
    }

    return circles;
  }

  // Get heatmap color based on intensity (Qatar heatmap palette)
  Color _getHeatmapColor(double intensity) {
    // Green (low) -> Yellow (mid) -> Red (high)
    if (intensity < 0.33) {
      return Color.lerp(Color(0xff70C4BC), Colors.yellow, intensity * 2)!;
    } else if (intensity < 0.66) {
      return Color.lerp(Colors.yellow, Colors.green, (intensity - 0.5) * 2)!;
    } else {
      return Color.lerp(Colors.yellow, Colors.red, (intensity - 0.5) * 2)!;
    }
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
                              controller.selectedMood.value.isNotEmpty ||
                              controller.selectedDemographic.value.isNotEmpty ||
                              controller.selectedType.value.isNotEmpty ||
                              controller.selectedBudget.value.isNotEmpty ||
                              controller.selectedTime.value.isNotEmpty ||
                              controller.selectedTimeOfTheDay.value.isNotEmpty)
                      ? Container(
                          height: 30,
                          margin: const EdgeInsets.only(top: 16, bottom: 8),
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 0),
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
                                        mood: controller.selectedMood.value,
                                        demographic: controller
                                            .selectedDemographic.value,
                                        type: controller.selectedType.value,
                                        budget: controller.selectedBudget.value,
                                        time: controller.selectedTime.value,
                                        timeOfTheDay: controller
                                            .selectedTimeOfTheDay.value);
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
                                        mood: "",
                                        demographic: controller
                                            .selectedDemographic.value,
                                        type: controller.selectedType.value,
                                        budget: controller.selectedBudget.value,
                                        time: controller.selectedTime.value,
                                        timeOfTheDay: controller
                                            .selectedTimeOfTheDay.value);
                                  },
                                ),
                              if (controller
                                  .selectedDemographic.value.isNotEmpty)
                                _buildFilterTag(
                                  label: controller.selectedDemographic.value,
                                  onRemove: () {
                                    controller.selectedDemographic.value = "";
                                    controller.fetchMapLocations("",
                                        categoryId:
                                            controller.selectedCategoryId.value,
                                        mood: controller.selectedMood.value,
                                        demographic: "",
                                        type: controller.selectedType.value,
                                        budget: controller.selectedBudget.value,
                                        time: controller.selectedTime.value,
                                        timeOfTheDay: controller
                                            .selectedTimeOfTheDay.value);
                                  },
                                ),
                              if (controller.selectedType.value.isNotEmpty)
                                _buildFilterTag(
                                  label: controller.selectedType.value,
                                  onRemove: () {
                                    controller.selectedType.value = "";
                                    controller.fetchMapLocations("",
                                        categoryId:
                                            controller.selectedCategoryId.value,
                                        mood: controller.selectedMood.value,
                                        demographic: controller
                                            .selectedDemographic.value,
                                        type: "",
                                        budget: controller.selectedBudget.value,
                                        time: controller.selectedTime.value,
                                        timeOfTheDay: controller
                                            .selectedTimeOfTheDay.value);
                                  },
                                ),
                              if (controller.selectedBudget.value.isNotEmpty)
                                _buildFilterTag(
                                  label: controller.selectedBudget.value,
                                  onRemove: () {
                                    controller.selectedBudget.value = "";
                                    controller.fetchMapLocations("",
                                        categoryId:
                                            controller.selectedCategoryId.value,
                                        mood: controller.selectedMood.value,
                                        demographic: controller
                                            .selectedDemographic.value,
                                        type: controller.selectedType.value,
                                        budget: "",
                                        time: controller.selectedTime.value,
                                        timeOfTheDay: controller
                                            .selectedTimeOfTheDay.value);
                                  },
                                ),
                              if (controller.selectedTime.value.isNotEmpty)
                                _buildFilterTag(
                                  label: controller.selectedTime.value,
                                  onRemove: () {
                                    controller.selectedTime.value = "";
                                    controller.fetchMapLocations("",
                                        categoryId:
                                            controller.selectedCategoryId.value,
                                        mood: controller.selectedMood.value,
                                        demographic: controller
                                            .selectedDemographic.value,
                                        type: controller.selectedType.value,
                                        budget: controller.selectedBudget.value,
                                        time: "",
                                        timeOfTheDay: controller
                                            .selectedTimeOfTheDay.value);
                                  },
                                ),
                              if (controller
                                  .selectedTimeOfTheDay.value.isNotEmpty)
                                _buildFilterTag(
                                  label: controller.selectedTimeOfTheDay.value,
                                  onRemove: () {
                                    controller.selectedTimeOfTheDay.value = "";
                                    controller.fetchMapLocations("",
                                        categoryId:
                                            controller.selectedCategoryId.value,
                                        mood: controller.selectedMood.value,
                                        demographic: controller
                                            .selectedDemographic.value,
                                        type: controller.selectedType.value,
                                        budget: controller.selectedBudget.value,
                                        time: controller.selectedTime.value,
                                        timeOfTheDay: "");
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
                                    onTap: _dismissLocationCard,
                                    behavior: HitTestBehavior.translucent,
                                    child: Obx(() {
                                      // Access zoom to ensure Obx rebuilds when zoom changes
                                      final _ = controller.currentZoom.value;
                                      return GoogleMap(
                                        mapType: MapType.normal,
                                        initialCameraPosition:
                                            _initialCameraPosition,
                                        // Qatar-only bounds

                                        minMaxZoomPreference:
                                            const MinMaxZoomPreference(7, 20),
                                        markers: _buildMarkers(
                                            controller.mapLocations),
                                        circles: _buildHeatmapCircles(
                                            controller.mapLocations),
                                        onCameraMove:
                                            (CameraPosition position) {
                                          controller
                                              .updateZoomLevel(position.zoom);
                                          controller.updateMapCenter(
                                              position.target.latitude,
                                              position.target.longitude);

                                          // Pre-generate place name icons when zooming to 18+
                                          print(position.zoom);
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
                                        onMapCreated: (controllerMap) async {
                                          await controllerMap
                                              .setMapStyle(darkMapStyle);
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
                                            controllerMap.animateCamera(
                                              CameraUpdate.newLatLngZoom(
                                                LatLng(
                                                    controller.selectedLocation!
                                                        .latitude,
                                                    controller.selectedLocation!
                                                        .longitude),
                                                15,
                                              ),
                                            );
                                          }

                                          if (!_isMapCreated &&
                                              !_controller.isCompleted) {
                                            _isMapCreated = true;
                                            _mapController = controllerMap;
                                            _controller.complete(controllerMap);
                                            _isMapReady = true;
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
                                    }),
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
                  controller.searchLocation(value,
                      latitude: controller.currentLatitude.value,
                      longitude: controller.currentLongitude.value);
                } else {
                  controller.mapLocations.clear();
                }
              },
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
                suffixIcon:
                    Obx(() => controller.searchController.value.text.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              controller.searchController.value.clear();
                              controller.fetchMapLocations("",
                                  categoryId: "",
                                  mood: controller.selectedMood.value);
                              controller.mapSearchLocations.clear();
                              controller.selectedLocation = null;
                              controller.showMap.value = true;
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

              // Show "Use my current location" option when search field has text or when there are results
              final hasSearchText =
                  controller.searchController.value.text.isNotEmpty;
              final hasResults = controller.mapSearchLocations.isNotEmpty;

              if (!hasSearchText && !hasResults) {
                return SizedBox();
              }

              if (controller.mapSearchLocations.isEmpty &&
                  !controller.showMap.value &&
                  hasSearchText) {
                return Container(
                  height: 100,
                  child: const Center(
                    child: Text('No locations found'),
                  ),
                );
              }

              return Column(
                children: [
                  // "Use my current location" option at the top
                  if (hasSearchText || hasResults)
                    InkWell(
                      onTap: () async {
                        final currentLocation1 =
                            await controller.getCurrentLocation();
                        if (currentLocation1 != null) {
                          // Clear search and show map first
                          controller.searchController.value.clear();
                          controller.mapSearchLocations.clear();
                          controller.selectedLocation = null;
                          FocusManager.instance.primaryFocus?.unfocus();
                          controller.showMap.value = true;
                          currentLocation = LatLng(currentLocation1!.latitude,
                              currentLocation1.longitude);
                        }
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
                                    width:
                                        MediaQuery.of(context).size.width * 0.8,
                                    child: const Text(
                                      'Use my current location',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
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
                  // Regular search results
                  if (hasResults)
                    ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 0),
                      itemCount: controller.mapSearchLocations.length > 6
                          ? 6
                          : controller.mapSearchLocations.length,
                      itemBuilder: (context, index) {
                        final location = controller.mapSearchLocations[index];

                        return InkWell(
                            onTap: () async {
                              controller.searchController.value.text =
                                  location.name;
                              if (location.isGooglePlace == true) {
                                final locations = await SearchData()
                                    .getAllLocations("",
                                        googlePlaceId: location.googlePlacesId);
                                controller.mapLocations.assignAll(locations);
                              } else {
                                controller.mapLocations.value = [location];
                              }
                              controller.selectedLocation =
                                  controller.mapLocations[0];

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
                    ),
                ],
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
      margin: EdgeInsets.only(right: 6),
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
          crossAxisAlignment: CrossAxisAlignment.start,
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

                  GestureDetector(
                    onTap: () {
                      controller.selectedCategoryId.value = "";
                      controller.selectedMood.value = "";
                      controller.selectedDemographic.value = "";
                      controller.selectedType.value = "";
                      controller.selectedBudget.value = "";
                      controller.selectedTime.value = "";
                      controller.selectedTimeOfTheDay.value = "";
                      controller.fetchMapLocations("",
                          categoryId: "",
                          mood: "",
                          demographic: "",
                          type: "",
                          budget: "",
                          time: "",
                          timeOfTheDay: "");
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
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Filter Your Experience",
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        fontFamily: kFontFamily),
                  ),
                  Text(
                    "Choose what suits your mood, budget, and time.",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        fontFamily: kFontFamily),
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
                    Container(
                      padding: EdgeInsets.only(top: 6),
                      width: 50,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: ColorConsts.kTextColor,
                            width: 2,
                          ),
                        ),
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
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value);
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
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
                                    latitude: controller.currentLatitude.value,
                                    longitude:
                                        controller.currentLongitude.value,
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
                    Container(
                      padding: EdgeInsets.only(top: 6),
                      width: 40,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: ColorConsts.kTextColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // All mood option
                        Obx(() => _buildModalCategoryChip(
                              label: 'All',
                              icon: Icons.mood,
                              isSelected: controller.selectedMood.value == "",
                              onTap: () {
                                controller.selectedMood.value = "";
                                controller.fetchMapLocations("",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: "",
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value);
                              },
                            )),
                        // Mood options
                        ...moodOptions.map((mood) {
                          return Obx(() => _buildModalCategoryChip(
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
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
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
                    // demographic Section
                    Text(
                      'Demographic',
                      style: TextStyle(
                        color: ColorConsts.kTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(top: 6),
                      width: 40,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: ColorConsts.kTextColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // All mood option

                        ...demographicOptions.map((mood) {
                          return Obx(() => _buildModalCategoryChip(
                                label: mood,
                                icon: null,
                                isSelected:
                                    controller.selectedDemographic.value ==
                                        mood,
                                onTap: () async {
                                  controller.selectedDemographic.value = mood;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic: mood,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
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
                      'Type',
                      style: TextStyle(
                        color: ColorConsts.kTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(top: 6),
                      width: 40,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: ColorConsts.kTextColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // All mood option

                        ...typeOptions.map((type) {
                          return Obx(() => _buildModalCategoryChip(
                                label: type,
                                icon: null,
                                isSelected:
                                    controller.selectedType.value == type,
                                onTap: () async {
                                  controller.selectedType.value = type;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: type,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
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

                    // Budget Section
                    Text(
                      'Budget',
                      style: TextStyle(
                        color: ColorConsts.kTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(top: 6),
                      width: 40,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: ColorConsts.kTextColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // Mood options
                        ...budgetOptions.map((mood) {
                          return Obx(() => _buildModalCategoryChip(
                                label: mood,
                                icon: null,
                                isSelected:
                                    controller.selectedBudget.value == mood,
                                onTap: () async {
                                  controller.selectedBudget.value = mood;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: mood,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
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

                    // Time Section
                    Text(
                      'Time Commitment',
                      style: TextStyle(
                        color: ColorConsts.kTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(top: 6),
                      width: 40,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: ColorConsts.kTextColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // All mood option

                        ...timeOptions.map((mood) {
                          return Obx(() => _buildModalCategoryChip(
                                label: mood,
                                icon: null,
                                isSelected:
                                    controller.selectedTime.value == mood,
                                onTap: () async {
                                  controller.selectedTime.value = mood;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: mood,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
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

                    Text(
                      'Time Of The Day',
                      style: TextStyle(
                        color: ColorConsts.kTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(top: 6),
                      width: 40,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: ColorConsts.kTextColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // All mood option

                        ...timeOftheDayOptions.map((mood) {
                          return Obx(() => _buildModalCategoryChip(
                                label: mood,
                                icon: null,
                                isSelected:
                                    controller.selectedTimeOfTheDay.value ==
                                        mood,
                                onTap: () async {
                                  controller.selectedTimeOfTheDay.value = mood;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay: mood,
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
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
