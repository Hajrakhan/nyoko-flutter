import 'dart:convert';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/Utils/functions/encryption.dart';
import 'package:qap/Utils/widgets/map-theme.dart';
import 'package:qap/backend/itinerary-services.dart';
import 'package:qap/models/itineraries.dart';
import 'package:qap/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:qap/screens/itinaries/controller/itinerary-controller.dart';
import 'package:qap/screens/map-screens/widgets/location_card.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:qap/not-used-screen/homescreen/models/mapLocation.dart';
import 'package:qap/backend/analytics.dart';

class ViewItinerary extends StatefulWidget {
  final int itineraryId;

  const ViewItinerary({
    super.key,
    required this.itineraryId,
  });

  @override
  State<ViewItinerary> createState() => _ViewItineraryState();
}

class _ViewItineraryState extends State<ViewItinerary> {
  bool isLoading = true;
  Itinerary? itinerary;
  String viewMode = 'list'; // 'list' or 'map'
  bool isPreferencesExpanded = false;
  ExploreLocation? selectedLocation;
  AuthController authController = Get.find<AuthController>();

  // Map controller
  GoogleMapController? _mapController;
  final Map<String, BitmapDescriptor> _placeNameIconCache = {};
  BitmapDescriptor? _defaultMarkerIcon;

  @override
  void initState() {
    super.initState();
    Analytics.trackPageView('/view-itinerary', 'View Itinerary');
    Analytics.trackCustomEvent('itinerary_view', 'other', metadata: {
      'itinerary_id': widget.itineraryId,
    });
    _fetchItinerary();
    _loadDefaultMarker();
  }

