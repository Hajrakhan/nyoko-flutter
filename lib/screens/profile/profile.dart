import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/profile/widgets/edit.dart';
import 'package:nyoko/screens/profile/widgets/portfolio.dart';
import 'package:nyoko/screens/profile/widgets/profile.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  static const routeName = '/profile';
  ProfileScreen({super.key});
  int currentIndex = 3;
  @override
  Widget build(BuildContext context) {
    Future<ProfileModel> profile =
        Provider.of<ProfileP>(context, listen: false).getProfile();
    bool isVefiedPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    Provider.of<Portfolio_P>(context, listen: false).getPortfolioBe();
    return Scaffold(
        appBar: AppBar(
          backgroundColor: kBackgroundColor,
          elevation: 0,
          title: TopBar(
            title: 'NYOKO',
            logedIn: false,
          ),
        ),
        body: Container(
          color: kBackgroundColor,
          child: ContainedTabBarView(
            tabs: [
              const Tab(
                text: 'Profile',
              ),
              const Tab(
                text: 'Edit Profile',
              ),
              if (isVefiedPhotographer)
                const Tab(
                  text: 'Portfolio',
                ),
            ],
            tabBarProperties: TabBarProperties(
                height: 50,
                margin: const EdgeInsets.only(
                    bottom: 30, top: 20, left: 20, right: 20),
                background: Container(
                  decoration: const BoxDecoration(
                    color: kInputFieldColor,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
                indicatorColor: kSecondaryColor,
                labelColor: kSecondaryColor,
                unselectedLabelColor: Colors.white,
                indicatorSize: TabBarIndicatorSize.label),
            views: [
              ProfileShow(profile: profile),
              EditProfile(profile: profile),
              if (isVefiedPhotographer) PotfolioWidget(),
            ],
          ),
        ),
        bottomNavigationBar: isVefiedPhotographer
            ? AuthBottomBar(currentIndex: currentIndex)
            : BottomBar(
                currentIndex: currentIndex,
              ));
  }
}
