import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/backend/itinerary-services.dart';
import 'package:qap/backend/search.dart';
import 'package:qap/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:qap/not-used-screen/homescreen/models/mapLocation.dart';
import 'package:qap/screens/map-screens/controller/map_controller.dart';
import 'package:qap/backend/analytics.dart';

enum LocationPickerPurpose { addToItinerary, markVisited }

class LocationPickerModal extends StatefulWidget {
  final int? itineraryId;
  final VoidCallback onLocationAdded;
  final LocationPickerPurpose purpose;

  const LocationPickerModal({
    super.key,
    required this.onLocationAdded,
    this.itineraryId,
    this.purpose = LocationPickerPurpose.addToItinerary,
  });

  @override
  State<LocationPickerModal> createState() => _LocationPickerModalState();
}

class _LocationPickerModalState extends State<LocationPickerModal> {
  bool isLoading = false;
  MapController mapController = Get.find<MapController>();
  List<ExploreLocation> locations = [];
  List<ExploreLocation> filteredLocations = [];
  String searchQuery = '';
  final SearchData _searchData = SearchData();

  @override
  void initState() {
    super.initState();
    Analytics.trackCustomEvent('location_picker_modal_open', 'other',
        metadata: {
          'itinerary_id': widget.itineraryId,
          'purpose': widget.purpose.toString(),
        });
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    try {
      setState(() => isLoading = true);

      // Load locations from map controller
      await mapController.getFilteredCatagories();
      await mapController.fetchMapLocations(
        "",
        categoryId: "",
      );
      setState(() {
        locations = mapController.mapLocations;
        filteredLocations = locations;
      });
    } catch (e) {
      showSnackBar("Error loading locations: $e", false, context);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _filterLocations(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        filteredLocations = locations;
      } else {
        filteredLocations = locations.where((location) {
          return location.name.toLowerCase().contains(query.toLowerCase()) ||
              (location.address?.toLowerCase().contains(query.toLowerCase()) ??
                  false);
        }).toList();
      }
    });
  }

  Future<void> _handleLocationSelection(ExploreLocation location) async {
    try {
      setState(() => isLoading = true);

      if (widget.purpose == LocationPickerPurpose.markVisited) {
        final success =
            await _searchData.markLocationVisited(location.id.toString());
        if (success) {
          Analytics.trackCustomEvent('location_mark_visited_success', 'other',
              metadata: {
                'location_id': location.id,
                'location_name': location.name,
                'source': 'location_picker_modal',
              });
          showSnackBar("Location marked as visited", true, context);
          widget.onLocationAdded();
        } else {
          Analytics.trackCustomEvent('location_mark_visited_failure', 'other',
              metadata: {
                'location_id': location.id,
                'source': 'location_picker_modal',
              });
          showSnackBar("Failed to mark visited", false, context);
        }
        return;
      }

      if (widget.itineraryId == null) {
        showSnackBar("Itinerary not found", false, context);
        return;
      }

      final response = await ItineraryServices.addLocationToItinerary(
        itineraryId: widget.itineraryId!,
        locationId: int.parse(location.id),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        Analytics.trackCustomEvent('itinerary_location_add_success', 'other',
            metadata: {
              'itinerary_id': widget.itineraryId,
              'location_id': location.id,
              'location_name': location.name,
            });
        showSnackBar("Location added successfully", true, context);
        widget.onLocationAdded();
      } else if (data['error'].isNotEmpty) {
        Analytics.trackCustomEvent('itinerary_location_add_failure', 'other',
            metadata: {
              'itinerary_id': widget.itineraryId,
              'location_id': location.id,
              'error': data['error'].toString(),
            });
        showSnackBar(data['error'].toString(), false, context);
      } else {
        Analytics.trackCustomEvent('itinerary_location_add_failure', 'other',
            metadata: {
              'itinerary_id': widget.itineraryId,
              'location_id': location.id,
            });
        showSnackBar("Failed to add location", false, context);
      }
    } catch (e) {
      showSnackBar("Error processing location: $e", false, context);
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: ColorConsts.kBackgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding:
                  const EdgeInsets.all(AlignmentConstants.horizontalPadding),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey[800]!),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    "Add Location",
                    style: AppStyles.h20Bold(color: Colors.white),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      Analytics.trackCustomEvent(
                          'location_picker_modal_close', 'other',
                          metadata: {
                            'itinerary_id': widget.itineraryId,
                            'action': 'close_button',
                          });
                      Navigator.of(context).pop();
                    },
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar
            Container(
              padding:
                  const EdgeInsets.all(AlignmentConstants.horizontalPadding),
              child: TextField(
                onChanged: (value) {
                  Analytics.trackCustomEvent('location_picker_search', 'search',
                      metadata: {
                        'itinerary_id': widget.itineraryId,
                        'query_length': value.length,
                      });
                  _filterLocations(value);
                },
                style: AppStyles.body(color: Colors.white),
                decoration: InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  hintText: "Search Location",
                  hintStyle:
                      AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
                  prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                  filled: true,
                  fillColor: Colors.grey[900],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[700]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[700]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: ColorConsts.blueColor),
                  ),
                ),
              ),
            ),
            // Location List
            Expanded(
              child: isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Loading locations...",
                            style: AppStyles.body(
                                color: ColorConsts.kBodyTextColor),
                          ),
                        ],
                      ),
                    )
                  : filteredLocations.isEmpty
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
                                searchQuery.isEmpty
                                    ? "No locations available"
                                    : "No locations found for '$searchQuery'",
                                style: AppStyles.body(color: Colors.grey[400]!),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AlignmentConstants.horizontalPadding),
                          itemCount: filteredLocations.length,
                          itemBuilder: (context1, index) {
                            final location = filteredLocations[index];
                            return _buildLocationItem(location, context);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationItem(ExploreLocation location, context) {
    return Container(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleLocationSelection(location),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              // color: Colors.grey[900],
              border: Border(bottom: BorderSide(color: Colors.grey[700]!)),
            ),
            child: Row(
              children: [
                // Location image placeholder
                const Icon(
                  Icons.location_on,
                  color: Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 16),

                // Location details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        location.name,
                        style: AppStyles.smallBodyBold(Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        location.address ?? '',
                        style: AppStyles.h10(color: Colors.grey[400]!),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Add button
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ColorConsts.blueColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
