import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:provider/provider.dart';

class BottomBar extends StatelessWidget {
  final int currentIndex;

  const BottomBar({Key? key, required this.currentIndex}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isLogedIn = false;
    isLogedIn = Provider.of<Authentication>(context).isAuth;
    return BottomNavigationBar(
      currentIndex: currentIndex,
      backgroundColor: ColorConsts.kBottonBarBackgroundColor,
      elevation: 5,
      iconSize: 15,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      showSelectedLabels: true,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
      selectedItemColor: ColorConsts.kHeadingsAndLogosColor,
      unselectedItemColor: ColorConsts.kHeadingsAndLogosColor,
      selectedLabelStyle: const TextStyle(color: Colors.white),
      unselectedLabelStyle: const TextStyle(color: Colors.white),
      unselectedIconTheme: const IconThemeData(
        color: Colors.white,
        size: 15,
      ),
      selectedIconTheme: const IconThemeData(
        color: ColorConsts.kHeadingsAndLogosColor,
        size: 15,
      ),
      onTap: ((value) => {
            if (value != currentIndex)
              {
                if (value == 0 && currentIndex != 0)
                  {Navigator.popAndPushNamed(context, '/home')}
                else if (value == 1 && currentIndex != 1)
                  {Navigator.popAndPushNamed(context, '/photoshoots')}
                else if (value == 2 && currentIndex != 2)
                  {
                    Navigator.popAndPushNamed(context, '/explore'),
                  }
                else if (value == 3 && currentIndex != 3)
                  {Navigator.popAndPushNamed(context, '/notifications')}
                else if (value == 4 && currentIndex != 4)
                  {Navigator.popAndPushNamed(context, '/settings')}
              }
          }),
      items: [
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 0
              ? ColorConsts.kHeadingsAndLogosColor
              : ColorConsts.kHeadingsAndLogosColor,
          icon: SvgPicture.asset(
            homeIcon,
            height: 20,
            width: 20,
            color: currentIndex == 0
                ? ColorConsts.kHighlightColor
                : ColorConsts.kHeadingsAndLogosColor,
          ),
          label: 'Home',
          tooltip: 'Home',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 1
              ? ColorConsts.kCardsColor
              : ColorConsts.kHeadingsAndLogosColor,
          icon: SvgPicture.asset(
            photoshootIcon,
            height: 20,
            width: 20,
            color: currentIndex == 1
                ? ColorConsts.kHighlightColor
                : ColorConsts.kHeadingsAndLogosColor,
          ),
          label: 'Bookings2332',
          tooltip: 'Photoshoots',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 2
              ? ColorConsts.kCardsColor
              : ColorConsts.kHeadingsAndLogosColor,
          icon: SvgPicture.asset(
            exploreIcon,
            height: 20,
            width: 20,
            color: currentIndex == 2
                ? ColorConsts.kHighlightColor
                : ColorConsts.kHeadingsAndLogosColor,
          ),
          label: 'Explore',
          tooltip: 'Explore',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 3
              ? ColorConsts.kCardsColor
              : ColorConsts.kHeadingsAndLogosColor,
          icon: SvgPicture.asset(
            inboxIcon,
            height: 20,
            width: 20,
            color: currentIndex == 3
                ? ColorConsts.kHighlightColor
                : ColorConsts.kHeadingsAndLogosColor,
          ),
          label: 'Chat',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 4
              ? ColorConsts.kCardsColor
              : ColorConsts.kHeadingsAndLogosColor,
          icon: SvgPicture.asset(
            settingsIcon,
            height: 20,
            width: 20,
            color: currentIndex == 4
                ? ColorConsts.kHighlightColor
                : ColorConsts.kHeadingsAndLogosColor,
          ),
          label: 'Settings',
        ),
      ],
    );
  }
}

//authenticated bottom bar

class AuthBottomBar extends StatelessWidget {
  final int currentIndex;

  const AuthBottomBar({Key? key, required this.currentIndex}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      backgroundColor: ColorConsts.kBottonBarBackgroundColor,
      elevation: 5,
      iconSize: 15,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      enableFeedback: true,
      showSelectedLabels: true,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
      selectedItemColor: ColorConsts.kHeadingsAndLogosColor,
      unselectedItemColor: ColorConsts.kHeadingsAndLogosColor,
      selectedLabelStyle: const TextStyle(color: Colors.white),
      unselectedLabelStyle: const TextStyle(color: Colors.white),
      unselectedIconTheme: const IconThemeData(
        color: Colors.white,
        size: 15,
      ),
      selectedIconTheme: const IconThemeData(
        color: ColorConsts.kHeadingsAndLogosColor,
        size: 15,
      ),
      onTap: ((value) => {
            if (value != currentIndex)
              {
                if (value == 0 && currentIndex != 0)
                  {Navigator.popAndPushNamed(context, '/dashboard')}
                else if (value == 1 && currentIndex != 1)
                  {Navigator.popAndPushNamed(context, '/packages')}
                else if (value == 2 && currentIndex != 2)
                  {Navigator.popAndPushNamed(context, '/photoshoots')}
                else if (value == 3 && currentIndex != 3)
                  {Navigator.popAndPushNamed(context, '/notifications')}
                else if (value == 4 && currentIndex != 4)
                  {Navigator.popAndPushNamed(context, '/settings')}
              }
          }),
      items: [
        BottomNavigationBarItem(
          backgroundColor: ColorConsts.kCardsColor,
          icon: SvgPicture.asset(
            dashboardIcon,
            height: 20,
            width: 20,
            color: currentIndex == 0
                ? ColorConsts.kHighlightColor
                : ColorConsts.kHeadingsAndLogosColor,
          ),
          label: 'Dashboard',
          tooltip: 'Dashboard',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 1
              ? ColorConsts.kCardsColor
              : ColorConsts.kHeadingsAndLogosColor,
          icon: SvgPicture.asset(
            packagesIcon,
            height: 20,
            width: 20,
            color: currentIndex == 1
                ? ColorConsts.kHighlightColor
                : ColorConsts.kHeadingsAndLogosColor,
          ),
          label: 'Packages',
          tooltip: 'Packages',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 2
              ? ColorConsts.kCardsColor
              : ColorConsts.kHeadingsAndLogosColor,
          icon: SvgPicture.asset(
            photoshootIcon,
            height: 20,
            width: 20,
            color: currentIndex == 2
                ? ColorConsts.kHighlightColor
                : ColorConsts.kHeadingsAndLogosColor,
          ),
          label: 'Bookings2323',
          tooltip: 'Bookings3223',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 3
              ? ColorConsts.kCardsColor
              : ColorConsts.kHeadingsAndLogosColor,
          icon: SvgPicture.asset(
            inboxIcon,
            height: 20,
            width: 20,
            color: currentIndex == 3
                ? ColorConsts.kHighlightColor
                : ColorConsts.kHeadingsAndLogosColor,
          ),
          label: 'Inbox',
          tooltip: 'Inbox',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 4
              ? ColorConsts.kCardsColor
              : ColorConsts.kHeadingsAndLogosColor,
          icon: SvgPicture.asset(
            settingsIcon,
            height: 20,
            width: 20,
            color: currentIndex == 4
                ? ColorConsts.kHighlightColor
                : ColorConsts.kHeadingsAndLogosColor,
          ),
          label: 'Settings',
          tooltip: 'Settings',
        ),
      ],
    );
  }
}
