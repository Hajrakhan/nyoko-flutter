import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/not-used-screen/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/not-used-screen/bookings/create-booking/widgets/select-location-screen.dart';
import 'package:nyoko/screens/map-screens/controller/map_controller.dart';
import 'package:nyoko/screens/recomedation-screen/recomendation-loggedin.dart';
import 'package:nyoko/screens/recomedation-screen/recomendation-loggedout.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:http/http.dart' as http;

class RecomedationScreen extends StatefulWidget {
  const RecomedationScreen({super.key});

  @override
  State<RecomedationScreen> createState() => _RecomedationScreenState();
}

class _RecomedationScreenState extends State<RecomedationScreen> {
  int currentStep = 1;
  bool isAuthenticated = false;
  MapController homeController = Get.put(MapController());
  AuthController authController = Get.find<AuthController>();

  // Selected images (max 5)
  List<XFile> selectedImages = [];
  @override
  void initState() {
    // TODO: implement initState
    homeController.getFilteredCatagories();
    isAuthenticated = authController.isUserLoggedIn;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isWeb = MediaQuery.of(context).size.width > 800;

    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        body: isAuthenticated
            ? RecomedationLoggedIn(isWeb: isWeb)
            : RecomedationScreenLoggedOut(isWeb: isWeb));
  }
}
