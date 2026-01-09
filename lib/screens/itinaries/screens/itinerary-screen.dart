import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/screens/itinaries/controller/itinerary-controller.dart';
import 'package:shimmer/shimmer.dart';
import 'package:qap/backend/analytics.dart';

class ItineraryListScreen extends StatefulWidget {
  ItineraryListScreen({
    super.key,
  });

  @override
  State<ItineraryListScreen> createState() => _RecomendedLoggedInScreenState();
}

class _RecomendedLoggedInScreenState extends State<ItineraryListScreen> {
  int selectedCategoryIndex = 0;
  ItineraryController itineraryController = Get.put(ItineraryController());
  @override
  void initState() {
    // TODO: implement initState
    Analytics.trackPageView('/my-itineraries', 'My Itineraries');
    itineraryController.fetchItineraries();
    super.initState();
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    itineraryController.fetchItineraries();

    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hasItineraries = itineraryController.itineraries.isNotEmpty;
      return Scaffold(
        backgroundColor: Colors.black,
        floatingActionButton:
            hasItineraries ? _buildFloatingActionButtons(context) : null,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 16.0),
                child: _buildHeader(),
              ),
              // Itinerary List

              itineraryController.mapRecomendedLoading.value
                  ? Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: ColorConsts.blueColor,
                        ),
                      ),
                    )
                  : Expanded(
                      child: hasItineraries
                          ? SingleChildScrollView(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20.0),
                              child: Column(
                                children: _buildItineraryList(),
                              ),
                            )
                          : Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20.0),
                              child: _buildEmptyState(context),
                            ),
                    ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildHeader() {
    return Text(
      'My Itineraries',
      style: AppStyles.h20Bold(color: Colors.white),
    );
  }

  _buildItineraryList() {
    return itineraryController.itineraries
        .map(
          (item) => _buildItineraryCard(
            id: item.id,
            tripNumber: item.name,
            locations: item.locations.length.toString(),
            duration: item.duration.toString(),
            budget: item.budget,
            dateRange: item.dateCreated.toString(),
            imageUrl: item.locations.isEmpty
                ? ""
                : item.locations.first.location.images.isEmpty
                    ? ""
                    : item.locations.first.location.images
                        .where((e) => e.type == "image")
                        .first
                        .file!,
          ),
        )
        .toList();
  }

  Widget _buildItineraryCard({
    required int id,
    required String tripNumber,
    required String locations,
    required String duration,
    required String budget,
    required String dateRange,
    required String imageUrl,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
          onTap: () {
            Analytics.trackCustomEvent('itinerary_card_tap', 'navigation', metadata: {
              'itinerary_id': id,
              'itinerary_name': tripNumber,
              'location_count': locations,
              'duration': duration,
            });
            GoRouter.of(context).push(
                '/${AppRoutes.myItinerariesScreen}/${AppRoutes.viewItineraryScreen}/${id}');
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Image
                imageUrl == ""
                    ? Container(
                        width: 80,
                        decoration: BoxDecoration(
                          color: ColorConsts.kBodyTextColor,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        height: 80,
                        child: const Icon(
                          Icons.image,
                          color: ColorConsts.kCardsColor,
                          size: 50,
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          width: 90,
                          height: 90,
                          placeholder: (context, url) => Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              width: double.infinity,
                              height: 210,
                              color: Colors.grey[300],
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.image_not_supported,
                                size: 48, color: Colors.grey),
                          ),
                        ),
                      ),

                // Container(
                //     width: 80,
                //     height: 80,
                //     decoration: BoxDecoration(
                //         borderRadius: BorderRadius.circular(8),
                //         image: DecorationImage(
                //           image: AssetImage(imageUrl),
                //           fit: BoxFit.cover,
                //         )),
                //   ),
                const SizedBox(width: 16),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tripNumber,
                        style: AppStyles.bodyLargeBold(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${locations == "0" ? "No Location" : locations == "1" ? "$locations Location " : "$locations Locations"} | ${duration == "1" ? "1 Hour" : "$duration Hours"} |",
                        style: AppStyles.smallBody(Colors.grey[400]!),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Budget $budget",
                        style: AppStyles.smallBody(Colors.grey[400]!),
                      ),
                      const SizedBox(height: 8),
                      // Date button
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey[800],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          dateRange,
                          style: AppStyles.smallBody(Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )),
    );
  }

  Widget _buildFloatingActionButtons(context) {
    return FloatingActionButton(
      onPressed: () {
        Analytics.trackCustomEvent('itinerary_create_fab_click', 'navigation', metadata: {
          'source': 'floating_action_button',
        });
        GoRouter.of(context).go(
            '/${AppRoutes.myItinerariesScreen}/${AppRoutes.createItineraryScreen}');
      },
      backgroundColor: Colors.white,
      child: Icon(
        Icons.add,
        color: Colors.black,
        size: 24,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return InkWell(
      onTap: () {
        Analytics.trackCustomEvent('itinerary_create_empty_state_click', 'navigation', metadata: {
          'source': 'empty_state',
        });
        GoRouter.of(context).go(
            '/${AppRoutes.myItinerariesScreen}/${AppRoutes.createItineraryScreen}');
      },
      child: Center(
          child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[800]!),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.add,
              color: Colors.white,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              "No itineraries yet",
              style: AppStyles.bodyLargeBold(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              "Tap to create your first itinerary",
              textAlign: TextAlign.center,
              style: AppStyles.smallBody(Colors.grey[400]!),
            ),
            const SizedBox(height: 24),
          ],
        ),
      )),
    );
  }
}
