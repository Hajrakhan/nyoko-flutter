import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:qap/screens/map-screens/widgets/location_card.dart';
import 'package:video_player/video_player.dart';
import 'package:localstorage/localstorage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:qap/Utils/widgets/map-theme.dart';
import 'package:qap/backend/search.dart';
import 'package:qap/backend/locations.dart';
import 'package:qap/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:qap/not-used-screen/homescreen/models/mapLocation.dart';
import 'package:qap/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:qap/screens/location/widgets/rating.dart';
import 'package:qap/screens/saved-locations/widgets/save_to_collection_sheet.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controller/location_controller.dart';
import '../../../Utils/consts/color_consts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:shimmer/shimmer.dart';
import 'package:qap/screens/location/widgets/review_section.dart';
import 'package:qap/backend/analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

class LocationDetailScreen extends StatefulWidget {
  final String slug;
  final String google_places_id;
  const LocationDetailScreen(
      {Key? key, required this.slug, required this.google_places_id})
      : super(key: key);

  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen> {
  late final LocationController controller;

  late String lastSlug;
  RxString fetchError = ''.obs;
  BitmapDescriptor? _cameraIcon;
  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();

  final PageController _pageController = PageController();
  RxBool isSaved = false.obs;
  RxBool isVisited = false.obs;
  RxBool isMarkingVisited = false.obs;
  CameraPosition _initialCameraPosition = const CameraPosition(
    target:
        LatLng(25.281997503328135, 51.5314921608459), // Custom Doha location
    zoom: 12, // Zoomed out a bit for better overview
  );
  bool _isMapCreated = false;
  bool _isDistanceLoading = false;
  String? _distanceLabel;
  String? _distanceError;

  @override
  void initState() {
    super.initState();
    controller = Get.put(LocationController(), tag: widget.slug);

    lastSlug = widget.slug;
    _fetchLocation();
    _loadCustomMarker();
  }

  @override
  void didUpdateWidget(LocationDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slug != widget.slug) {
      lastSlug = widget.slug;
      _fetchLocation();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _fetchLocation() async {
    fetchError.value = '';
    if (mounted) {
      setState(() {
        _distanceLabel = null;
        _distanceError = null;
        _isDistanceLoading = false;
      });
    }
    try {
      await controller.fetchLocationBySlug(
          widget.slug, widget.google_places_id);
      _initialCameraPosition = CameraPosition(
          target: LatLng(controller.location.value!.latitude,
              controller.location.value!.longitude),
          zoom: 16);
      isSaved.value = controller.location.value!.saved;
      isVisited.value = controller.location.value?.visited ?? false;
      if (controller.location.value != null && mounted) {
        await _calculateDistance();
      }

      // Record location view via API
      if (controller.location.value != null) {
        final isAuthenticated = Get.find<AuthController>().isLoggedIn.value;
        LocationData().recordLocationView(
          controller.location.value!.id,
          isauthenticated: isAuthenticated,
        );
      }

      // Track location view
      try {
        Analytics.trackCustomEvent('location_view', 'other', metadata: {
          'location_id': controller.location.value!.id,
          'location_name': controller.location.value!.name,
          'location_slug': widget.slug,
          'location_address': controller.location.value!.address,
          'location_latitude': controller.location.value!.latitude,
          'location_longitude': controller.location.value!.longitude,
          'is_liked': controller.location.value!.saved,
        });
      } catch (e) {
        print('Error tracking location view: $e');
      }
    } catch (e) {
      fetchError.value = 'Failed to fetch location. Please try again.';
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

  Set<Marker> _buildMarkers(ExploreLocation location) {
    if (_cameraIcon == null) return {};
    return {
      Marker(
        markerId: MarkerId('marker_${1}_${location.id}'),
        position: LatLng(location.latitude, location.longitude),
        icon: _cameraIcon!,
        infoWindow: InfoWindow(title: location.name, snippet: location.address),
      )
    };
  }

  Future<void> _calculateDistance() async {
    final location = controller.location.value;
    if (location == null || !mounted) return;
    setState(() {
      _isDistanceLoading = true;
      _distanceError = null;
      _distanceLabel = null;
    });
    try {
      final position = await _getCurrentPosition();
      if (!mounted) return;
      if (position == null) {
        setState(() {
          _isDistanceLoading = false;
          _distanceError = 'Enable location';
        });
        return;
      }
      final distanceMeters = await SearchData().getDistanceInMeters(
        originLat: position.latitude,
        originLng: position.longitude,
        destinationLat: location.latitude,
        destinationLng: location.longitude,
      );
      if (!mounted) return;
      setState(() {
        _isDistanceLoading = false;
        if (distanceMeters != null) {
          _distanceLabel = _formatDistance(distanceMeters);
        } else {
          _distanceError = 'Distance unavailable';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDistanceLoading = false;
        _distanceError = 'Distance unavailable';
      });
    }
  }

  Future<void> _markLocationVisited() async {
    if (isVisited.value || isMarkingVisited.value) return;
    if (!Get.find<AuthController>().isLoggedIn.value) {
      showSnackBar('Please sign in to mark a place as visited', false, context);
      return;
    }
    final location = controller.location.value;
    if (location == null) return;
    isMarkingVisited.value = true;
    try {
      final success = await SearchData().markLocationVisited(location.id);
      if (success) {
        isVisited.value = true;
        location.visited = true;
        showSnackBar('Location marked as visited', true, context);
      } else {
        showSnackBar('Unable to mark as visited. Try again.', false, context);
      }
    } finally {
      isMarkingVisited.value = false;
      Analytics.trackCustomEvent('location_visited_mark', 'other', metadata: {
        'location_id': controller.location.value!.id,
        'location_name': controller.location.value!.name,
        'location_slug': widget.slug,
        'is_visited': isVisited.value,
      });
    }
  }

  Widget _buildActionsDropdown() {
    return Container(
        child: Row(children: [
      InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          final location = controller.location.value;
          if (location != null) {
            Analytics.trackCustomEvent('location_share', 'share', metadata: {
              'location_id': location.id,
              'location_name': location.name,
              'location_slug': widget.slug,
            });
          }
          _handleShare();
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: const Icon(Icons.share, color: Colors.white, size: 24),
        ),
      ),
      PopupMenuButton<String>(
        padding: EdgeInsets.zero, // important
        constraints: const BoxConstraints(),
        icon: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.55),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color.fromARGB(255, 58, 51, 51).withOpacity(0.3),
            ),
          ),
          child: Icon(
            Icons.more_vert,
            color: Colors.white,
            size: 20,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: Colors.grey[900],
        onSelected: (value) {
          switch (value) {
            case 'save':
              _handleSave();
              break;
            case 'visited':
              _handleMarkVisited();
              break;
            case 'navigate':
              _handleTakeMeThere();
              break;
          }
        },
        itemBuilder: (BuildContext context) => [
          PopupMenuItem<String>(
            value: 'save',
            child: Obx(() => Row(
                  children: [
                    Icon(
                      isSaved.value ? Icons.bookmark : Icons.bookmark_border,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Text(
                      isSaved.value ? 'Saved' : 'Save to collection',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                )),
          ),
          PopupMenuItem<String>(
            value: 'visited',
            child: Obx(() => Row(
                  children: [
                    Icon(
                      isVisited.value
                          ? Icons.check_circle
                          : Icons.flag_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Text(
                      isVisited.value ? 'Visited' : 'Mark visited',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                )),
          ),
          PopupMenuItem<String>(
            value: 'navigate',
            child: Row(
              children: [
                Icon(
                  Icons.navigation,
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 12),
                Text(
                  'Take me there',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    ]));
  }

  void _handleSave() {
    controller.location.value!.saved = !controller.location.value!.saved;
    _openSaveSheet(controller.location.value!);
    isSaved.value = !isSaved.value;
    Analytics.trackCustomEvent('location_save', 'other', metadata: {
      'location_id': controller.location.value!.id,
      'location_name': controller.location.value!.name,
      'location_slug': widget.slug,
      'is_saved': isSaved.value,
    });
  }

  void _handleMarkVisited() {
    if (!isVisited.value && !isMarkingVisited.value) {
      _markLocationVisited();
    }
  }

  Future<void> _handleTakeMeThere() async {
    String googleUrl =
        'https://www.google.com/maps/search/?api=1&query=${controller.location.value!.latitude},${controller.location.value!.longitude}';
    print(googleUrl);

    // Track navigation to location
    try {
      Analytics.trackCustomEvent('location_navigation', 'other', metadata: {
        'location_id': controller.location.value!.id,
        'location_name': controller.location.value!.name,
        'location_slug': widget.slug,
        'action': 'take_me_there',
        'google_maps_url': googleUrl,
        'latitude': controller.location.value!.latitude,
        'longitude': controller.location.value!.longitude,
      });
    } catch (e) {
      print('Error tracking location navigation: $e');
    }

    if (await canLaunchUrl(Uri.parse(googleUrl))) {
      await launchUrl(Uri.parse(googleUrl));
    } else {
      throw 'Could not open the map';
    }
  }

  Future<void> _handleShare() async {
    try {
      // Generate the location URL
      final baseUrl = kIsWeb ? Uri.base.origin : 'https://qpcdoha.com';
      final locationUrl = '$baseUrl/location/${widget.slug}';

      final box = context.findRenderObject() as RenderBox?;

      final result = await Share.shareUri(
        Uri.parse(locationUrl),
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );

      if (result.status == ShareResultStatus.success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location link shared successfully'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share location: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<Position?> _getCurrentPosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      debugPrint('Error obtaining current location: $e');
      return null;
    }
  }

  String _formatDistance(double meters) {
    if (meters >= 1000) {
      final km = meters / 1000;
      final precision = km >= 10 ? 0 : 1;
      return '${km.toStringAsFixed(precision)} km';
    }
    return '${meters.toStringAsFixed(0)} m';
  }

  String _formatCount(num? value) {
    if (value == null) return '--';
    if (value >= 1000000) {
      final formatted = (value / 1000000);
      return '${formatted.toStringAsFixed(formatted >= 10 ? 0 : 1)}M';
    }
    if (value >= 1000) {
      final formatted = (value / 1000);
      return '${formatted.toStringAsFixed(formatted >= 10 ? 0 : 1)}K';
    }
    return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
  }

  Widget _buildMetricsSummary(ExploreLocation location, bool isTablet) {
    final valueStyle = TextStyle(
      fontSize: isTablet ? 20 : 16,
      fontWeight: FontWeight.bold,
      color: ColorConsts.kTextColor,
    );

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 18.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor.withOpacity(0.95),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: ColorConsts.kBodyTextColor.withOpacity(0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _metricStat(
                label: 'Reviews',
                value:
                    RatingDisplay(isTablet: isTablet, controller: controller)),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: _metricStat(
              label: 'Distance',
              value: _isDistanceLoading
                  ? SizedBox(
                      height: isTablet ? 34.w : 30.w,
                      width: isTablet ? 34.w : 30.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: ColorConsts.kBodyTextColor,
                      ),
                    )
                  : Text(
                      _distanceLabel ?? '--',
                      style: valueStyle,
                      textAlign: TextAlign.center,
                    ),
              helper: _distanceError != null
                  ? Text(
                      _distanceError!,
                      style: TextStyle(
                        fontSize: isTablet ? 20 : 16,
                        fontWeight: FontWeight.bold,
                        color: ColorConsts.kTextColor,
                      ),
                      textAlign: TextAlign.center,
                    )
                  : null,
              onTap: _distanceError != null
                  ? () {
                      final location = controller.location.value;
                      if (location != null) {
                        Analytics.trackCustomEvent(
                            'location_distance_retry', 'other',
                            metadata: {
                              'location_id': location.id,
                              'location_name': location.name,
                              'location_slug': widget.slug,
                              'error_type': _distanceError,
                            });
                      }
                      _calculateDistance();
                    }
                  : null,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: _metricStat(
              label: 'Views',
              value: Text(
                _formatCount(location.viewsCount ?? 0),
                style: valueStyle,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricStat({
    required String label,
    required Widget value,
    Widget? helper,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.02),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              value,
              if (helper != null) ...[
                SizedBox(height: 4.h),
                helper,
              ],
              SizedBox(height: 6.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConsts.kBodyTextColor,
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    return Scaffold(
      backgroundColor: ColorConsts.kBackgroundColor,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const _LocationDetailShimmer();
        }
        if (fetchError.value.isNotEmpty) {
          return Center(
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              color: ColorConsts.kCardsColor,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline,
                        color: ColorConsts.kCancelButtonColor, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      fetchError.value,
                      style: const TextStyle(
                        color: ColorConsts.kCancelButtonColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorConsts.kBodyTextColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        Analytics.trackCustomEvent(
                            'location_fetch_retry', 'other',
                            metadata: {
                              'location_slug': widget.slug,
                              'google_places_id': widget.google_places_id,
                              'error_message': fetchError.value,
                            });
                        _fetchLocation();
                      },
                      icon: const Icon(Icons.refresh,
                          color: ColorConsts.kBackgroundColor),
                      label: const Text('Retry',
                          style:
                              TextStyle(color: ColorConsts.kBackgroundColor)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final location = controller.location.value;
        if (location == null) {
          return const Center(
            child: Text(
              'Location not found',
              style: TextStyle(
                color: ColorConsts.kCancelButtonColor,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          );
        }
        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (location.images.isNotEmpty)
                    Stack(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: isTablet
                              ? 500
                              : MediaQuery.of(context).size.height * 0.54,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: location.images.length,
                            itemBuilder: (context, index) {
                              final img = location.images[index];
                              final isVideo = img.type != null &&
                                  img.type!.toLowerCase() == 'video';

                              // Get video URL from metadata or file
                              String? videoUrl;
                              return InkWell(
                                  onTap: () {
                                    // Track image gallery tap
                                    try {
                                      Analytics.trackCustomEvent(
                                          'location_image_gallery', 'other',
                                          metadata: {
                                            'location_id': location.id,
                                            'location_name': location.name,
                                            'image_index': index,
                                            'total_images':
                                                location.images.length,
                                            'action': isVideo
                                                ? 'view_video'
                                                : 'view_gallery',
                                            'is_video': isVideo,
                                          });
                                    } catch (e) {
                                      print(
                                          'Error tracking image gallery tap: $e');
                                    }

                                    Navigator.of(context).push(
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                PhotographerPortfolioMobile(
                                                    images: location.images)));
                                  },
                                  child: isVideo
                                      ? _buildVideoThumbnail(
                                          img, videoUrl, isTablet)
                                      : Image.network(
                                          img.file ?? '',
                                          width: double.infinity,
                                          height: isTablet ? 500 : 360,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Container(
                                            height: 360,
                                            color: ColorConsts.kBodyTextColor,
                                            child: const Icon(
                                                Icons.image_not_supported,
                                                size: 48,
                                                color: ColorConsts
                                                    .kCancelButtonColor),
                                          ),
                                        ));
                            },
                          ),
                        ),
                        // Gradient overlay at the top
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          height: 90,
                          child: IgnorePointer(
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black54,
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Page indicator
                        if (location.images.length > 1)
                          Positioned(
                            bottom: 12,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: SmoothPageIndicator(
                                controller: _pageController,
                                count: location.images.length,
                                effect: ExpandingDotsEffect(
                                  dotHeight: 8,
                                  dotWidth: 8,
                                  activeDotColor: Colors.white,
                                  dotColor: Colors.white.withOpacity(0.4),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMetricsSummary(location, isTablet),
                        SizedBox(height: 12.h),
                        Text(
                          location.name,
                          style: TextStyle(
                            fontSize: isTablet ? 36.sp : 28.sp,
                            fontWeight: FontWeight.bold,
                            color: ColorConsts.kTextColor,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Row(
                          children: [
                            Icon(Icons.location_on,
                                color: ColorConsts.kBodyTextColor, size: 20.w),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                location.address ?? "",
                                style: TextStyle(
                                  color: ColorConsts.kBodyTextColor,
                                  fontSize: isTablet ? 20.sp : 16.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        if ((location.description?.isNotEmpty ?? false))
                          Text(
                            location.description!,
                            style: TextStyle(
                              color: ColorConsts.kTextColor,
                              fontSize: isTablet ? 20.sp : 14.sp,
                              height: 1.5,
                            ),
                          ),
                        SizedBox(height: 15.h),

                        Container(
                          height: 200.h,
                          child: Stack(
                            children: [
                              GoogleMap(
                                mapType: MapType.normal,
                                initialCameraPosition: _initialCameraPosition,
                                markers: _buildMarkers(location),
                                onMapCreated: (controllerMap) async {
                                  await controllerMap.setMapStyle(darkMapStyle);
                                  if (!_isMapCreated &&
                                      !_controller.isCompleted) {
                                    _isMapCreated = true;
                                    _controller.complete(controllerMap);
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
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Divider(
                          color: ColorConsts.kBodyTextColor,
                          // .withValues(alpha: 0.15),/
                          thickness: 0.4,
                        ),
                        const SizedBox(height: 15),

                        // Reviews Section
                        ReviewSection(
                            locationController: controller,
                            locationId: location.id,
                            googlePlacesId: location.googlePlacesId),

                        const SizedBox(height: 20),
                        const Divider(
                          color: ColorConsts.kBodyTextColor,
                          thickness: 0.4,
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'Nearby',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: ColorConsts.kTextColor,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Obx(() {
                          if (controller.isNearbyLoading.value) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: CircularProgressIndicator(
                                    color: ColorConsts.kBodyTextColor),
                              ),
                            );
                          }
                          if (controller.nearbyLocations.isEmpty) {
                            return Container(
                              width: double.infinity,
                              height: 80,
                              decoration: BoxDecoration(
                                // color: ColorConsts.kCardsColor
                                //     .withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(16),
                                // border: Border.all(
                                //   color: ColorConsts.kBodyTextColor
                                //       .withValues(alpha: 0.10),
                              ),
                              // ),
                              alignment: Alignment.center,
                              child: const Text(
                                'No nearby locations yet.',
                                style: TextStyle(
                                  color: ColorConsts.kTextColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }
                          return !isTablet
                              ? ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: EdgeInsets.zero,
                                  separatorBuilder: (_, __) =>
                                      SizedBox.shrink(),
                                  itemCount: controller.nearbyLocations.length,
                                  itemBuilder: (context, index) {
                                    final loc =
                                        controller.nearbyLocations[index];
                                    return LocationCard(
                                      location: loc,
                                      onTap: () {
                                        // Track nearby location tap
                                        try {
                                          Analytics.trackCustomEvent(
                                              'nearby_location_tap', 'other',
                                              metadata: {
                                                'from_location_id': location.id,
                                                'from_location_name':
                                                    location.name,
                                                'to_location_id': loc.id,
                                                'to_location_name': loc.name,
                                                'to_location_slug': loc.slug,
                                                'action': 'navigate_to_nearby',
                                              });
                                        } catch (e) {
                                          print(
                                              'Error tracking nearby location tap: $e');
                                        }

                                        Navigator.of(context).push(
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    LocationDetailScreen(
                                                        slug: loc.slug,
                                                        google_places_id: widget
                                                            .google_places_id)));
                                      },
                                      animateOnBuild: false,
                                    );
                                  },
                                )
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: EdgeInsets.zero,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 2.156,
                                  ),
                                  itemCount: controller.nearbyLocations.length,
                                  itemBuilder: (context, index) {
                                    final loc =
                                        controller.nearbyLocations[index];
                                    return LocationCard(
                                      location: loc,
                                      onTap: () {
                                        Analytics.trackCustomEvent(
                                            'nearby_location_tap', 'other',
                                            metadata: {
                                              'from_location_id': location.id,
                                              'from_location_name':
                                                  location.name,
                                              'to_location_id': loc.id,
                                              'to_location_name': loc.name,
                                              'to_location_slug': loc.slug,
                                              'action': 'navigate_to_nearby',
                                              'device_type': 'tablet',
                                            });
                                        Navigator.of(context).push(
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    LocationDetailScreen(
                                                        slug: loc.slug,
                                                        google_places_id: widget
                                                            .google_places_id)));
                                      },
                                      animateOnBuild: false,
                                    );
                                  },
                                );
                        }),
                        const SizedBox(
                            height: 100), // For spacing above the button
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Sticky floating back button
            Positioned(
                top: 36,
                left: 16,
                child: SafeArea(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () {
                        final location = controller.location.value;
                        if (location != null) {
                          Analytics.trackCustomEvent(
                              'location_back_button', 'navigation',
                              metadata: {
                                'location_id': location.id,
                                'location_name': location.name,
                                'location_slug': widget.slug,
                              });
                        }
                        GoRouter.of(context).pop();
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(8),
                        child: const Icon(Icons.arrow_back,
                            color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                )),
            if (Get.find<AuthController>().isLoggedIn.value == true)
              Positioned(
                top: 36,
                right: 16,
                child: SafeArea(
                  child: _buildActionsDropdown(),
                ),
              ),
          ],
        );
      }),
    );
  }

  void _openSaveSheet(ExploreLocation location) {
    Analytics.trackCustomEvent('location_save_sheet_open', 'other', metadata: {
      'location_id': location.id,
      'location_name': location.name,
      'location_slug': widget.slug,
    });
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (context) => SaveToCollectionSheet(location: location),
    );
  }

  Widget _buildVideoThumbnail(dynamic img, String? videoUrl, bool isTablet) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Video thumbnail
        (img.thumbnail != null && img.thumbnail.toString().isNotEmpty)
            ? CachedNetworkImage(
                imageUrl: img.thumbnail.toString(),
                width: double.infinity,
                height: isTablet ? 500 : 360,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: isTablet ? 500 : 360,
                  color: ColorConsts.kCardsColor,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: ColorConsts.blueColor,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) {
                  return img.file != null && img.file.toString().isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: img.file.toString(),
                          width: double.infinity,
                          height: isTablet ? 500 : 360,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => Container(
                            height: isTablet ? 500 : 360,
                            color: ColorConsts.kCardsColor,
                            child: const Icon(
                              Icons.videocam,
                              color: Colors.white70,
                              size: 40,
                            ),
                          ),
                        )
                      : Container(
                          height: isTablet ? 500 : 360,
                          color: ColorConsts.kCardsColor,
                          child: const Icon(
                            Icons.videocam,
                            color: Colors.white70,
                            size: 40,
                          ),
                        );
                },
              )
            : img.file != null && img.file.toString().isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: img.file.toString(),
                    width: double.infinity,
                    height: isTablet ? 500 : 360,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => Container(
                      height: isTablet ? 500 : 360,
                      color: ColorConsts.kCardsColor,
                      child: const Icon(
                        Icons.videocam,
                        color: Colors.white70,
                        size: 40,
                      ),
                    ),
                  )
                : Container(
                    height: isTablet ? 500 : 360,
                    color: ColorConsts.kCardsColor,
                    child: const Icon(
                      Icons.videocam,
                      color: Colors.white70,
                      size: 40,
                    ),
                  ),
        // Play button overlay
        Container(
          height: isTablet ? 500 : 360,
          color: Colors.black26,
          child: const Center(
            child: Icon(
              Icons.play_circle_filled,
              color: Colors.white,
              size: 60,
            ),
          ),
        ),
        // Video indicator badge
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.videocam, color: Colors.white, size: 12),
                SizedBox(width: 4),
                Text(
                  "VIDEO",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Video Player Screen
class _VideoPlayerScreen extends StatefulWidget {
  final String videoUrl;
  final String title;

  const _VideoPlayerScreen({
    required this.videoUrl,
    required this.title,
  });

  @override
  State<_VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<_VideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      // For S3 signed URLs, we don't need Authorization headers
      // The signature is already in the URL query parameters
      // Check if it's an S3 URL or a stream endpoint
      final isS3Url = widget.videoUrl.contains('s3.') ||
          widget.videoUrl.contains('amazonaws.com');

      Map<String, String> headers = {};

      // Only add Authorization header if it's NOT an S3 signed URL
      if (!isS3Url) {
        final LocalStorage storage = LocalStorage('nyoko');
        final token = storage.getItem('token');
        if (token != null) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      print("Initializing video with URL: ${widget.videoUrl}");
      print("Is S3 URL: $isS3Url");

      // Create controller with or without headers
      if (headers.isNotEmpty) {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoUrl),
          httpHeaders: headers,
        );
      } else {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoUrl),
        );
      }

      await _controller!.initialize();

      print("Video initialized successfully");

      setState(() {
        _isInitialized = true;
        _isLoading = false;
        _isPlaying = _controller!.value.isPlaying;
      });

      _controller!.addListener(() {
        if (mounted) {
          setState(() {
            _isPlaying = _controller!.value.isPlaying;
          });
        }
      });
    } catch (e, stackTrace) {
      print("Video initialization error: $e");
      print("Stack trace: $stackTrace");
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load video: ${e.toString()}';
      });
    }
  }

  void _togglePlayPause() {
    if (_controller == null || !_isInitialized) return;

    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _errorMessage = null;
                          });
                          _initializeVideo();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _isInitialized && _controller != null
                  ? Center(
                      child: AspectRatio(
                        aspectRatio: _controller!.value.aspectRatio,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(_controller!),
                            GestureDetector(
                              onTap: _togglePlayPause,
                              child: Container(
                                color: Colors.transparent,
                                child: _isPlaying
                                    ? const SizedBox.shrink()
                                    : const Icon(
                                        Icons.play_circle_filled,
                                        color: Colors.white,
                                        size: 80,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
    );
  }
}

// Helper for shimmer box
Widget shimmerBox(
    {double? width, double? height, double radius = 8, EdgeInsets? margin}) {
  return Container(
    width: width,
    height: height,
    margin: margin,
    decoration: BoxDecoration(
      color: ColorConsts.kBodyTextColor.withOpacity(0.15),
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

// Shimmer loading widget for location detail
class _LocationDetailShimmer extends StatelessWidget {
  const _LocationDetailShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Shimmer.fromColors(
          baseColor: ColorConsts.kBodyTextColor.withOpacity(0.15),
          highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.05),
          child: shimmerBox(width: double.infinity, height: 360, radius: 0),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer.fromColors(
                  baseColor: ColorConsts.kBodyTextColor.withOpacity(0.15),
                  highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.05),
                  child: shimmerBox(width: 180, height: 28, radius: 8),
                ),
                const SizedBox(height: 16),
                Shimmer.fromColors(
                  baseColor: ColorConsts.kBodyTextColor.withOpacity(0.15),
                  highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.05),
                  child: shimmerBox(width: 240, height: 18, radius: 8),
                ),
                const SizedBox(height: 24),
                Shimmer.fromColors(
                  baseColor: ColorConsts.kBodyTextColor.withOpacity(0.15),
                  highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.05),
                  child: shimmerBox(
                      width: double.infinity, height: 80, radius: 12),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Shimmer.fromColors(
                      baseColor: ColorConsts.kBodyTextColor.withOpacity(0.15),
                      highlightColor:
                          ColorConsts.kBodyTextColor.withOpacity(0.05),
                      child: shimmerBox(width: 120, height: 20, radius: 8),
                    ),
                    const SizedBox(width: 16),
                    Shimmer.fromColors(
                      baseColor: ColorConsts.kBodyTextColor.withOpacity(0.15),
                      highlightColor:
                          ColorConsts.kBodyTextColor.withOpacity(0.05),
                      child: shimmerBox(width: 80, height: 20, radius: 8),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                // Simulate shimmer cards for nearby locations
                Column(
                  children: List.generate(
                      2,
                      (i) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Shimmer.fromColors(
                              baseColor:
                                  ColorConsts.kBodyTextColor.withOpacity(0.15),
                              highlightColor:
                                  ColorConsts.kBodyTextColor.withOpacity(0.05),
                              child: shimmerBox(
                                  width: double.infinity,
                                  height: 110,
                                  radius: 16),
                            ),
                          )),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
