import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-web.dart';
import 'package:nyoko/settings/profile/tabs/portfolio-tab.dart';
import 'package:nyoko/settings/profile/tabs/profile-tab-web.dart';

// ignore: must_be_immutable
class ProfileScreenWeb extends StatelessWidget {
  ProfileScreenWeb({super.key, this.currentIndex = 0});
  int? currentIndex;
  ProfileController profileController = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    double size = MediaQuery.of(context).size.width;
    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            return Scaffold(
                appBar: MyAppBar(),
                body: Container(
                  padding: EdgeInsets.only(
                      top: 30,
                      left: AlignmentConstants.getHorizontalPaddingWeb(context),
                      right:
                          AlignmentConstants.getHorizontalPaddingWeb(context)),
                  child: Obx(() {
                    if (profileController.isLoading.value == true) {
                      EasyLoading.show(status: 'Loading');
                      return SizedBox();
                    } else {
                      EasyLoading.dismiss();

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ContainedTabBarView(
                              key: profileController.key,
                              initialIndex: currentIndex!,
                              onChange: (index) {
                                profileController.error.value = "";
                                profileController.isError.value = false;
                                if (index == 1) {
                                  profileController.initializeController();
                                }
                              },
                              tabs: [
                                SizedBox(
                                  width:
                                      ProfileController().isVerifiedPhotographer
                                          ? size * 0.28
                                          : size * 0.4,
                                  child: const Tab(text: "Profile"),
                                ),
                                SizedBox(
                                  width:
                                      ProfileController().isVerifiedPhotographer
                                          ? size * 0.28
                                          : size * 0.4,
                                  child: const Tab(text: "Edit Profile"),
                                ),
                                if (ProfileController().isVerifiedPhotographer)
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.27,
                                    child: const Tab(
                                      text: 'Portfolio',
                                    ),
                                  ),
                              ],
                              tabBarProperties: TabBarPropertiesGet.app,
                              tabBarViewProperties: const TabBarViewProperties(
                                  physics: NeverScrollableScrollPhysics()),
                              views: [
                                ProfileShowWeb(),
                                SizedBox(
                                    width:
                                        MediaQuery.of(context).size.width * 0.3,
                                    child: EditProfileWeb()),
                                if (ProfileController().isVerifiedPhotographer)
                                  PotfolioWidget(
                                    isWeb: true,
                                  )
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                  }),
                ));
          } else {
            return BottomBarNew();
          }
        }));
  }
}
