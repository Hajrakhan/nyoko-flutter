import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/routes.dart';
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
              ' Active Requests'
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
            GoRouter.of(context).push('/${AppRoutes.photoshootsScreen}');
          },
          child: Text('View All', style: DashboardStyles.viewAllStyle())),
    ],
  );
}
