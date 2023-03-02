import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/screens/auth/message.dart';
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
      backgroundColor: kBottonBarBackgroundColor,
      elevation: 5,
      iconSize: 15,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      showSelectedLabels: true,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
      selectedItemColor: kSecondaryColor,
      unselectedItemColor: kSecondaryColor,
      selectedLabelStyle: const TextStyle(color: Colors.white),
      unselectedLabelStyle: const TextStyle(color: Colors.white),
      unselectedIconTheme: const IconThemeData(
        color: Colors.white,
        size: 15,
      ),
      selectedIconTheme: const IconThemeData(
        color: kSecondaryColor,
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
          backgroundColor:
              currentIndex == 0 ? kSecondaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            homeIcon,
            height: 20,
            width: 20,
            color: currentIndex == 0 ? kHighlightColor : kSecondaryColor,
          ),
          label: 'Home',
          tooltip: 'Home',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 1 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            photoshootIcon,
            height: 20,
            width: 20,
            color: currentIndex == 1 ? kHighlightColor : kSecondaryColor,
          ),
          label: 'Bookings',
          tooltip: 'Photoshoots',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 2 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            exploreIcon,
            height: 20,
            width: 20,
            color: currentIndex == 2 ? kHighlightColor : kSecondaryColor,
          ),
          label: 'Explore',
          tooltip: 'Explore',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 3 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            inboxIcon,
            height: 20,
            width: 20,
            color: currentIndex == 3 ? kHighlightColor : kSecondaryColor,
          ),
          label: 'Chat',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 4 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            settingsIcon,
            height: 20,
            width: 20,
            color: currentIndex == 4 ? kHighlightColor : kSecondaryColor,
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
      backgroundColor: kBottonBarBackgroundColor,
      elevation: 5,
      iconSize: 15,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      enableFeedback: true,
      showSelectedLabels: true,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
      selectedItemColor: kSecondaryColor,
      unselectedItemColor: kSecondaryColor,
      selectedLabelStyle: const TextStyle(color: Colors.white),
      unselectedLabelStyle: const TextStyle(color: Colors.white),
      unselectedIconTheme: const IconThemeData(
        color: Colors.white,
        size: 15,
      ),
      selectedIconTheme: const IconThemeData(
        color: kSecondaryColor,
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
          backgroundColor: kAccentColor,
          icon: SvgPicture.asset(
            dashboardIcon,
            height: 20,
            width: 20,
            color: currentIndex == 0 ? kHighlightColor : kSecondaryColor,
          ),
          label: 'Dashboard',
          tooltip: 'Dashboard',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 1 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            packagesIcon,
            height: 20,
            width: 20,
            color: currentIndex == 1 ? kHighlightColor : kSecondaryColor,
          ),
          label: 'Packages',
          tooltip: 'Packages',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 2 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            photoshootIcon,
            height: 20,
            width: 20,
            color: currentIndex == 2 ? kHighlightColor : kSecondaryColor,
          ),
          label: 'Bookings',
          tooltip: 'Bookings',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 3 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            inboxIcon,
            height: 20,
            width: 20,
            color: currentIndex == 3 ? kHighlightColor : kSecondaryColor,
          ),
          label: 'Inbox',
          tooltip: 'Inbox',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 4 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            settingsIcon,
            height: 20,
            width: 20,
            color: currentIndex == 4 ? kHighlightColor : kSecondaryColor,
          ),
          label: 'Settings',
          tooltip: 'Settings',
        ),
      ],
    );
  }
}
