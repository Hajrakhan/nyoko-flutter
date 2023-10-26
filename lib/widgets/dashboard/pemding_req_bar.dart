import 'package:flutter/material.dart';
import 'package:nyoko/Utils/styles/dashboard_styles.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

Widget pendinReqBarDesktop(BuildContext context, String count) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(
        children: [
          Text('($count)', style: DashboardStyles.pendingRequestsCountStyle()),
          Text(
              ' Pending Requests'
                  .split(' ')
                  .map((word) => word.isNotEmpty ? word.toUpperCase() : word)
                  .join(' '),
              style: DashboardStyles.pendingRequestsStyle()),
        ],
      ),
      TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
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
