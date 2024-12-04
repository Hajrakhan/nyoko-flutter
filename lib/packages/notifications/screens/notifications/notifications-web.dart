import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/packages/notifications/screens/notifications/reuse-widgets.dart';

class NotificationsScreenWeb extends StatelessWidget {
  const NotificationsScreenWeb({super.key});

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
        appBar: MyAppBar(),
        body: Padding(
            padding: EdgeInsets.only(
                left: AlignmentConstants.getHorizontalPaddingWeb(context),
                right: AlignmentConstants.getHorizontalPaddingWeb(context),
                top: 60),
            child: NotificationResuedWidgets()
                .containedTabBarWidget(width, true)));
  }
}
