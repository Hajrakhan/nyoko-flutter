import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/backend/itinerary-services.dart';
import 'package:qap/models/itineraries.dart';
import 'package:qap/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:qap/screens/itinaries/controller/itinerary-controller.dart';
import 'package:qap/screens/map-screens/widgets/location_card.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:qap/screens/itinaries/screens/location-picker-modal.dart';
import 'package:qap/backend/analytics.dart';

class EditItinerary extends StatefulWidget {
  final int itineraryId;

  const EditItinerary({
    super.key,
    required this.itineraryId,
  });

  @override
  State<EditItinerary> createState() => _EditItineraryState();
}

class _EditItineraryState extends State<EditItinerary> {
  bool isLoading = true;
  bool isSaving = false;
  Itinerary? itinerary;
  RxList<ItineraryLocation> locations = RxList<ItineraryLocation>();
  AuthController authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    Analytics.trackPageView('/edit-itinerary', 'Edit Itinerary');
    Analytics.trackCustomEvent('itinerary_edit_view', 'other', metadata: {
      'itinerary_id': widget.itineraryId,
    });
    _fetchItinerary();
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
          locations.value = itinerary?.locations ?? [];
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

  void _onReorder(int oldIndex, int newIndex) {
    Analytics.trackCustomEvent('itinerary_location_reorder', 'other',
        metadata: {
          'itinerary_id': widget.itineraryId,
          'old_index': oldIndex,
          'new_index': newIndex,
          'total_locations': locations.length,
        });
    setState(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = locations.removeAt(oldIndex);
      locations.insert(newIndex, item);

      // Update order values
      for (int i = 0; i < locations.length; i++) {
        locations[i] = ItineraryLocation(
          id: locations[i].id,
          location: locations[i].location,
          order: i + 1,
        );
      }
    });
  }

  Future<void> _removeLocation(int locationId) async {
    try {
      setState(() => isSaving = true);

      final response = await ItineraryServices.removeLocationFromItinerary(
        itineraryId: widget.itineraryId,
        locationId: locationId,
      );

      if (response.statusCode == 200) {
        Analytics.trackCustomEvent('itinerary_location_remove_success', 'other',
            metadata: {
              'itinerary_id': widget.itineraryId,
              'location_id': locationId,
              'remaining_locations': locations.length - 1,
            });
        // Refresh the itinerary data
        locations.removeWhere(
            (element) => element.location.id == locationId.toString());
        locations.refresh();
        showSnackBar("Location removed successfully", true, context);
      } else {
        Analytics.trackCustomEvent('itinerary_location_remove_failure', 'other',
            metadata: {
              'itinerary_id': widget.itineraryId,
              'location_id': locationId,
            });
        showSnackBar("Failed to remove location", false, context);
      }
    } catch (e) {
      showSnackBar("Error removing location: $e", false, context);
    } finally {
      setState(() => isSaving = false);
    }
  }

  Future<void> _saveChanges(context) async {
    try {
      setState(() => isSaving = true);

      final locationOrders = locations.asMap().entries.map((entry) {
        final index = entry.key;
        final location = entry.value;
        return {
          'itinerary_location_id': location.id,
          'order': index + 1,
        };
      }).toList();

      final response = await ItineraryServices.sortItineraryLocations(
          itineraryId: widget.itineraryId, locationOrders: locationOrders);

      if (response.statusCode == 200) {
        Analytics.trackCustomEvent('itinerary_edit_save_success', 'other',
            metadata: {
              'itinerary_id': widget.itineraryId,
              'total_locations': locations.length,
            });
        ItineraryController itineraryController = Get.find();
        itineraryController.fetchItineraries();
        // Navigate
        GoRouter.of(context).pop();
        showSnackBar("Changes saved successfully", true, context);
      } else {
        Analytics.trackCustomEvent('itinerary_edit_save_failure', 'other',
            metadata: {
              'itinerary_id': widget.itineraryId,
            });
        setState(() => isSaving = false);

        showSnackBar("Failed to save changes", false, context);
      }
    } catch (e) {
      setState(() => isSaving = false);

      showSnackBar("Error saving changes: $e", false, context);
    } finally {}
  }

  void _addLocation() {
    Analytics.trackCustomEvent('itinerary_add_location_button_click', 'other',
        metadata: {
          'itinerary_id': widget.itineraryId,
        });
    showDialog(
      context: context,
      builder: (context) => LocationPickerModal(
        onLocationAdded: () {
          ItineraryController itineraryController = Get.find();
          itineraryController.fetchItineraries();
          // Refresh the itinerary data when a location is added
          _fetchItinerary();
        },
        itineraryId: widget.itineraryId,
        purpose: LocationPickerPurpose.addToItinerary,
      ),
    );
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
                onPressed: () {
                  Analytics.trackCustomEvent(
                      'itinerary_edit_back_button', 'navigation',
                      metadata: {
                        'itinerary_id': widget.itineraryId,
                        'source': 'error_state',
                      });
                  context.pop();
                },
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
        body: Padding(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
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
                        Analytics.trackCustomEvent(
                            'itinerary_edit_back_button', 'navigation',
                            metadata: {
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
                        "Edit Itinerary: ${itinerary!.name}",
                        style: AppStyles.h20Bold(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              // Description
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AlignmentConstants.horizontalPadding),
                child: Text(
                  "Customize your trip your way. Drag and reorder locations to match your plan. Remove any stops you don't need, it's all up to you.",
                  style: AppStyles.body(color: ColorConsts.kBodyTextColor),
                ),
              ),

              const SizedBox(height: 24),

              // Location List
              Obx(
                () => Expanded(
                  child: locations.isEmpty
                      ? Center(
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
                        )
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AlignmentConstants.horizontalPadding),
                          itemCount: locations.length,
                          onReorder: _onReorder,
                          proxyDecorator: (Widget child, int index,
                              Animation<double> anim) {
                            return Material(
                              color: Colors.transparent,
                              elevation: 0,
                              child: Container(
                                // Keep the same backdrop color while dragging so no white shows
                                color: ColorConsts.kBackgroundColor,
                                // Preserve the bottom space so layout doesn’t jump
                                margin: const EdgeInsets.only(bottom: 16),
                                child: child,
                              ),
                            );
                          },
                          itemBuilder: (context, index) {
                            final location = locations[index];

                            return _buildLocationCard(
                              key: ValueKey(location.id),
                              location: location,
                              index: index,
                              onRemove: () => _removeLocation(
                                      int.parse(location.location.id))
                                  .then((value) {
                                ItineraryController itineraryController =
                                    Get.find();
                                itineraryController.fetchItineraries();
                              }),
                            );
                          },
                        ),
                ),
              ),
              // Action Buttons
              Container(
                padding:
                    const EdgeInsets.all(AlignmentConstants.horizontalPadding),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _addLocation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Colors.white),
                          ),
                        ),
                        child: Text(
                          "Add Location",
                          style: AppStyles.bodyBold(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            isSaving ? null : () => _saveChanges(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConsts.blueColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          isSaving ? "Saving..." : "Save Changes",
                          style: AppStyles.bodyBold(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ));
  }

  Widget _buildLocationCard({
    required Key key,
    required ItineraryLocation location,
    required int index,
    required VoidCallback onRemove,
  }) {
    return Container(
      key: key,
      color: ColorConsts.kBackgroundColor,
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: ColorConsts.kBackgroundColor,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ColorConsts.kBodyTextColor),
          ),
          child: Stack(
            children: [
              // Drag handle
              Positioned(
                left: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Icon(
                    Icons.drag_handle,
                    color: Colors.grey[400],
                    size: 20,
                  ),
                ),
              ),

              Padding(
                  padding: const EdgeInsets.fromLTRB(40, 16, 45, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LocationCard(
                      location: location.location,
                      onTap: () {},
                      smallCard: true,
                    ),
                  )),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation() {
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
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              "Cancel",
              style: AppStyles.body(color: Colors.grey[400]!),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement delete itinerary functionality
              showSnackBar(
                  "Delete functionality to be implemented", false, context);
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
}
