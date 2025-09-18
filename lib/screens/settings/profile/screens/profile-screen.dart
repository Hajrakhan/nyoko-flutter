import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/screens/settings/profile/screens/profile-screen-app.dart';
import 'package:nyoko/screens/settings/profile/screens/profile-screen-web.dart';

// ignore: must_be_immutable
class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key, this.currentIndex = 0});
  int? currentIndex;
  ProfileController profileController = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return ProfileScreenWeb(
          currentIndex: currentIndex,
        );
      } else {
        return ProfileScreenApp(
          currentIndex: currentIndex,
        );
      }
    });
  }
}
