import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/settings/profile/tabs/portfolio-tab.dart';
import 'package:nyoko/settings/profile/tabs/profile-tab.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';

// ignore: must_be_immutable
class ProfileScreen extends StatelessWidget {
  Function()? onPressed;
  ProfileScreen({super.key, this.onPressed});
  int currentIndex = 1;
  ProfileController profileController = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    bool isVefiedPhotographer = profileController.isVerifiedPhotographer;
    return Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          centerTitle: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: backButton((context)),
        ),
        body: Container(
            padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding,
            ),
            color: ColorConsts.kBackgroundColor,
            child: Obx(() {
              if (profileController.isLoading.value == true) {
                EasyLoading.show(status: 'Loading');
                return SizedBox();
              } else {
                EasyLoading.dismiss();
                return ContainedTabBarView(
                  tabs: [
                    SizedBox(
                      width:
                          // isVefiedPhotographer
                          //     ?
                          MediaQuery.of(context).size.width * 0.29,
                      //     : MediaQuery.of(context).size.width * 0.44,
                      child: const Tab(
                        text: 'Profile',
                      ),
                    ),
                    SizedBox(
                      width:
                          // isVefiedPhotographer
                          //     ?
                          MediaQuery.of(context).size.width * 0.29,
                      //     : MediaQuery.of(context).size.width * 0.44,
                      child: const Tab(
                        text: 'Edit Profile',
                      ),
                    ),
                    // if (isVefiedPhotographer)
                    SizedBox(
                      width:
                          // isVefiedPhotographer
                          // ?
                          MediaQuery.of(context).size.width * 0.30,
                      //     : MediaQuery.of(context).size.width * 0.45,
                      child: const Tab(
                        text: 'Portfolio',
                      ),
                    ),
                  ],
                  tabBarProperties: tabBarProperties,
                  initialIndex: currentIndex,
                  onChange: (index) {
                    if (index == 1) {
                      profileController.error.value = "";
                      profileController.isError.value = false;

                      profileController.initializeController();
                    }
                  },
                  views: [
                    ProfileShow(),
                    EditProfile(),
                    // if (isVefiedPhotographer)
                    const PotfolioWidget(),
                  ],
                  tabBarViewProperties: const TabBarViewProperties(),
                );
              }
            })));
  }
}
