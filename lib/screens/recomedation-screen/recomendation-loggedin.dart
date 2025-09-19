import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/screens/map-screens/controller/map_controller.dart';
import 'package:nyoko/not-used-screen/homescreen/models/mapLocation.dart';
import 'package:nyoko/screens/map-screens/widgets/location_card.dart';
import 'package:nyoko/splash/auth_controller.dart';

class RecomedationLoggedIn extends StatefulWidget {
  bool isWeb;
  RecomedationLoggedIn({super.key, this.isWeb = false});

  @override
  State<RecomedationLoggedIn> createState() => _RecomedationLoggedInState();
}

class _RecomedationLoggedInState extends State<RecomedationLoggedIn> {
  int selectedCategoryIndex = 0;
  MapController homeController = Get.put(MapController());
  @override
  void initState() {
    // TODO: implement initState
    homeController.fetchRecomededMapLocations();
    homeController.fetchLikedMapLocations();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.isWeb ? MyAppBar() : null,
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: widget.isWeb
              ? EdgeInsets.only(
                  top: 30,
                  left: MediaQuery.of(context).size.width * 0.07,
                  right: MediaQuery.of(context).size.width * 0.07)
              : const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),
              const SizedBox(height: 24),
              _buildRecommendedLocations(),
              const SizedBox(height: 32),
              // Saved Locations
              _buildSavedLocations(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return InkWell(
        onTap: () async {
          Get.find<AuthController>().isLoggedIn.value = false;
          await AuthController().logout(context);
        },
        child: Text(
          'Recommended Locations',
          style: AppStyles.h20Bold(color: Colors.white),
        ));
  }

  Widget _buildCategoryChips() {
    return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Obx(
          () => Row(
            children: List.generate(homeController.mapLocationCategories.length,
                (index) {
              final isSelected = selectedCategoryIndex == index;
              return Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCategoryIndex = index;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : Colors.transparent,
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.grey.shade600,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      homeController.mapLocationCategories[index].name ?? "",
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ));
  }

  Widget _buildRecommendedLocations() {
    return Obx(() => homeController.mapRecomendedLoading.value
        ? Container(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
                child: CircularProgressIndicator(
              color: ColorConsts.blueColor,
            )),
          )
        : widget.isWeb
            ? SizedBox(
                height: 800,
                child: GridView.builder(
                    itemCount: homeController
                        .recomendedLocations.value.locations!.length,
                    padding: const EdgeInsets.only(top: 10),
                    gridDelegate: //auto increase the main axis count
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 300,
                      childAspectRatio: 0.3,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                    ),
                    itemBuilder: (context, index) => LocationCard(
                        location: homeController
                            .recomendedLocations.value.locations![index],
                        smallCard: true,
                        onTap: () async {
                          GoRouter.of(context).go(
                              '/home/location/${homeController.recomendedLocations.value.locations![index].slug}');
                        })))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text(
                  //   'Recommended Locations',
                  //   style: AppStyles.bodyLargeBold(color: Colors.white),
                  // ),
                  // const SizedBox(height: 16),
                  ...homeController.recomendedLocations.value.locations!
                      .map((location) => LocationCard(
                            location: location,
                            onTap: () async {
                              GoRouter.of(context)
                                  .go('/home/location/${location.slug}');
                            },
                          )),
                ],
              ));
  }

  Widget _buildSavedLocations() {
    return Obx(() => homeController.mapSavedLoading.value
        ? SizedBox()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saved Locations',
                style: AppStyles.bodyLargeBold(color: Colors.white),
              ),
              const SizedBox(height: 16),
              if (homeController.likedLocations.isNotEmpty) ...[
                ...homeController.likedLocations.map(
                  (location) => LocationCard(
                    location: location,
                    onTap: () async {
                      GoRouter.of(context)
                          .go('/home/location/${location.slug}');
                    },
                  ),
                ),
              ] else
                const Center(
                  child: Text('No locations found'),
                ),
            ],
          ));
  }

  // Widget _buildLocationCard(ExploreLocation location) {
  //   return Container(
  //     margin: const EdgeInsets.only(bottom: 16),
  //     decoration: BoxDecoration(
  //       borderRadius: BorderRadius.circular(16),
  //       color: Colors.grey.shade900,
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withOpacity(0.3),
  //           blurRadius: 8,
  //           offset: const Offset(0, 4),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         // Image container
  //         Container(
  //           height: 200,
  //           width: double.infinity,
  //           decoration: BoxDecoration(
  //             borderRadius:
  //                 const BorderRadius.vertical(top: Radius.circular(16)),
  //             image: DecorationImage(
  //               image: AssetImage(location.imageUrl),
  //               fit: BoxFit.cover,
  //             ),
  //           ),
  //           child: Stack(
  //             children: [
  //               // Gradient overlay
  //               Container(
  //                 decoration: BoxDecoration(
  //                   borderRadius:
  //                       const BorderRadius.vertical(top: Radius.circular(16)),
  //                   gradient: LinearGradient(
  //                     begin: Alignment.topCenter,
  //                     end: Alignment.bottomCenter,
  //                     colors: [
  //                       Colors.transparent,
  //                       Colors.black.withOpacity(0.4),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //               // Heart icon
  //               Positioned(
  //                 top: 12,
  //                 right: 12,
  //                 child: GestureDetector(
  //                   onTap: () => _toggleFavorite(location),
  //                   child: Container(
  //                     padding: const EdgeInsets.all(8),
  //                     decoration: BoxDecoration(
  //                       color: Colors.black.withOpacity(0.5),
  //                       shape: BoxShape.circle,
  //                     ),
  //                     child: Icon(
  //                       location.isFavorite
  //                           ? Icons.favorite
  //                           : Icons.favorite_border,
  //                       color: location.isFavorite ? Colors.red : Colors.white,
  //                       size: 20,
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),

  //         // Content
  //         Padding(
  //           padding: const EdgeInsets.all(16),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 location.title,
  //                 style: AppStyles.bodyBold(color: Colors.white),
  //               ),
  //               const SizedBox(height: 4),
  //               Row(
  //                 children: [
  //                   const Icon(
  //                     Icons.location_on,
  //                     color: Colors.grey,
  //                     size: 16,
  //                   ),
  //                   const SizedBox(width: 4),
  //                   Text(
  //                     location.location,
  //                     style: AppStyles.body(color: Colors.grey),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
