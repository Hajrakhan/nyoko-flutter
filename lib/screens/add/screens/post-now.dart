import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/functions/image_picker.dart';
import 'package:qap/Utils/functions/api.dart';
import 'package:qap/backend/analytics.dart';
import 'package:qap/not-used-screen/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:qap/screens/map-screens/controller/map_controller.dart';
import 'package:qap/screens/settings/profile/controller/user-profile-controller.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

class PostNowScreen extends StatefulWidget {
  const PostNowScreen({super.key});

  @override
  State<PostNowScreen> createState() => _PostNowScreenState();
}

class _PostNowScreenState extends State<PostNowScreen> {
  int currentStep = 1;
  bool isLocationModalOpen = false;
  bool isUploading = false;
  String locationError = "";
  String emailError = "";
  RxBool showMap = true.obs;
  bool isAuthenticated = false;
  String email = "";
  CreateBookingController createBookingController =
      Get.put(CreateBookingController());
  RxInt locationId = 0.obs;
  AuthController authController = Get.find<AuthController>();
  MapController mapController = Get.put(MapController());

  // Search field state
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchResults = false;

  // Google Map controller
  Completer<GoogleMapController> _mapControllerCompleter =
      Completer<GoogleMapController>();
  GoogleMapController? _mapController;

  // Selected media (either images OR video, not both)
  List<XFile> selectedImages = [];
  XFile? selectedVideo;
  VideoPlayerController? _videoController;
  Future<void>? _videoInitFuture;
  String videoError = "";
  static const double _maxVideoSizeMB = 100; // 100 MB max per API
  final Duration _maxVideoDuration =
      const Duration(seconds: 30); // 30 seconds max per API

  bool get _hasSelectedMedia =>
      selectedImages.isNotEmpty || selectedVideo != null;

