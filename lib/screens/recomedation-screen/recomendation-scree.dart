import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/screens/map-screens/controller/map_controller.dart';
import 'package:nyoko/screens/recomedation-screen/recomended-loggedin.dart';
import 'package:nyoko/screens/recomedation-screen/recomendation-loggedout.dart';
import 'package:nyoko/splash/auth_controller.dart';

class RecomedationScreen extends StatefulWidget {
  const RecomedationScreen({super.key});

  @override
  State<RecomedationScreen> createState() => _RecomedationScreenState();
}

class _RecomedationScreenState extends State<RecomedationScreen> {
  int currentStep = 1;
  bool isAuthenticated = false;
  MapController homeController = Get.put(MapController());

  // Selected images (max 5)
  List<XFile> selectedImages = [];
  @override
  void initState() {
    // TODO: implement initState
    homeController.getFilteredCatagories();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isWeb = MediaQuery.of(context).size.width > 800;

    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        body: Get.find<AuthController>().isLoggedIn.value
            ? RecomendedLoggedInScreen()
            : RecomedationScreenLoggedOut(isWeb: isWeb));
  }
}
