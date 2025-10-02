import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/screens/map-screens/controller/map_controller.dart';
import 'package:nyoko/screens/map-screens/widgets/location_card.dart';
import 'package:nyoko/splash/auth_controller.dart';

class RecomendedLoggedInScreen extends StatefulWidget {
  RecomendedLoggedInScreen({
    super.key,
  });

  @override
  State<RecomendedLoggedInScreen> createState() =>
      _RecomendedLoggedInScreenState();
}

class _RecomendedLoggedInScreenState extends State<RecomendedLoggedInScreen> {
  int selectedCategoryIndex = 0;
  MapController homeController = Get.put(MapController());
  @override
  void initState() {
    // TODO: implement initState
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
              _buildHeader(),
              const SizedBox(height: 24),
              _buildRecommendedLocations(),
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
          'Recomended Locations',
          style: AppStyles.h20Bold(color: Colors.white),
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
                              GoRouter.of(context)
                                  .go('/home/location/${location.slug}');
                            },
                          )),
                ],
              ));
  }

  Widget notFound() {
    return Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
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
}
