import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/screens/itinaries/screens/create-itinerary.dart';
import 'package:nyoko/screens/map-screens/controller/map_controller.dart';
import 'package:nyoko/screens/itinaries/screens/itinerary-screen.dart';
import 'package:nyoko/splash/auth_controller.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _RecomedationScreenState();
}

class _RecomedationScreenState extends State<ItineraryScreen> {
  int currentStep = 1;
  bool isAuthenticated = false;
  MapController homeController = Get.put(MapController());

  // Selected images (max 5)
  List<XFile> selectedImages = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        body: Get.find<AuthController>().isLoggedIn.value
            ? ItineraryListScreen()
            : CreateItineraryScreen());
  }
}
