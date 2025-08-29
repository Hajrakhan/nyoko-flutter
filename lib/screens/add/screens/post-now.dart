import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/widgets/select-location-screen.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:http/http.dart' as http;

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
  bool isAuthenticated = false;
  String email = "";
  CreateBookingController createBookingController =
      Get.put(CreateBookingController());
  AuthController authController = Get.find<AuthController>();

  // Upload queue
  List<UploadQueueItem> uploadQueue = [];
  @override
  void initState() {
    // TODO: implement initState
    createBookingController.searchController.text = "";
    createBookingController.myLocation.value = LatLng(25.271252, 51.527233);
    createBookingController.location.value = "";

    // Check authentication status
    isAuthenticated = authController.isUserLoggedIn;

    super.initState();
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
              SizedBox(
                height: 20,
              ),
              // Step Content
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
              "Post a Photo on the Map",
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

  Widget _buildLocationStep() {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () async {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => MapScreen(
                          myLocation: createBookingController.myLocation.value,
                          isMapDragged:
                              createBookingController.location.value == ""
                                  ? true
                                  : false,
                          location: createBookingController.location.value,
                          onLocationSelected: (value, _myLocation) {
                            String lat = _myLocation.latitude.toString();
                            String lng = _myLocation.longitude.toString();
                            createBookingController.location.value = value;
                            createBookingController.myLocation.value = LatLng(
                                double.parse(
                                    lat.length > 9 ? lat.substring(0, 9) : lat),
                                double.parse(lng.length > 9
                                    ? lng.substring(0, 9)
                                    : lng));
                          })));
            },
            child: Container(
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
              child: Obx(
                () => Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        color: ColorConsts.kBodyTextColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        createBookingController.location.value.isEmpty
                            ? 'Tap to pick a location on map'
                            : createBookingController.location.value,
                        style: TextStyle(
                          color: createBookingController.location.value.isEmpty
                              ? ColorConsts.kBodyTextColor
                              : ColorConsts.kTextColor,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: ColorConsts.kBodyTextColor),
                  ],
                ),
              ),
            ),
          ),

          // Error message
          if (locationError.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              locationError,
              style: AppStyles.h10(color: ColorConsts.kCancelButtonColor),
            ),
          ],

          // Selected Location Preview
          if (createBookingController.location.value.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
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
          ],
          const SizedBox(height: 30),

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

  Widget _buildImageUploadStep() {
    return Container(
      child: Column(
        children: [
          // Image Grid

          uploadQueue.isEmpty
              ? Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: _buildUploadButton())
              : Expanded(
                  child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: _buildImageGrid())),

          SizedBox(
            height: 30,
          ),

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
                    onPressed: (uploadQueue.isEmpty || isUploading)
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
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.black),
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
      ),
    );
  }

  Widget _buildUploadButton() {
    return GestureDetector(
      onTap: isUploading ? null : _pickImages,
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
              isUploading ? "Uploading..." : "Upload Pictures by clicking here",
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
      itemCount: uploadQueue.length + 1, // +1 for upload button
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildUploadButton();
        }

        final item = uploadQueue[index - 1];
        return _buildImageItem(item);
      },
    );
  }

  Widget _buildImageItem(UploadQueueItem item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[700],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // Image or status
          if (item.status == "success" && item.file != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(item.file!.path),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            )
          else
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (item.status == "pending")
                    Text(
                      "Pending...",
                      style: AppStyles.h10(color: ColorConsts.kBodyTextColor),
                    )
                  else if (item.status == "uploading") ...[
                    Text(
                      "Uploading...",
                      style: AppStyles.h10(color: ColorConsts.kBodyTextColor),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 32,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[600],
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: LinearProgressIndicator(
                        value: item.progress / 100,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            ColorConsts.blueColor),
                      ),
                    ),
                  ] else if (item.status == "error")
                    Text(
                      "✗ Failed",
                      style:
                          AppStyles.h10(color: ColorConsts.kCancelButtonColor),
                    ),
                ],
              ),
            ),

          // Success indicator
          if (item.status == "success")
            Positioned(
              bottom: 4,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: ColorConsts.kAcceptButtonColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  "✓",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          // Remove button
          if (item.status != "success")
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => _removeFromQueue(item.id),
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
                      "Submit",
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
              onPressed: () => Navigator.pop(context),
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
        return "Upload Pictures of that location";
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

  void _pickImages() async {
    try {
      final images = await pickImages(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 80,
      );

      if (images != null) {
        setState(() {
          for (var image in images) {
            uploadQueue.add(UploadQueueItem(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              file: image,
              status: "pending",
              progress: 0,
            ));
          }
        });

        _processUploadQueue();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error picking images: $e")),
      );
    }
  }

  void _removeFromQueue(String id) {
    setState(() {
      uploadQueue.removeWhere((item) => item.id == id);
    });
  }

  void _processUploadQueue() async {
    if (uploadQueue.isEmpty || isUploading) return;

    setState(() {
      isUploading = true;
    });

    final pendingItems =
        uploadQueue.where((item) => item.status == "pending").toList();

    for (final item in pendingItems) {
      try {
        // Update status to uploading
        setState(() {
          final index = uploadQueue.indexWhere((qItem) => qItem.id == item.id);
          if (index != -1) {
            uploadQueue[index] = uploadQueue[index].copyWith(
              status: "uploading",
              progress: 0,
            );
          }
        });

        // Simulate upload progress
        for (int i = 0; i <= 100; i += 10) {
          await Future.delayed(const Duration(milliseconds: 100));
          setState(() {
            final index =
                uploadQueue.indexWhere((qItem) => qItem.id == item.id);
            if (index != -1) {
              uploadQueue[index] = uploadQueue[index].copyWith(progress: i);
            }
          });
        }

        // Mark as success
        setState(() {
          final index = uploadQueue.indexWhere((qItem) => qItem.id == item.id);
          if (index != -1) {
            uploadQueue[index] = uploadQueue[index].copyWith(
              status: "success",
              progress: 100,
            );
          }
        });
      } catch (error) {
        setState(() {
          final index = uploadQueue.indexWhere((qItem) => qItem.id == item.id);
          if (index != -1) {
            uploadQueue[index] = uploadQueue[index].copyWith(
              status: "error",
              error: error.toString(),
            );
          }
        });
      }
    }

    setState(() {
      isUploading = false;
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

    if (uploadQueue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please select at least one image to upload.")),
      );
      return;
    }

    setState(() {
      isUploading = true;
    });

    try {
      // Prepare image files from upload queue
      List<XFile> imageFiles = uploadQueue
          .where((item) => item.file != null)
          .map((item) => item.file!)
          .toList();

      // Prepare request body
      Map<String, dynamic> requestBody = {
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

      // Generate location_id if needed (similar to NextJS implementation)
      String locationId =
          '${createBookingController.myLocation.value.latitude}-${createBookingController.myLocation.value.longitude}';
      requestBody['location_id'] = locationId;

      print("Submitting with data: $requestBody");
      print("Number of images: ${imageFiles.length}");

      // Make the API call
      http.StreamedResponse response = await ApiWrapper.uploadMapLocationImages(
        '/files/map-location-image-submission/upload/',
        imageFiles: imageFiles,
        body: requestBody,
        isauthenticated: isAuthenticated,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Success - move to success step
        setState(() {
          currentStep = isAuthenticated ? 3 : 4;
        });
      } else {
        // Handle error response
        String responseBody = await response.stream.bytesToString();
        print("Error response: $responseBody");
        throw Exception(
            "Failed to submit images. Status: ${response.statusCode}");
      }
    } catch (error) {
      print("Upload error: $error");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to upload images: ${error.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isUploading = false;
      });
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}

class UploadQueueItem {
  final String id;
  final XFile? file;
  final String status; // "pending", "uploading", "success", "error"
  final int progress;
  final String? error;

  UploadQueueItem({
    required this.id,
    this.file,
    required this.status,
    required this.progress,
    this.error,
  });

  UploadQueueItem copyWith({
    String? id,
    XFile? file,
    String? status,
    int? progress,
    String? error,
  }) {
    return UploadQueueItem(
      id: id ?? this.id,
      file: file ?? this.file,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      error: error ?? this.error,
    );
  }
}