  bool get _hasImages => selectedImages.isNotEmpty;
  bool get _hasVideo => selectedVideo != null;
  @override
  void initState() {
    // TODO: implement initState
    createBookingController.searchController.text = "";
    createBookingController.myLocation.value = LatLng(25.271252, 51.527233);
    createBookingController.location.value = "";

    // Initialize map controller search
    mapController.searchController.value.text = "";
    mapController.mapSearchLocations.clear();

    // Check authentication status
    isAuthenticated = authController.isUserLoggedIn;

    // Listen to search focus
    _searchFocusNode.addListener(() {
      if (_searchFocusNode.hasFocus) {
        _showSearchOverlay();
      } else {
        _hideSearchOverlay();
      }
    });
    Analytics.trackPageView('/post-now', 'Post Now');
    super.initState();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _searchFocusNode.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _showSearchOverlay() {
    if (!_showSearchResults) {
      setState(() {
        _showSearchResults = true;
      });
    }
  }

  void _hideSearchOverlay() {
    if (mounted) {
      setState(() {
        _showSearchResults = false;
      });
    }
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConsts.kBackgroundColor,
      body: Container(
          padding: const EdgeInsets.only(
              right: AlignmentConstants.horizontalPadding,
              top: 30,
              left: AlignmentConstants.horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step Indicator Header
              if (currentStep <= (isAuthenticated ? 2 : 3))
                _buildStepIndicator(),
              const SizedBox(height: 20),
              // Header
              _buildHeader(),

              Expanded(
                child: _buildStepContent(),
              ),
            ],
          )),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios,
              color: ColorConsts.kHeadingsAndLogosColor,
              size: 20,
            ),
          ),

          // Progress indicators
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentStep >= 1
                        ? ColorConsts.blueColor
                        : Colors.grey[600],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 32,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentStep >= 2
                        ? ColorConsts.blueColor
                        : Colors.grey[600],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                // Third step indicator for non-authenticated users
                if (!isAuthenticated) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 32,
                    height: 8,
                    decoration: BoxDecoration(
                      color: currentStep >= 3
                          ? ColorConsts.blueColor
                          : Colors.grey[600],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Spacer
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (currentStep <= (isAuthenticated ? 3 : 4)) ...[
          if (currentStep <= 2)
            Text(
              "Post a Media (Photo or Video) on the Map",
              style:
                  AppStyles.h20Bold(color: ColorConsts.kHeadingsAndLogosColor),
            ),
          Text(
            _getStepTitle(),
            style: AppStyles.body(color: ColorConsts.kBodyTextColor),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildStepContent() {
    switch (currentStep) {
      case 1:
        return _buildLocationStep();
      case 2:
        return _buildImageUploadStep();
      case 3:
        return isAuthenticated ? _buildSuccessStep() : _buildEmailStep();
      case 4:
        return _buildSuccessStep();
      default:
        return const SizedBox.shrink();
    }
  }

  void _navigateToLocation() {
    GoRouter.of(context).push(
        '/location/${createBookingController.slugName.value}?place_id=${createBookingController.placeId.value}');
  }

  Widget _buildLocationStep() {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLocationSearchField(),

          // Error message
          if (locationError.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              locationError,
              style: AppStyles.h10(color: ColorConsts.kCancelButtonColor),
            ),
          ],

          // Selected Location Preview and Map
          if (createBookingController.location.value.isNotEmpty &&
              showMap.value) ...[
            const SizedBox(height: 16),
            InkWell(
              onTap: _navigateToLocation,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 400),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF242424).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Text(
                  "Selected Location: ${createBookingController.location.value}",
                  style: AppStyles.h10(
                      color: ColorConsts.kBodyTextColor.withOpacity(0.7)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Google Map showing selected location
            Obx(() => Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 400),
                  height: 300,
                  decoration: BoxDecoration(
                    color: ColorConsts.kCardsColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        GoogleMap(
                          mapType: MapType.normal,
                          liteModeEnabled: false,
                          initialCameraPosition: CameraPosition(
                            target: createBookingController.myLocation.value,
                            zoom: 15,
                          ),
                          mapToolbarEnabled: false,
                          myLocationEnabled: false,
                          myLocationButtonEnabled: false,
                          buildingsEnabled: false,
                          scrollGesturesEnabled: kIsWeb ? false : true,
                          zoomControlsEnabled: false,
                          zoomGesturesEnabled: true,
                          markers: {
                            Marker(
                              onTap: _navigateToLocation,
                              markerId: const MarkerId('selected_location'),
                              position:
                                  createBookingController.myLocation.value,
                              icon: BitmapDescriptor.defaultMarkerWithHue(
                                BitmapDescriptor.hueRed,
                              ),
                            ),
                          },
                          onMapCreated: (GoogleMapController controller) {
                            _mapController = controller;
                            if (!_mapControllerCompleter.isCompleted) {
                              _mapControllerCompleter.complete(controller);
                            }
                          },
                        ),
                        // Center pin indicator
                      ],
                    ),
                  ),
                )),
          ],
          const SizedBox(height: 30),
          if (showMap.value)
            // Next Button
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 400),
              child: ElevatedButton(
                onPressed: _handleNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  "Next",
                  style: AppStyles.bodyBold(color: Colors.black),
                ),
              ),
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildLocationSearchField() {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final fontSize = isTablet ? 20.0 : 16.0;
    final padding = isTablet ? 24.0 : 16.0;
    final verticalPadding = isTablet ? 20.0 : 12.0;

    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              focusNode: _searchFocusNode,
              controller: mapController.searchController.value,
              onChanged: (value) async {
                showMap.value = false;
                _showSearchOverlay();
                if (value.isNotEmpty) {
                  await mapController.searchLocation(value);
                } else {
                  mapController.mapSearchLocations.clear();
                  showMap.value = true;
                }
              },
              onTap: _showSearchOverlay,
              onSubmitted: (value) {
                mapController.searchLocation(value);
                FocusManager.instance.primaryFocus?.unfocus();
              },
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: padding,
                  vertical: verticalPadding,
                ),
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
                suffixIcon: Obx(
                    () => mapController.searchController.value.text.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              showMap.value = true;
                              mapController.searchController.value.clear();
                              mapController.mapSearchLocations.clear();
                              _hideSearchOverlay();
                            },
                            child: const Icon(
                              Icons.close,
                              color: ColorConsts.kBodyTextColor,
                            ),
                          )
                        : const SizedBox()),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: ColorConsts.kInputFieldColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Obx(() {
              if (mapController.mapSearchLocationsLoading.value) {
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

              bool hasSearchText =
                  mapController.searchController.value.text.isNotEmpty;
              final hasResults = mapController.mapSearchLocations.isNotEmpty;

              if (!_showSearchResults && !hasSearchText) {
                return const SizedBox();
              }

              final children = <Widget>[];

              if (hasResults) {
                children.add(
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding:
                        const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                    itemCount: mapController.mapSearchLocations.length > 4
                        ? 4
                        : mapController.mapSearchLocations.length,
                    itemBuilder: (context, index) {
                      final location = mapController.mapSearchLocations[index];

                      return InkWell(
                        onTap: () async {
                          final selectedLatLng =
                              LatLng(location.latitude, location.longitude);
                          setState(() {
                            createBookingController.location.value =
                                location.name;
                            createBookingController.myLocation.value =
                                selectedLatLng;
                            createBookingController.locationId.value =
                                int.parse(location.id ?? '0');
                            createBookingController.placeId.value =
                                location.googlePlacesId ?? '';
                            createBookingController.slugName.value =
                                location.slug ?? '';
                            locationError = "";
                          });
                          showMap.value = true;
                          // Clear search results and text to hide the search overlay
                          mapController.mapSearchLocations.clear();
                          mapController.searchController.value.clear();
                          FocusManager.instance.primaryFocus?.unfocus();
                          _hideSearchOverlay();

                          // Update map camera to show selected location
                          if (_mapController != null) {
                            await _mapController!.animateCamera(
                              CameraUpdate.newCameraPosition(
                                CameraPosition(
                                  target: selectedLatLng,
                                  zoom: 15,
                                ),
                              ),
                            );
                          } else {
                            // Wait for map controller if not ready
                            final controller =
                                await _mapControllerCompleter.future;
                            await controller.animateCamera(
                              CameraUpdate.newCameraPosition(
                                CameraPosition(
                                  target: selectedLatLng,
                                  zoom: 15,
                                ),
                              ),
                            );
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
                                Icons.search,
                                color: ColorConsts.kBodyTextColor,
                                size: 18,
                              ),
                              const SizedBox(width: 7),
                              SizedBox(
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
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              } else if (mapController.searchController.value.text.isNotEmpty) {
                children.add(
                  SizedBox(
                    height: 100,
                    child: const Center(
                      child: Text('No locations found'),
                    ),
                  ),
                );
              }

              return Column(children: children);
            }),
          ],
        ));
  }

  Widget _buildImageUploadStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Show video section if no images selected
        if (!_hasImages && !_hasVideo) _buildVideoSection(),
        const SizedBox(height: 20),
        // Show image section if no video selected
        if (!_hasVideo)
          _hasImages
              ? Expanded(
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: _buildImageGrid(),
                  ),
                )
              : Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: _buildUploadButton(),
                ),
        // Show video preview if video is selected
        if (_hasVideo)
          Flexible(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(
                maxWidth: 400,
                maxHeight: 300, // Constrain height to prevent overflow
              ),
              child: _buildVideoPreview(),
            ),
          ),
        const SizedBox(height: 30),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 400),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _handlePrevious,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: ColorConsts.kHeadingsAndLogosColor,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: const BorderSide(color: ColorConsts.kBodyTextColor),
                    ),
                  ),
                  child: Text(
                    "Previous",
                    style: AppStyles.bodyBold(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: (!_hasSelectedMedia || isUploading)
                      ? null
                      : (isAuthenticated ? _handleSubmit : _handleNext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[300],
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: isUploading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.black),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Uploading...",
                              style: AppStyles.bodyBold(color: Colors.black),
                            ),
                          ],
                        )
                      : Text(
                          isAuthenticated ? "Submit" : "Next",
                          style: AppStyles.bodyBold(color: Colors.black),
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildVideoSection() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildVideoUploadButton(),
          if (videoError.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              videoError,
              style: AppStyles.h10(color: ColorConsts.kCancelButtonColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVideoUploadButton() {
    return GestureDetector(
      onTap: (isUploading || _hasImages) ? null : _pickVideo,
      child: Container(
        width: double.infinity,
        height: 160,
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: ColorConsts.kBodyTextColor),
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(
                Icons.videocam,
                color: ColorConsts.kBodyTextColor,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _hasImages
                  ? "Remove photos first to upload video"
                  : "Upload a short video (max 30 seconds)",
              style: AppStyles.h10(color: ColorConsts.kBodyTextColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              "Supported formats: MP4, MOV, AVI, MKV, WebM",
              style: AppStyles.h10(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPreview() {
    final controller = _videoController;
    if (controller == null || selectedVideo == null) {
      return const SizedBox.shrink();
    }
    final aspectRatio =
        controller.value.isInitialized ? controller.value.aspectRatio : 16 / 9;
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: aspectRatio,
            child: FutureBuilder(
              future: _videoInitFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done &&
                    controller.value.isInitialized) {
                  return GestureDetector(
                    onTap: _toggleVideoPlayback,
                    child: VideoPlayer(controller),
                  );
                }
                return const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: _removeSelectedVideo,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
          if (controller.value.isInitialized)
            GestureDetector(
              onTap: _toggleVideoPlayback,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUploadButton() {
    return GestureDetector(
      onTap: (isUploading || selectedImages.length >= 5 || _hasVideo)
          ? null
          : _pickImages,
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: ColorConsts.kBodyTextColor),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(
                Icons.add,
                color: ColorConsts.kBodyTextColor,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isUploading
                  ? "Uploading..."
                  : _hasVideo
                      ? "Remove video first to upload photos"
                      : selectedImages.length < 5
                          ? "Upload Pictures by clicking here (${selectedImages.length}/5)"
                          : "Maximum 5 images selected",
              style: AppStyles.h10(color: ColorConsts.kBodyTextColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              "Supported formats: JPG, PNG, WebP",
              style: AppStyles.h10(color: Colors.white, letterSpacing: 0.0),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGrid() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: selectedImages.length +
          (selectedImages.length < 5
              ? 1
              : 0), // +1 for upload button if less than 5 images
      itemBuilder: (context, index) {
        if (index == 0 && selectedImages.length < 5) {
          return _buildUploadButton();
        }

        final imageIndex = selectedImages.length < 5 ? index - 1 : index;
        final image = selectedImages[imageIndex];
        return _buildImageItem(image, imageIndex);
      },
    );
  }

  void _toggleVideoPlayback() {
    final controller = _videoController;
    if (controller == null) return;
    setState(() {
      if (controller.value.isPlaying) {
        controller.pause();
      } else {
        controller.play();
      }
    });
  }

  void _removeSelectedVideo() {
    _videoController?.pause();
    _videoController?.dispose();
    setState(() {
      selectedVideo = null;
      _videoController = null;
      _videoInitFuture = null;
      videoError = "";
    });
  }

  Widget _buildImageItem(XFile image, int index) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[700],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(image.path),
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          // Remove button
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => _removeSelectedImage(index),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: ColorConsts.kCancelButtonColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailStep() {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Email Input
          Container(
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: emailError.isNotEmpty
                    ? ColorConsts.kCancelButtonColor
                    : Colors.white.withOpacity(0.1),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
            child: TextFormField(
              keyboardType: TextInputType.emailAddress,
              style: TextStyle(
                color: ColorConsts.kTextColor,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                hintText: "Enter your email address",
                hintStyle: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 16,
                ),
                border: InputBorder.none,
                prefixIcon: Icon(
                  Icons.email_outlined,
                  color: ColorConsts.kBodyTextColor,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  email = value;
                  emailError = "";
                });
              },
            ),
          ),

          // Error message
          if (emailError.isNotEmpty) ...[
            const SizedBox(height: 6),
            Padding(
              padding: EdgeInsets.only(left: 4),
              child: Text(
                emailError,
                style: AppStyles.h10(color: ColorConsts.kCancelButtonColor),
              ),
            )
          ],

          const SizedBox(height: 30),

          // Navigation Buttons
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 400),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _handlePrevious,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: ColorConsts.kHeadingsAndLogosColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side:
                            const BorderSide(color: ColorConsts.kBodyTextColor),
                      ),
                    ),
                    child: Text(
                      "Previous",
                      style: AppStyles.bodyBold(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      isUploading ? "Uploading..." : "Submit",
                      style: AppStyles.bodyBold(color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSuccessStep() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle,
            color: ColorConsts.kAcceptButtonColor,
            size: 64,
          ),
          const SizedBox(height: 24),
          Text(
            "Submitted Successfully",
            style: AppStyles.h20Bold(),
          ),
          const SizedBox(height: 8),
          Text(
            "Your photos were submitted successfully. We'll get back to you as soon as possible.",
            style: AppStyles.body(color: ColorConsts.kBodyTextColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 400),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[300],
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Done",
                style: AppStyles.bodyBold(color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStepTitle() {
    switch (currentStep) {
      case 1:
        return "Choose a location on map";
      case 2:
        return "Upload Media (Photo or Video) of that location";
      case 3:
        return isAuthenticated ? "" : "Enter your email address";
      default:
        return "";
    }
  }

  void _handleNext() {
    // Validate location on step 1
    if (currentStep == 1) {
      if (createBookingController.location.value.isEmpty) {
        setState(() {
          locationError = "Please select a location on the map";
        });
        return;
      } else {
        setState(() {
          locationError = "";
        });
      }
    }

    // Determine max steps based on authentication
    int maxSteps = isAuthenticated ? 3 : 4;

    if (currentStep < maxSteps) {
      setState(() {
        currentStep++;
      });
    }
  }

  void _handlePrevious() {
    if (currentStep > 1) {
      setState(() {
        currentStep--;
      });
    }
  }

  Future<void> _pickVideo() async {
    try {
      // Clear images if video is selected
      if (_hasImages) {
        setState(() {
          selectedImages.clear();
        });
      }

      final picker = ImagePicker();
      final XFile? video = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: _maxVideoDuration,
      );
      if (video == null) return;

      // Check file size (100 MB max)
      final sizeInBytes = await video.length();
      final sizeInMB = sizeInBytes / (1024 * 1024);
      if (sizeInMB > _maxVideoSizeMB) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                "Video must be smaller than ${_maxVideoSizeMB.toInt()} MB."),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Check file extension
      final extension = video.path.split('.').last.toLowerCase();
      const allowedExtensions = ['mp4', 'mov', 'avi', 'mkv', 'webm'];
      if (!allowedExtensions.contains(extension)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text("Unsupported format. Allowed: MP4, MOV, AVI, MKV, WebM"),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      _videoController?.pause();
      _videoController?.dispose();
      final controller = VideoPlayerController.file(File(video.path));

      setState(() {
        selectedVideo = video;
        _videoController = controller;
        _videoInitFuture = controller.initialize().then((_) {
          controller.setLooping(true);
          return;
        });
        videoError = "";
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error picking video: $e")),
      );
    }
  }

  void _pickImages() async {
    try {
      // Clear video if images are selected
      if (_hasVideo) {
        _removeSelectedVideo();
      }

      final images = await pickImages(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 80,
      );

      if (images != null) {
        setState(() {
          // Calculate how many more images we can add (max 5 total)
          int remainingSlots = 5 - selectedImages.length;
          int imagesToAdd =
              images.length > remainingSlots ? remainingSlots : images.length;

          // Add images up to the limit
          for (int i = 0; i < imagesToAdd; i++) {
            selectedImages.add(images[i]);
          }

          // Show message if some images were not added due to limit
          if (images.length > remainingSlots) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    "Only $imagesToAdd images were added. Maximum 5 images allowed."),
                backgroundColor: Colors.orange,
              ),
            );
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error picking images: $e")),
      );
    }
  }

  void _removeSelectedImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
  }

  void _handleSubmit() async {
    // Validate email for non-authenticated users
    if (!isAuthenticated) {
      if (email.isEmpty || !_isValidEmail(email)) {
        setState(() {
          emailError = "Please enter a valid email address";
        });
        return;
      } else {
        setState(() {
          emailError = "";
        });
      }
    }

    if (!_hasSelectedMedia) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text("Please select at least one image or video to upload.")),
      );
      return;
    }

    setState(() {
      isUploading = true;
    });

    try {
      // Prepare request body
      EasyLoading.show(status: "Uploading...");
      Map<String, dynamic> requestBody = {
        'location': createBookingController.locationId.value,
        'location_name': createBookingController.location.value,
        'location_latitude':
            createBookingController.myLocation.value.latitude.toString(),
        'location_longitude':
            createBookingController.myLocation.value.longitude.toString(),
      };

      // Add customer_email based on authentication status
      if (isAuthenticated) {
        String userEmail = authController.getUserEmail;
        if (userEmail.isNotEmpty) {
          requestBody['customer_email'] = userEmail;
        }
      } else {
        requestBody['customer_email'] = email;
      }

      // Generate location_id if needed
      String locationId =
          '${createBookingController.myLocation.value.latitude}-${createBookingController.myLocation.value.longitude}';
      requestBody['location'] = requestBody['location'] ?? locationId;

      http.StreamedResponse response;

      if (_hasVideo && selectedVideo != null) {
        // Generate thumbnail from video
        XFile? thumbnailFile;
        try {
          thumbnailFile = await _generateVideoThumbnail(selectedVideo!);
        } catch (e) {
          print("Error generating thumbnail: $e");
          // Continue without thumbnail if generation fails
        }

        // Upload video using Videos API
        print("Submitting video with data: $requestBody");
        response = await ApiWrapper.uploadVideo(
          videoFile: selectedVideo!,
          thumbnail: thumbnailFile,
          isauthenticated: isAuthenticated,
          locationId: requestBody['location'].toString(),
          locationName: requestBody['location_name'] as String?,
          locationLatitude: requestBody['location_latitude'] as String?,
          locationLongitude: requestBody['location_longitude'] as String?,
          customerEmail: requestBody['customer_email'] as String?,
        );
      } else if (_hasImages) {
        // Upload images using map location images API
        List<XFile> imageFiles = List<XFile>.from(selectedImages);
        print("Submitting images with data: $requestBody");
        print("Number of images: ${imageFiles.length}");
        response = await ApiWrapper.uploadMapLocationImages(
          '/files/map-location-image-submission/upload/',
          imageFiles: imageFiles,
          videoFile: null,
          body: requestBody,
          isauthenticated: isAuthenticated,
        );
      } else {
        throw Exception("No media selected");
      }

      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Success - move to success step
        Get.find<UserProfileController>().getMapUploads();

        setState(() {
          currentStep = isAuthenticated ? 3 : 4;
        });
      } else {
        // Handle error response
        Map<String, dynamic>? errorData;
        try {
          errorData = json.decode(responseBody);
        } catch (e) {
          // Not JSON, use raw response
        }

        String errorMessage =
            _hasVideo ? "Failed to upload video" : "Failed to submit images";
        if (errorData != null) {
          if (errorData.containsKey('error')) {
            errorMessage = errorData['error'].toString();
          } else if (errorData.containsKey('video_file')) {
            errorMessage = errorData['video_file'].toString();
          }
        }

        throw Exception(errorMessage);
      }
    } catch (error) {
      print("Upload error: $error");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to upload: ${error.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      EasyLoading.dismiss();
      setState(() {
        isUploading = false;
      });
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  Future<XFile?> _generateVideoThumbnail(XFile videoFile) async {
    try {
      print("Generating thumbnail for video: ${videoFile.path}");

      // Get temporary directory for storing thumbnail
      final tempDir = await getTemporaryDirectory();

      // Generate thumbnail at 1 second (or middle of video if shorter)
      // Using video_thumbnail package
      final thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoFile.path,
        thumbnailPath: tempDir.path,
        imageFormat: ImageFormat.JPEG,
        timeMs: 1000, // Extract frame at 1 second
        quality: 75, // Quality 0-100
        maxWidth: 1280, // Max width for thumbnail
        maxHeight: 720, // Max height for thumbnail
      );

      if (thumbnailPath != null && File(thumbnailPath).existsSync()) {
        print("Thumbnail generated successfully: $thumbnailPath");
        return XFile(thumbnailPath);
      } else {
        print("Thumbnail generation returned null or file doesn't exist");
        return null;
      }
    } catch (e, stackTrace) {
      print("Error generating thumbnail: $e");
      print("Stack trace: $stackTrace");

      // Check if it's a MissingPluginException (plugin not registered)
      if (e.toString().contains('MissingPluginException')) {
        print(
            "Video thumbnail plugin not registered. Please rebuild the app after adding the package.");
        print("Run: flutter clean && flutter pub get && flutter run");
      }

      // If thumbnail generation fails, continue without thumbnail
      // The backend can generate one if needed
      return null;
    }
  }
}
