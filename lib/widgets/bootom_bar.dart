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
      iconSize: 30,
      showSelectedLabels: false,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: false,
      selectedItemColor: kPrimaryColor,
      unselectedIconTheme: const IconThemeData(
        color: Colors.white,
      ),
      selectedIconTheme: const IconThemeData(
        color: kPrimaryColor,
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
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => MessageScreen(
                                  args: ScreenArguments(
                                    title: 'You are not logged in',
                                    message:
                                        'Please login to access this feature This feature is only available to logged in users',
                                    button: 'Login',
                                    route: '/login',
                                  ),
                                )))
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
            color: currentIndex == 0 ? kHighlightColor : kSecondaryColor,
          ),
          label: '',
          tooltip: 'Home',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 1 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            photoshootIcon,
            color: currentIndex == 1 ? kHighlightColor : kSecondaryColor,
          ),
          label: '',
          tooltip: 'Photoshoots',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 2 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            exploreIcon,
            width: 30,
            height: 30,
            color: currentIndex == 2 ? kHighlightColor : kSecondaryColor,
          ),
          label: '',
          tooltip: 'Explore',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 3 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            inboxIcon,
            color: currentIndex == 3 ? kHighlightColor : kSecondaryColor,
          ),
          label: '',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 4 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            settingsIcon,
            color: currentIndex == 4 ? kHighlightColor : kSecondaryColor,
          ),
          label: '',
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
      iconSize: 30,
      showSelectedLabels: false,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: false,
      selectedItemColor: kPrimaryColor,
      unselectedIconTheme: const IconThemeData(
        color: Colors.white,
      ),
      selectedIconTheme: const IconThemeData(
        color: kPrimaryColor,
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
          backgroundColor:
              currentIndex == 0 ? kSecondaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            dashboardIcon,
            color: currentIndex == 0 ? kHighlightColor : kSecondaryColor,
          ),
          label: '',
          tooltip: 'Dashboard',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 1 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            packagesIcon,
            color: currentIndex == 1 ? kHighlightColor : kSecondaryColor,
          ),
          label: '',
          tooltip: 'Packages',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 2 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            photoshootIcon,
            color: currentIndex == 2 ? kHighlightColor : kSecondaryColor,
          ),
          label: '',
          tooltip: 'Photoshoots',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 3 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            inboxIcon,
            color: currentIndex == 3 ? kHighlightColor : kSecondaryColor,
          ),
          label: '',
          tooltip: 'Inbox',
        ),
        BottomNavigationBarItem(
          backgroundColor: currentIndex == 4 ? kPrimaryColor : kSecondaryColor,
          icon: SvgPicture.asset(
            settingsIcon,
            color: currentIndex == 4 ? kHighlightColor : kSecondaryColor,
          ),
          label: '',
          tooltip: 'Settings',
        ),
      ],
    );
  }
}
