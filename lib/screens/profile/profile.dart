import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/tab_bar_properties.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/profile/widgets/edit.dart';
import 'package:nyoko/screens/profile/widgets/portfolio.dart';
import 'package:nyoko/screens/profile/widgets/profile.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class ProfileScreen extends StatelessWidget {
  static const routeName = 'profile';
  Function()? onPressed;
  ProfileScreen({super.key, this.onPressed});
  int currentIndex = 4;
  @override
  Widget build(BuildContext context) {
    Future<ProfileModel> profile =
        Provider.of<ProfileP>(context, listen: false).getProfile();
    bool isVefiedPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    Provider.of<Portfolio_P>(context, listen: false).getPortfolioBe();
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
            child:
                // FutureBuilder(
                //     future:
                //         Provider.of<ProfileP>(context, listen: false).getProfile(),
                //     builder: (context, snapshot) {
                //       if (snapshot.connectionState == ConnectionState.waiting) {
                //         EasyLoading.show(status: 'Loading');
                //         return SizedBox(
                //           width: MediaQuery.of(context).size.width * 9,
                //           height: MediaQuery.of(context).size.height * 0.8,
                //         );
                //       } else {
                //         EasyLoading.dismiss();
                // return
                ContainedTabBarView(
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
              tabBarProperties: tabBarProperties,
              views: [
                ProfileShow(profile: profile),
                EditProfile(
                  profile: profile,
                ),
                if (isVefiedPhotographer) const PotfolioWidget(),
              ],
              tabBarViewProperties: const TabBarViewProperties(),
            )
            //   }
            // }),
            ));
  }
}
