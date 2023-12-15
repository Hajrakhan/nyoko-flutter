import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/search.dart';
import 'package:nyoko/screens/bookings/widgets/searchedusr.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/widgets/search_bar.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = 'home';
  const HomeScreen({Key? key}) : super(key: key);
  @override
  // ignore: library_private_types_in_public_api
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;
  bool serviceEnabled = false;
  TextEditingController controller = TextEditingController();

//location service enabled or not
  Future<String> _getLocationInfo() async {
    try {
      var status = await Permission.location.status;
      if (status.isDenied) {
        await Permission.location.request();
      }

      serviceEnabled = await Permission.location.serviceStatus.isEnabled;
      if (!serviceEnabled && status.isDenied) {
        //show a popup to enable location
        return 'Doha, Qatar';
      }

      if (serviceEnabled) {
        final currentLocation = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
        ).timeout(const Duration(
            seconds: 30)); // Adjust the timeout duration as needed.

        final address = await GeocodingPlatform.instance
            .placemarkFromCoordinates(
                currentLocation.latitude, currentLocation.longitude)
            .timeout(const Duration(
                seconds: 10)); // Adjust the timeout duration as needed.

        return '${address.first.locality}, ${address.first.country}';
      } else {
        return 'Doha, Qatar';
      }
    } catch (e) {
      // Handle exceptions (e.g., TimeoutException) appropriately
      return 'Doha, Qatar';
    }
  }

  @override
  void initState() {
    //if you didnt allowed the Location permission then ask for it
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // clear the searched list
    //if role is photographer then navigate to photographer home screen
    bool ispr = Provider.of<ProfileP>(context, listen: false).isPhotographer();
    if (ispr) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()));
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConsts.kBackgroundColor,
      body: FutureBuilder(
        future: _getLocationInfo(),
        builder: (context, snapshot) {
          //show shimmer if location is not fetched
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Shimmer.fromColors(
              baseColor: ColorConsts.kBackgroundColor,
              highlightColor: ColorConsts.kCardsColor,
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                },
                child: Column(
                  children: [
                    const SizedBox(
                      height: 50,
                      width: double.infinity,
                    ),
                    //search bar like skeleton
                    Container(
                      height: 70,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AlignmentConstants.horizontalPadding,
                      ),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: ColorConsts.kCardsColor,
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          controller.text = snapshot.data ?? '';
          return Container(
            padding: const EdgeInsets.only(
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding,
                top: AlignmentConstants.topPadding),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  searchBar(
                    context,
                    controller: controller,
                    hintText: 'Search Location',
                    inSubmit: (value) => {
                      controller.text = value,
                      PersistentNavBarNavigator.pushNewScreen(context,
                          screen: SearcedScreen(value),
                          withNavBar: true,
                          pageTransitionAnimation:
                              PageTransitionAnimation.cupertino)
                    },
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                  if (snapshot.data != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Photographers in ${controller.text}',
                          style: const TextStyle(
                            color: ColorConsts.kTextColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            fontFamily: kFontFamily,
                            letterSpacing: 1,
                          ),
                        ),
                        FutureBuilder(
                          future: Provider.of<SearchP>(context, listen: false)
                              .getInyourAO(controller.text),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Shimmer.fromColors(
                                baseColor: ColorConsts.kBackgroundColor,
                                highlightColor: ColorConsts.kCardsColor,
                                child: Column(
                                  children: [
                                    //search bar like skeleton
                                    Container(
                                      height: 70,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: AlignmentConstants
                                            .horizontalPadding,
                                      ),
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kCardsColor,
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    Container(
                                      height: 200,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kCardsColor,
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    Container(
                                      height: 200,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kCardsColor,
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    Container(
                                      height: 200,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kCardsColor,
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return Consumer<SearchP>(
                              builder: (context, SearchP searched, child) {
                                if (searched.inyourAO.isEmpty) {
                                  return Container(
                                    height: 200,
                                    margin: const EdgeInsets.symmetric(
                                      vertical: AlignmentConstants.topPadding,
                                    ),
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    decoration: BoxDecoration(
                                      color: ColorConsts.kCardsColor,
                                      borderRadius: BorderRadius.circular(
                                          AlignmentConstants.borderRadius),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'We could not find any photographers in your area',
                                        style: TextStyle(
                                          color: ColorConsts.kBodyTextColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: kFontFamily,
                                          letterSpacing: 1.2,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  );
                                }
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    searched.loading
                                        ? Shimmer.fromColors(
                                            baseColor: Colors.black,
                                            highlightColor: Colors.grey,
                                            child: Column(
                                              children: [
                                                Container(
                                                  margin: const EdgeInsets
                                                      .symmetric(vertical: 10),
                                                  height: 250,
                                                  width: double.infinity,
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      color: ColorConsts
                                                          .kCardsColor),
                                                ),
                                                const SizedBox(
                                                  height: 10,
                                                ),
                                                Container(
                                                  margin: const EdgeInsets
                                                      .symmetric(vertical: 10),
                                                  height: 250,
                                                  width: double.infinity,
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      color: ColorConsts
                                                          .kCardsColor),
                                                ),
                                              ],
                                            ))
                                        : ListView.builder(
                                            shrinkWrap: true,
                                            clipBehavior: Clip.none,
                                            padding: const EdgeInsets.only(
                                                bottom: 20, top: 20),
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: searched.inyourAO.length,
                                            itemBuilder: (context, index) {
                                              return SearchedUser(
                                                searched:
                                                    searched.inyourAO[index],
                                                selectedsDate: DateTime.now(),
                                                selectedeDate: DateTime.now(),
                                                location: controller.text,
                                              );
                                            },
                                          ),
                                  ],
                                );
                              },
                            );
                          },
                        )
                      ],
                    ),
                  if (snapshot.data == null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Photographers in Doha, Qatar',
                          style: TextStyle(
                            color: ColorConsts.kTextColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            fontFamily: kFontFamily,
                            letterSpacing: 1,
                          ),
                        ),
                        FutureBuilder(
                          future: Provider.of<SearchP>(context, listen: false)
                              .getInyourAO('Doha, Qatar'),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Shimmer.fromColors(
                                baseColor: ColorConsts.kBackgroundColor,
                                highlightColor: ColorConsts.kCardsColor,
                                child: Column(
                                  children: [
                                    //search bar like skeleton
                                    Container(
                                      height: 70,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: AlignmentConstants
                                            .horizontalPadding,
                                      ),
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kCardsColor,
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    Container(
                                      height: 200,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kCardsColor,
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    Container(
                                      height: 200,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kCardsColor,
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    Container(
                                      height: 200,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kCardsColor,
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return Consumer<SearchP>(
                              builder: (context, SearchP searched, child) {
                                if (searched.inyourAO.isEmpty) {
                                  return Container(
                                    height: 200,
                                    margin: const EdgeInsets.symmetric(
                                      vertical: AlignmentConstants.topPadding,
                                    ),
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    decoration: BoxDecoration(
                                      color: ColorConsts.kCardsColor,
                                      borderRadius: BorderRadius.circular(
                                          AlignmentConstants.borderRadius),
                                    ),
                                    child: const Column(
                                      children: [
                                        Text(
                                          'We could not find any photographers in your area',
                                          style: TextStyle(
                                            color: ColorConsts.kBodyTextColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: kFontFamily,
                                            letterSpacing: 1.2,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        // show from Doha, Qatar
                                        Text(
                                          'Showing photographers from Doha, Qatar',
                                          style: TextStyle(
                                            color: ColorConsts.kBodyTextColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: kFontFamily,
                                            letterSpacing: 1.2,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  );
                                }
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    searched.loading
                                        ? Shimmer.fromColors(
                                            baseColor: Colors.black,
                                            highlightColor: Colors.grey,
                                            child: Column(
                                              children: [
                                                Container(
                                                  margin: const EdgeInsets
                                                      .symmetric(vertical: 10),
                                                  height: 250,
                                                  width: double.infinity,
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      color: ColorConsts
                                                          .kCardsColor),
                                                ),
                                                const SizedBox(
                                                  height: 10,
                                                ),
                                                Container(
                                                  margin: const EdgeInsets
                                                      .symmetric(vertical: 10),
                                                  height: 250,
                                                  width: double.infinity,
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      color: ColorConsts
                                                          .kCardsColor),
                                                ),
                                              ],
                                            ))
                                        : ListView.builder(
                                            shrinkWrap: true,
                                            clipBehavior: Clip.none,
                                            padding: const EdgeInsets.only(
                                                bottom: 20, top: 20),
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: searched.inyourAO.length,
                                            itemBuilder: (context, index) {
                                              return SearchedUser(
                                                searched:
                                                    searched.inyourAO[index],
                                                selectedsDate: DateTime.now(),
                                                selectedeDate: DateTime.now(),
                                                location: controller.text,
                                              );
                                            },
                                          ),
                                  ],
                                );
                              },
                            );
                          },
                        )
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