  Future<void> _loadDefaultMarker() async {
    final icon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(48, 48)),
      'assets/icons/camera_marker.png',
    );
    setState(() {
      _defaultMarkerIcon = icon;
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _fetchItinerary() async {
    try {
      setState(() => isLoading = true);

      final response =
          await ItineraryServices.getItineraryById(widget.itineraryId);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          itinerary = Itinerary.fromJson(data['itinerary']);
          // Set first location as selected for map view
          if (itinerary?.locations.isNotEmpty == true) {
            selectedLocation = itinerary!.locations.first.location;
          }
        });
      } else {
        showSnackBar("Failed to load itinerary", false, context);
      }
    } catch (e) {
      showSnackBar("Error loading itinerary: $e", false, context);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _handleDeleteItinerary() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          "Delete Itinerary",
          style: AppStyles.bodyBold(color: Colors.white),
        ),
        content: Text(
          "Are you sure you want to delete this itinerary? This action cannot be undone.",
          style: AppStyles.body(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Analytics.trackCustomEvent('itinerary_delete_cancel', 'other', metadata: {
                'itinerary_id': widget.itineraryId,
              });
              Navigator.of(context).pop();
            },
            child: Text(
              "Cancel",
              style: AppStyles.body(color: Colors.grey[400]!),
            ),
          ),
          TextButton(
            onPressed: () async {
              Analytics.trackCustomEvent('itinerary_delete_confirm', 'other', metadata: {
                'itinerary_id': widget.itineraryId,
                'itinerary_name': itinerary?.name,
              });
              EasyLoading.show(status: "Deleting itinerary...");
              // int status = 200;
              int status = await deleteItinerary(widget.itineraryId);
              if (status == 200) {
                Analytics.trackCustomEvent('itinerary_delete_success', 'other', metadata: {
                  'itinerary_id': widget.itineraryId,
                });
                // showSnackBar("Itinerary deleted successfully", true, context);
                EasyLoading.dismiss();
                EasyLoading.showSuccess("Deleted");

                Future.delayed(Duration(seconds: 2), () {
                  Navigator.of(context).pop();
                  GoRouter.of(context).replace(
                      '/${AppRoutes.myItinerariesScreen}/?${DateTime.now().millisecondsSinceEpoch}');
                });
              } else {
                Analytics.trackCustomEvent('itinerary_delete_failure', 'other', metadata: {
                  'itinerary_id': widget.itineraryId,
                  'status_code': status,
                });
                EasyLoading.dismiss();

                EasyLoading.showError("Failed to delete itinerary");
              }
              ItineraryController itineraryController = Get.find();
              itineraryController.fetchItineraries();
            },
            child: Text(
              "Delete",
              style: AppStyles.bodyBold(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<int> deleteItinerary(int itineraryId) async {
    try {
      final response = await ItineraryServices.deleteItinerary(
        itineraryId: itineraryId,
      );
      return response.statusCode ?? 0;
    } catch (e) {
      return 0;
    } finally {
      EasyLoading.dismiss();
    }
  }

  void _navigateToEdit(context) {
    Analytics.trackCustomEvent('itinerary_edit_button_click', 'navigation', metadata: {
      'itinerary_id': widget.itineraryId,
      'itinerary_name': itinerary?.name,
    });
    final currentPath = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .fullPath
        .replaceFirst(':id', encodeBookingId(widget.itineraryId.toString()));
    GoRouter.of(context).go(
        '/${AppRoutes.myItinerariesScreen}/${AppRoutes.editItineraryScreen}/${widget.itineraryId}/');
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              const SizedBox(height: 16),
              Text(
                "Loading itinerary...",
                style: AppStyles.body(color: ColorConsts.kBodyTextColor),
              ),
            ],
          ),
        ),
      );
    }

    if (itinerary == null) {
      return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Itinerary not found",
                style: AppStyles.h20Bold(color: Colors.white),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConsts.blueColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Go Back"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: ColorConsts.kBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding:
                  const EdgeInsets.all(AlignmentConstants.horizontalPadding),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Analytics.trackCustomEvent('itinerary_back_button', 'navigation', metadata: {
                        'itinerary_id': widget.itineraryId,
                      });
                      context.pop();
                    },
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Itinerary: ${itinerary!.name}",
                      style: AppStyles.h20Bold(color: Colors.white),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Analytics.trackCustomEvent('itinerary_delete_button_click', 'other', metadata: {
                        'itinerary_id': widget.itineraryId,
                        'itinerary_name': itinerary?.name,
                      });
                      _handleDeleteItinerary();
                    },
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            // View Toggle
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AlignmentConstants.horizontalPadding),
              child: Container(
                decoration: BoxDecoration(
                  color: ColorConsts.kCardsColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Analytics.trackCustomEvent('itinerary_view_mode_toggle', 'other', metadata: {
                            'itinerary_id': widget.itineraryId,
                            'view_mode': 'list',
                          });
                          setState(() => viewMode = 'list');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            color: viewMode == 'list'
                                ? Colors.transparent
                                : Colors.transparent,
                            border: viewMode == 'list'
                                ? Border(
                                    bottom: BorderSide(
                                        color: Colors.white, width: 2))
                                : null,
                          ),
                          child: Text(
                            "List View",
                            style: AppStyles.bodyBold(
                              color: viewMode == 'list'
                                  ? Colors.white
                                  : ColorConsts.kBodyTextColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Analytics.trackCustomEvent('itinerary_view_mode_toggle', 'other', metadata: {
                            'itinerary_id': widget.itineraryId,
                            'view_mode': 'map',
                          });
                          setState(() => viewMode = 'map');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            color: viewMode == 'map'
                                ? Colors.transparent
                                : Colors.transparent,
                            border: viewMode == 'map'
                                ? Border(
                                    bottom: BorderSide(
                                        color: Colors.white, width: 2))
                                : null,
                          ),
                          child: Text(
                            "Map View",
                            style: AppStyles.bodyBold(
                              color: viewMode == 'map'
                                  ? Colors.white
                                  : ColorConsts.kBodyTextColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AlignmentConstants.horizontalPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // My Preferences Section
                    _buildPreferencesSection(),

                    const SizedBox(height: 24),

                    // My Itinerary Section
                    _buildItinerarySection(),
                  ],
                ),
              ),
            ),

            // Edit Button
            Container(
              padding:
                  const EdgeInsets.all(AlignmentConstants.horizontalPadding),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _navigateToEdit(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConsts.blueColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Edit Itinerary",
                    style: AppStyles.bodyBold(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            Analytics.trackCustomEvent('itinerary_preferences_toggle', 'other', metadata: {
              'itinerary_id': widget.itineraryId,
              'is_expanded': !isPreferencesExpanded,
            });
            setState(() => isPreferencesExpanded = !isPreferencesExpanded);
          },
          child: Row(
            children: [
              Text(
                "My preferences",
                style: AppStyles.h20Bold(color: Colors.white),
              ),
              const Spacer(),
              Icon(
                isPreferencesExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: ColorConsts.kBodyTextColor,
                size: 24,
              ),
            ],
          ),
        ),
        if (isPreferencesExpanded) ...[
          const SizedBox(height: 16),
          _buildFilterButtons(),
        ],
      ],
    );
  }

  Widget _buildFilterButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: _buildFilterButton(Icons.access_time,
                    "${itinerary!.duration} ${itinerary!.duration == 1 ? "Hour" : "Hours"}")),
            const SizedBox(width: 10),
            Expanded(
                child: _buildFilterButton(
                    Icons.attach_money, itinerary!.budget.toString())),
            const SizedBox(width: 10),
            Expanded(
                child: _buildFilterButton(Icons.people, itinerary!.withWho)),
            const SizedBox(width: 10),
            Expanded(
                child: _buildFilterButton(
                    getMoodIcon(itinerary!.action), itinerary!.action)),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterButton(IconData icon, String text,
      {bool fullWidth = false}) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: ColorConsts.kBodyTextColor, size: 20),
          const SizedBox(height: 8),
          Text(
            text,
            style: AppStyles.body(color: ColorConsts.kBodyTextColor),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildItinerarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "My itinerary",
          style: AppStyles.h20Bold(color: Colors.white),
        ),
        const SizedBox(height: 16),
        if (viewMode == 'list') _buildListView() else _buildMapView(),
      ],
    );
  }

  Widget _buildListView() {
    if (itinerary?.locations.isEmpty == true) {
      return Center(
        child: Column(
          children: [
            Icon(
              Icons.location_off,
              color: Colors.grey[400],
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              "No locations added to this itinerary yet",
              style: AppStyles.body(color: Colors.grey[400]!),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itinerary!.locations.length,
      itemBuilder: (context, index) {
        final location = itinerary!.locations[index];
        return LocationCard(
            location: location.location,
            onTap: () {
              Analytics.trackCustomEvent('itinerary_location_tap', 'navigation', metadata: {
                'itinerary_id': widget.itineraryId,
                'location_id': location.location.id,
                'location_name': location.location.name,
                'location_index': index,
                'view_mode': 'list',
              });
              final currentPath = GoRouter.of(context)
                  .routerDelegate
                  .currentConfiguration
                  .fullPath
                  .replaceFirst(
                      ':id', encodeBookingId(itinerary!.id.toString()));
              GoRouter.of(context).push('/location/${location.location.slug}');
            });
      },
    );
  }

  Widget _buildMapView() {
    if (itinerary?.locations.isEmpty == true) {
      return Container(
        height: 400,
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[700]!),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_off,
                color: Colors.grey[400],
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                "No locations added to this itinerary yet",
                style: AppStyles.body(color: Colors.grey[400]!),
              ),
            ],
          ),
        ),
      );
    }

    final locations = itinerary!.locations.map((il) => il.location).toList();

    // Calculate initial camera position
    final initialPosition = _calculateInitialCameraPosition(locations);

    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[700]!),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: GoogleMap(
          mapType: MapType.normal,
          initialCameraPosition: initialPosition,
          markers: _buildMarkers(locations),
          onMapCreated: (GoogleMapController controller) async {
            _mapController = controller;
            await controller.setMapStyle(darkMapStyle);

            // Fit bounds to show all markers
            if (locations.length > 1) {
              _fitBounds(locations);
            }
          },
          myLocationEnabled: false,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          buildingsEnabled: false,
          mapToolbarEnabled: false,
        ),
      ),
    );
  }

  CameraPosition _calculateInitialCameraPosition(
      List<ExploreLocation> locations) {
    if (locations.isEmpty) {
      return const CameraPosition(
        target: LatLng(25.281997503328135, 51.5314921608459), // Doha default
        zoom: 12,
      );
    }

    if (locations.length == 1) {
      return CameraPosition(
        target: LatLng(locations.first.latitude, locations.first.longitude),
        zoom: 14,
      );
    }

    // Calculate center point
    double minLat = locations.first.latitude;
    double maxLat = locations.first.latitude;
    double minLng = locations.first.longitude;
    double maxLng = locations.first.longitude;

    for (var location in locations) {
      minLat = minLat < location.latitude ? minLat : location.latitude;
      maxLat = maxLat > location.latitude ? maxLat : location.latitude;
      minLng = minLng < location.longitude ? minLng : location.longitude;
      maxLng = maxLng > location.longitude ? maxLng : location.longitude;
    }

    final centerLat = (minLat + maxLat) / 2;
    final centerLng = (minLng + maxLng) / 2;

    return CameraPosition(
      target: LatLng(centerLat, centerLng),
      zoom: 12,
    );
  }

  void _fitBounds(List<ExploreLocation> locations) {
    if (_mapController == null || locations.isEmpty) return;

    double minLat = locations.first.latitude;
    double maxLat = locations.first.latitude;
    double minLng = locations.first.longitude;
    double maxLng = locations.first.longitude;

    for (var location in locations) {
      minLat = minLat < location.latitude ? minLat : location.latitude;
      maxLat = maxLat > location.latitude ? maxLat : location.latitude;
      minLng = minLng < location.longitude ? minLng : location.longitude;
      maxLng = maxLng > location.longitude ? maxLng : location.longitude;
    }

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(minLat, minLng),
            northeast: LatLng(maxLat, maxLng),
          ),
          50),
    );
  }

  Set<Marker> _buildMarkers(List<ExploreLocation> locations) {
    if (_defaultMarkerIcon == null) return {};

    Set<Marker> markers = locations.asMap().entries.map((entry) {
      final location = entry.value;
      final index = entry.key;

      return Marker(
        markerId: MarkerId('itinerary_marker_${location.id}_$index'),
        position: LatLng(location.latitude, location.longitude),
        icon: _getPlaceNameIcon(location),
        infoWindow: InfoWindow(
          title: location.name,
          snippet: location.address ?? '',
        ),
        onTap: () {
          Analytics.trackCustomEvent('itinerary_map_marker_tap', 'other', metadata: {
            'itinerary_id': widget.itineraryId,
            'location_id': location.id,
            'location_name': location.name,
            'view_mode': 'map',
          });
          setState(() {
            selectedLocation = location;
          });
        },
      );
    }).toSet();

    return markers;
  }

  BitmapDescriptor _getPlaceNameIcon(ExploreLocation location) {
    final placeName = location.name ?? '';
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
      }).catchError((e) {
        print('Error loading place name icon: $e');
      });
    }

    return _placeNameIconCache[cacheKey] ?? _defaultMarkerIcon!;
  }

  Future<BitmapDescriptor> _buildPlaceNameIcon(ExploreLocation location) async {
    try {
      final placeName = location.name ?? '';
      final categoryIcon = location.category?.icon;

      // If place name is empty, return default marker
      if (placeName.isEmpty) {
        return _defaultMarkerIcon ?? BitmapDescriptor.defaultMarker;
      }

      final cacheKey =
          categoryIcon != null ? '${placeName}_${categoryIcon}' : placeName;
      if (_placeNameIconCache.containsKey(cacheKey)) {
        return _placeNameIconCache[cacheKey]!;
      }

      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);

      // Ensure transparent base (optional, but safe)
      final Paint clearPaint = Paint()..blendMode = BlendMode.clear;
      canvas.drawPaint(clearPaint);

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

      // Sizes and padding
      const double iconSize = 80.0;
      const double iconPadding = 10.0;
      const double verticalPadding = 8.0;
      const double horizontalPadding = 8.0;

      // Text painter (larger and bold)
      final TextPainter textPainter = TextPainter(
        text: TextSpan(
          text: placeName,
          style: const TextStyle(
            color: Colors
                .black, // white text can disappear on light map backgrounds
            fontSize: 38, // slightly bigger for visibility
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
      final double iconHeight =
          iconSize > textHeight ? iconSize : textHeight + (verticalPadding * 2);

      // Validate dimensions before creating image
      final int imageWidth = iconWidth.toInt();
      final int imageHeight = iconHeight.toInt();

      if (imageWidth <= 0 ||
          imageHeight <= 0 ||
          imageWidth > 4096 ||
          imageHeight > 4096) {
        print('Invalid image dimensions: ${imageWidth}x${imageHeight}');
        categoryImage?.dispose();
        return _defaultMarkerIcon ?? BitmapDescriptor.defaultMarker;
      }

      // Draw category icon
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

      // Draw place name text beside icon
      final double textX = categoryImage != null
          ? horizontalPadding + iconSize + iconPadding
          : horizontalPadding;
      final double textY = (iconHeight - textHeight) / 2;
      textPainter.paint(canvas, Offset(textX, textY));

      // Convert to Bitmap
      final ui.Image img = await recorder.endRecording().toImage(
            imageWidth,
            imageHeight,
          );
      final ByteData? data =
          await img.toByteData(format: ui.ImageByteFormat.png);

      if (data == null) {
        print('Failed to convert image to byte data');
        img.dispose();
        categoryImage?.dispose();
        return _defaultMarkerIcon ?? BitmapDescriptor.defaultMarker;
      }

      final BitmapDescriptor bitmap =
          BitmapDescriptor.fromBytes(data.buffer.asUint8List());

      img.dispose();
      categoryImage?.dispose();
      _placeNameIconCache[cacheKey] = bitmap;

      return bitmap;
    } catch (e, stackTrace) {
      print('Error building place name icon: $e');
      print('Stack trace: $stackTrace');
      return _defaultMarkerIcon ?? BitmapDescriptor.defaultMarker;
    }
  }

  IconData getMoodIcon(String mood) {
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
}
