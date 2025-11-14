import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qpc/Utils/consts/app_styles.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/Utils/consts/routes.dart';
import 'package:qpc/Utils/navigation/web-app-bar.dart';
import 'package:qpc/screens/map-screens/controller/map_controller.dart';
import 'package:qpc/not-used-screen/homescreen/models/mapLocation.dart';
import 'package:qpc/screens/map-screens/widgets/location_card.dart';
import 'package:qpc/splash/auth_controller.dart';

class SavedLocationsScreen extends StatefulWidget {
  SavedLocationsScreen({
    super.key,
  });

  @override
  State<SavedLocationsScreen> createState() => _SavedLocationsScreenState();
}

class _SavedLocationsScreenState extends State<SavedLocationsScreen> {
  int selectedCategoryIndex = 0;
  MapController homeController = Get.put(MapController());
  @override
  void initState() {
    // TODO: implement initState
    homeController.fetchLikedMapLocations();
    homeController.fetchRecomededMapLocations();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader('Saved Locations'),
              const SizedBox(height: 22),

              _buildSavedLocations(),

              const SizedBox(height: 10),

              _buildHeader('Recomended Locations'),
              const SizedBox(height: 24),
              _buildRecommendedLocations(),
            ],
          ),
        ),
      ),
    );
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
        : homeController.recomendedLocations.value.locations == null
            ? notFound()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (homeController
                      .recomendedLocations.value.locations!.isEmpty)
                    notFound(),
                  // const SizedBox(height: 16),
                  ...homeController.recomendedLocations.value.locations!
                      .map((location) => LocationCard(
                            location: location,
                            onTap: () async {
                              GoRouter.of(context).go(
                                  '/${AppRoutes.savedLocationScreen}/location/${location.slug}');
                            },
                          )),
                ],
              ));
  }

  Widget notFound() {
    return Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.3,
        child: Padding(
            padding: EdgeInsets.symmetric(vertical: 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 46,
                  color: Colors.white,
                ),
                const SizedBox(height: 16),
                Text(
                  'No Recommended Locations',
                  style: AppStyles.bodyBold(),
                ),
                const SizedBox(height: 16),
                Text(
                  ' Complete your interests to get personalized recommendations',
                  style: AppStyles.smallBody(ColorConsts.kBodyTextColor),
                  textAlign: TextAlign.center,
                ),
              ],
            )));
  }

  Widget _buildHeader(String s1) {
    return InkWell(
        onTap: () async {
          Get.find<AuthController>().isLoggedIn.value = false;
          await AuthController().logout(context);
        },
        child: Text(
          s1,
          style: AppStyles.h20Bold(color: Colors.white),
        ));
  }

  Widget _buildSavedLocations() {
    return Obx(() => homeController.mapSavedLoading.value
        ? Container(
            height: MediaQuery.of(context).size.height * 0.2,
            child: Center(
                child: CircularProgressIndicator(
              color: ColorConsts.blueColor,
            )),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (homeController.likedLocations.isEmpty)
                Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: 120,
                  child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 40,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Saved Locations Found',
                            style: AppStyles.mediumBody(),
                          ),
                        ],
                      )),
                ),
              ...homeController.likedLocations.reversed
                  .map((location) => LocationCard(
                        location: location,
                        onTap: () async {
                          GoRouter.of(context).go(
                              '/${AppRoutes.savedLocationScreen}/location/${location.slug}?place_id=${location.googlePlacesId}');
                        },
                      )),
            ],
          ));
  }
}
