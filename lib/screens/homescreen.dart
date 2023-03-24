import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/bookings/map.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/search_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  const HomeScreen({Key? key}) : super(key: key);
  @override
  // ignore: library_private_types_in_public_api
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;
  TextEditingController controller = TextEditingController();
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  Future<FindAutocompletePredictionsResponse> predictions =
      // ignore: prefer_const_constructors
      Future.value(FindAutocompletePredictionsResponse([]));
  @override
  void initState() {
    super.initState();
    if (mounted) {
      Provider.of<Authentication>(context, listen: false)
          .verifyToken()
          .then((value) => {
                if (value != 200)
                  {
                    Provider.of<Authentication>(context, listen: false)
                        .refreshToken()
                        .then((value) => {
                              if (value != 200)
                                {
                                  Provider.of<Authentication>(context,
                                          listen: false)
                                      .logout()
                                }
                              else
                                {
                                  Provider.of<Authentication>(context,
                                          listen: false)
                                      .logout()
                                }
                            })
                  }
              });
    }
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
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    bool isloggedIn = Provider.of<Authentication>(context).isAuth;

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
        body: Container(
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
                            Navigator.of(context).pushNamed(
                              '/searched',
                              arguments: value,
                            ),
                          },
                      onChanged: (value) => {
                            if (value.isNotEmpty)
                              {
                                setState(() {
                                  predictions =
                                      places.findAutocompletePredictions(value);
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
                                  Navigator.of(context).pushNamed(
                                    '/searched',
                                    arguments: controller.text,
                                  );
                                },
                                child: ListTile(
                                  title:
                                      Text(predictionsUpdated[index].fullText),
                                ),
                              );
                            } else {
                              if (predictionsUpdated.isEmpty) {
                                return const SizedBox();
                              }

                              return GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => MapScreen(),
                                    ),
                                  );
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
                    future: predictions,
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
        bottomNavigationBar: isPhotographer && isloggedIn
            ? AuthBottomBar(currentIndex: 0)
            : BottomBar(
                currentIndex: 0,
              ));
  }
}
