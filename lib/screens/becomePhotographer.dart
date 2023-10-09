// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class BecomePhotographerScreen extends StatefulWidget {
  static const String routeName = '/become-photographer';
  const BecomePhotographerScreen({super.key});

  @override
  State<BecomePhotographerScreen> createState() =>
      _BecomePhotographerScreenState();
}

class _BecomePhotographerScreenState extends State<BecomePhotographerScreen> {
  String? nationalId;
  String? policeClearance;
  String? portfolio;
  int idCardSize = 0;
  int policeClearanceSize = 0;
  int portfolioSize = 0;
  bool loading = false;
  @override
  Widget build(BuildContext context) {
    return loading
        ? const Scaffold(
            body: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SpinKitDoubleBounce(
                  color: kSecondaryColor,
                  size: 50.0,
                ),
                SizedBox(height: 20),
                Text(
                  'Uploading Documents',
                  style: TextStyle(
                    color: kSecondaryColor,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'This may take a while depending on your internet connection.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: kSecondaryColor,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          )
        : Scaffold(
            appBar: AppBar(
              title: TopBar(title: 'NYOKO', logedIn: true),
            ),
            body: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  headingCommon('Become a Photographer'),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'You are about to become a photographer on Nyoko. This means you will be able to receive booking request and earn money.You will need to upload your portfolio and other details.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Attach a clear copy of your ID card',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: buttonCustom(
                      title: nationalId == null
                          ? "National ID"
                          : "National ID Attached",
                      onPressed: () {
                        ImagePicker()
                            .pickImage(source: ImageSource.gallery)
                            .then((value) {
                          if (value != null) {
                            // size of X file in mb assigned to totalSi

                            setState(() {
                              nationalId = value.path;
                            });
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Attach police clearance certificate',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: buttonCustom(
                      title: policeClearance == null
                          ? "Police Clearance"
                          : "Police Clearance Attached",
                      onPressed: () {
                        ImagePicker()
                            .pickImage(source: ImageSource.gallery)
                            .then((value) {
                          if (value != null) {
                            setState(() {
                              policeClearance = value.path;
                            });
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Attach portfolio',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: buttonCustom(
                      title: portfolio == null
                          ? "Portfolio"
                          : "Portfolio Attached",
                      onPressed: () {
                        ImagePicker()
                            .pickImage(source: ImageSource.gallery)
                            .then((value) {
                          if (value != null) {
                            setState(() {
                              portfolio = value.path;
                            });
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'We will review your application and get back to you within 24 hours.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: buttonCustom(
                      title: "Submit",
                      onPressed: () {
                        if (nationalId == null ||
                            policeClearance == null ||
                            portfolio == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please attach all the required documents.',
                                style: TextStyle(
                                  color: kSecondaryColor,
                                  fontSize: 18,
                                ),
                              ),
                              backgroundColor: kAccentColor,
                            ),
                          );
                          return;
                        }
                        setState(() {
                          loading = true;
                        });

                        Provider.of<ProfileP>(context, listen: false)
                            .becomePhotographer(
                                nationalId!, policeClearance!, portfolio!)
                            .then((value) {
                          setState(() {
                            loading = false;
                          });
                          if (value == 201) {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => MessageScreen(
                                            args: ScreenArguments(
                                          title: 'Application Submitted',
                                          message:
                                              'Your application has been submitted. We will get back to you within 24 hours.',
                                          button: "Back to Home",
                                          route: HomeScreen(
                                            futurePredictions: Future.value(
                                                FindAutocompletePredictionsResponse(
                                                    [])),
                                          ),
                                        ))));
                          } else {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => MessageScreen(
                                            args: ScreenArguments(
                                          title: 'Application Failed',
                                          message:
                                              'Your application has failed. Please try again.',
                                          button: "Back to Home",
                                          route: HomeScreen(
                                            futurePredictions: Future.value(
                                                FindAutocompletePredictionsResponse(
                                                    [])),
                                          ),
                                        ))));
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}
