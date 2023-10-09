import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/bookings/map.dart';
import 'package:nyoko/screens/bookings/search.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/widgets/search_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  Future<FindAutocompletePredictionsResponse?> futurePredictions;
  // ignore: prefer_const_constructors

  HomeScreen({Key? key, required this.futurePredictions}) : super(key: key);
  @override
  // ignore: library_private_types_in_public_api
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;
  TextEditingController controller = TextEditingController();
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  // Future<FindAutocompletePredictionsResponse> predictions =
  //     // ignore: prefer_const_constructors
  //     Future.value(FindAutocompletePredictionsResponse([]));
  @override
  void initState() {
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
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 0,
        title: TopBar(
          title: 'NYOKO',
          logedIn: false,
        ),
      ),
      body: InkWell(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 30,
                  ),
                  searchBar(context,
                      controller: controller,
                      inSubmit: (value) => {
                            PersistentNavBarNavigator.pushNewScreen(context,
                                screen: SearcedScreen(value),
                                withNavBar: true,
                                pageTransitionAnimation:
                                    PageTransitionAnimation.cupertino)
                          },
                      onChanged: (value) => {
                            if (value.isNotEmpty)
                              {
                                setState(() {
                                  widget.futurePredictions =
                                      places.findAutocompletePredictions(value);
                                })
                              },
                            if (value.isEmpty)
                              {
                                setState(() {
                                  widget.futurePredictions = Future.value(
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
                                    widget.futurePredictions = Future.value(
                                      const FindAutocompletePredictionsResponse(
                                          []),
                                    );
                                  });
                                  PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      screen: SearcedScreen(
                                          predictionsUpdated[index].fullText),
                                      withNavBar: true,
                                      pageTransitionAnimation:
                                          PageTransitionAnimation.cupertino);
                                },
                                child: ListTile(
                                  title:
                                      Text(predictionsUpdated[index].fullText),
                                ),
                              );
                            } else {
                              if (predictionsUpdated.isEmpty ||
                                  controller.text.isEmpty) {
                                return const SizedBox();
                              }

                              return GestureDetector(
                                onTap: () {
                                  PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      screen: const MapScreen(),
                                      withNavBar: false,
                                      pageTransitionAnimation:
                                          PageTransitionAnimation.cupertino);
                                },
                                child: const ListTile(
                                  trailing: Icon(Icons.map, color: kTextColor),
                                  title: Text('Select on map'),
                                ),
                              );
                            }
                          },
                        );
                      } else {
                        return const SizedBox();
                      }
                    },
                    future: widget.futurePredictions,
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                  const Text(
                    'Find a professional  photographer in Qatar',
                    style: TextStyle(
                      color: kTextColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      fontFamily: kFontFamily,
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ]),
          ),
        ),
      ),
    );
  }
}
