import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/settings/profile/tabs/portfolio-tab.dart';
import 'package:nyoko/settings/profile/tabs/profile-tab.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/splash/auth_controller.dart';

// ignore: must_be_immutable
class ProfileScreenApp extends StatelessWidget {
  ProfileScreenApp({super.key, this.currentIndex = 0});
  int? currentIndex;
  ProfileController profileController = Get.find();
  final GlobalKey<ContainedTabBarViewState> _key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    bool isVefiedPhotographer = AuthController().isVerifiedPhotographer;
    return Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: ReusedWidgets.headingWidget(
            'Profile',
          ),
          centerTitle: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: backButton((context)),
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Row(
                children: [
                  backButton(context),
                  const SizedBox(
                    height: 10,
                  ),
                  ReusedWidgets.headingWidget(
                    'Profile',
                  ),
                ],
              ),
            ),
            Container(
                height: MediaQuery.of(context).size.height * 0.88,
                padding: const EdgeInsets.only(
                  left: AlignmentConstants.horizontalPadding,
                  right: AlignmentConstants.horizontalPadding,
                ),
                color: ColorConsts.kBackgroundColor,
                child: Obx(() {
                  if (profileController.isLoading.value == true) {
                    EasyLoading.show(status: 'Loading');
                    return const SizedBox();
                  } else {
                    EasyLoading.dismiss();

                    return ContainedTabBarView(
                      tabs: [
                        SizedBox(
                          width: isVefiedPhotographer
                              ? MediaQuery.of(context).size.width * 0.29
                              : MediaQuery.of(context).size.width * 0.44,
                          child: const Tab(
                            text: 'Profile',
                          ),
                        ),
                        SizedBox(
                          width: isVefiedPhotographer
                              ? MediaQuery.of(context).size.width * 0.29
                              : MediaQuery.of(context).size.width * 0.44,
                          child: const Tab(
                            text: 'Edit Profile',
                          ),
                        ),
                        if (isVefiedPhotographer)
                          SizedBox(
                            width: isVefiedPhotographer
                                ? MediaQuery.of(context).size.width * 0.30
                                : MediaQuery.of(context).size.width * 0.45,
                            child: const Tab(
                              text: 'Portfolio',
                            ),
                          ),
                      ],
                      tabBarProperties: TabBarPropertiesGet.app,
                      initialIndex: currentIndex!,
                      onChange: (index) {
                        profileController.error.value = "";
                        profileController.isError.value = false;
                        if (index == 1) {
                          profileController.initializeController();
                        }
                      },
                      views: [
                        ProfileShow(),
                        EditProfile(
                          onPressed: () {
                            _key.currentState!.previous();
                          },
                        ),
                        if (isVefiedPhotographer)
                          PotfolioWidget(
                            isWeb: false,
                          ),
                      ],
                      tabBarViewProperties: const TabBarViewProperties(),
                    );
                  }
                })),
          ],
        ));
  }
}
