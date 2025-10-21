import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/backend/itinerary-services.dart';
import 'package:nyoko/models/itineraries.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/screens/itinaries/screens/create-itinerary.dart';
import 'package:nyoko/screens/map-screens/widgets/location_card.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/not-used-screen/homescreen/models/mapLocation.dart';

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

  @override
  void initState() {
    super.initState();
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
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              "Cancel",
              style: AppStyles.body(color: Colors.grey[400]!),
            ),
          ),
          TextButton(
            onPressed: () {
              deleteItinerary(widget.itineraryId);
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

  Future<void> deleteItinerary(int itineraryId) async {
    try {
      final response = await ItineraryServices.deleteItinerary(
        itineraryId: itineraryId,
      );

      if (response.statusCode == 200) {
        showSnackBar("Itinerary deleted successfully", true, context);
      } else {
        showSnackBar("Failed to delete itinerary", false, context);
      }
    } catch (e) {
      showSnackBar("Error deleting itinerary: $e", false, context);
    } finally {}
  }

  void _navigateToEdit(context) {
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
                    onTap: () => context.pop(),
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
                    onTap: _handleDeleteItinerary,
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
                        onTap: () => setState(() => viewMode = 'list'),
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
                        onTap: () => setState(() => viewMode = 'map'),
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
          onTap: () =>
              setState(() => isPreferencesExpanded = !isPreferencesExpanded),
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
        const SizedBox(height: 10),
        _buildFilterButton(
          Icons.grid_view,
          itinerary!.categoryName,
          fullWidth: true,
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
              GoRouter.of(context).push('/location/${location.location.slug}');
            });
      },
    );
  }

  Widget _buildMapView() {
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
              Icons.map,
              color: Colors.grey[400],
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              "Map view coming soon",
              style: AppStyles.body(color: Colors.grey[400]!),
            ),
          ],
        ),
      ),
    );
  }
}
