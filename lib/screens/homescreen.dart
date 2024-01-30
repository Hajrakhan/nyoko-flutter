import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/widgets/searchedusr.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/widgets/search_bar.dart';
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
  TextEditingController controller = TextEditingController();

//location service enabled or not
  Future<String> _getLocationInfo() async {
    try {
      return 'Qatar';
    } catch (e) {
      return 'Doha, Qatar';
    }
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
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding,
              top: AlignmentConstants.topPadding),
          child: Column(
            children: [
              searchBar(
                context,
                controller: controller,
                hintText: 'Search Location',
                inSubmit: (value) async => {
                  // controller.text = value,
                  await GoRouter.of(context).push('/searched/$value'),
                  setState(() {})
                },
              ),
              FutureBuilder(
                future: _getLocationInfo(),
                builder: (context, snapshot) {
                  controller.text = snapshot.data ?? '';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                              future:
                                  Provider.of<SearchP>(context, listen: false)
                                      .getInyourAO(controller.text),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return lazyLoading();
                                }
                                return Consumer<SearchP>(
                                  builder: (context, SearchP searched, child) {
                                    if (searched.inyourAO.isEmpty) {
                                      return Container(
                                        height: 200,
                                        margin: const EdgeInsets.symmetric(
                                          vertical:
                                              AlignmentConstants.topPadding,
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        ListView.builder(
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
                              future:
                                  Provider.of<SearchP>(context, listen: false)
                                      .getInyourAO('Doha, Qatar'),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return lazyLoading();
                                }

                                return Consumer<SearchP>(
                                  builder: (context, SearchP searched, child) {
                                    if (searched.inyourAO.isEmpty) {
                                      return Container(
                                        height: 200,
                                        margin: const EdgeInsets.symmetric(
                                          vertical:
                                              AlignmentConstants.topPadding,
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
                                                color:
                                                    ColorConsts.kBodyTextColor,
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
                                                color:
                                                    ColorConsts.kBodyTextColor,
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        ListView.builder(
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
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget lazyLoading() => Shimmer.fromColors(
        baseColor: ColorConsts.kBackgroundColor,
        highlightColor: ColorConsts.kCardsColor,
        child: Column(
          children: [
            //search bar like skeleton
            Container(
              margin: const EdgeInsets.symmetric(
                vertical: AlignmentConstants.spaceBetweenCards,
              ),
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(
                vertical: AlignmentConstants.spaceBetweenCards,
              ),
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
          ],
        ),
      );
}
