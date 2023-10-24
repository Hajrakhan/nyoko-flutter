import 'package:flutter/material.dart';
import 'package:nyoko/Utils/styles/dashboard_styles.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

Widget pendinReqBarDesktop(BuildContext context, String count) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text('$count Pending Requests',
          style: DashboardStyles.pendingRequestsStyle()),
      TextButton(
          onPressed: () {
            PersistentNavBarNavigator.pushNewScreen(
              context,
              screen: const PhotoshootScreen(),
              withNavBar: true,
            );
          },
          child: Text('View All', style: DashboardStyles.viewAllStyle())),
    ],
  );
}
