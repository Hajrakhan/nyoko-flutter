import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

Widget pendinReqBarDesktop(BuildContext context, String count) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text('$count Pending Requests',
          style: const TextStyle(
              color: kSecondaryColor,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w400,
              fontSize: 14)),
      TextButton(
        onPressed: () {
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: PhotoshootScreen(),
            withNavBar: true,
          );
        },
        child: const Text(
          'View All',
          style: TextStyle(
              color: kSecondaryColor,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w600,
              fontSize: 14),
        ),
      ),
    ],
  );
}
