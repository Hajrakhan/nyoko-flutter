import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/bookings/search.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/widgets/search_bar.dart';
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
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  Future<FindAutocompletePredictionsResponse> predictions =
      // ignore: prefer_const_constructors
      Future.value(FindAutocompletePredictionsResponse([]));

//location service enabled or not
  Future<String> _getLocationInfo() async {
    LocationPermission permission = await Geolocator.checkPermission();
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return Future.error('Location services are disabled.');
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) {
        return Future.error(
            'Location permissions are permantly denied, we cannot request permissions.');
      }
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }
    // Get the current location
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low);

    // Use a reverse geocoding service to get the address information
    List<Placemark> placemarks =
        await placemarkFromCoordinates(position.latitude, position.longitude);

    // Print the city and country
    String city = placemarks.isNotEmpty ? placemarks[0].locality ?? '' : '';
    String country = placemarks.isNotEmpty ? placemarks[0].country ?? '' : '';
    print('City: $city, Country: $country');

    return '$city, $country';
  }

  @override
  void initState() {
    //if you didnt allowed the Location permission then ask for it
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
      body: InkWell(
        onTap: () => FocusScope.of(context).unfocus(),
        child: FutureBuilder(
            future: _getLocationInfo(),
            builder: (context, snapshot) {
              //show shimmer if location is not fetched
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Shimmer.fromColors(
                  baseColor: ColorConsts.kBackgroundColor,
                  highlightColor: ColorConsts.kCardsColor,
                  child: Column(children: [
                    Container(
                      height: 50,
                      width: double.infinity,
                      color: Colors.white,
                    ),
                  ]),
                );
              }
              controller.text = snapshot.data ?? '';
              return Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AlignmentConstants.horizontalPadding,
                    vertical: AlignmentConstants.topPadding),
                child: SingleChildScrollView(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        searchBar(context,
                            controller: controller,
                            inSubmit: (value) => {
                                  PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      screen: SearcedScreen(value),
                                      withNavBar: true,
                                      pageTransitionAnimation:
                                          PageTransitionAnimation.cupertino)
                                },
                            onChanged: (value) => {
                                  if (value.isNotEmpty)
                                    {
                                      setState(() {
                                        predictions = places
                                            .findAutocompletePredictions(value);
                                      })
                                    },
                                  if (value.isEmpty)
                                    {
                                      setState(() {
                                        predictions = Future.value(
                                            const FindAutocompletePredictionsResponse(
                                                []));
                                      })
                                    }
                                }),
                        FutureBuilder(
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              final predictionsUpdated =
                                  snapshot.data!.predictions.take(3).toList();
                              return ListView.builder(
                                shrinkWrap: true,
                                itemCount: predictionsUpdated.length + 1,
                                itemBuilder: (context, index) {
                                  if (index < predictionsUpdated.length) {
                                    return GestureDetector(
                                      onTap: () {
                                        controller.text =
                                            predictionsUpdated[index].fullText;
                                        setState(() {
                                          predictions = Future.value(
                                            const FindAutocompletePredictionsResponse(
                                                []),
                                          );
                                        });
                                        PersistentNavBarNavigator.pushNewScreen(
                                            context,
                                            screen: SearcedScreen(
                                                predictionsUpdated[index]
                                                    .fullText),
                                            withNavBar: true,
                                            pageTransitionAnimation:
                                                PageTransitionAnimation
                                                    .cupertino);
                                      },
                                      child: ListTile(
                                        title: Text(
                                            predictionsUpdated[index].fullText),
                                      ),
                                    );
                                  } else {
                                    if (predictionsUpdated.isEmpty ||
                                        controller.text.isEmpty) {
                                      return const SizedBox();
                                    }
                                  }
                                  return null;
                                },
                              );
                            } else {
                              return const SizedBox();
                            }
                          },
                          future: predictions,
                        ),
                        const SizedBox(
                          height: 30,
                        ),
                        const Text(
                          'Find a professional  photographer in Qatar',
                          style: TextStyle(
                            color: ColorConsts.kTextColor,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            fontFamily: kFontFamily,
                            letterSpacing: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ]),
                ),
              );
            }),
      ),
    );
  }
}
