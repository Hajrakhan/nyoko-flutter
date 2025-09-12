import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/screens/notifications/controller/notification_controller.dart';
import 'package:shimmer/shimmer.dart';
import 'package:badges/badges.dart' as badges;

class NotificationResuedWidgets {
  Widget getTab(
    title,
    bool showBadge,
    String text,
  ) =>
      Tab(
        child: badges.Badge(
          position: badges.BadgePosition.topEnd(
              top: text.length > 1 ? -11 : -13,
              end: text.length > 1 ? -22 : -16),
          showBadge: showBadge,
          badgeContent: Text(
            text,
            style: const TextStyle(
                color: ColorConsts.kCancelButtonColor,
                fontWeight: FontWeight.w500,
                fontSize: 10),
          ),
          badgeStyle: badges.BadgeStyle(
            padding: EdgeInsets.all(4),
            badgeColor: ColorConsts.kCancelButtonColor
                .withOpacity(0.2), // Adjust the opacity as needed
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(
                color: ColorConsts.kCancelButtonColor, width: 1),
          ),
          child: Text(
            title,
          ),
        ),
      );

  Widget getTabLoading() => Tab(
        child: Shimmer.fromColors(
          baseColor: ColorConsts.kCardsColor, // Light grey
          highlightColor: ColorConsts.kBodyTextColor,
          child: badges.Badge(
            badgeContent: const Text("text",
                style: TextStyle(
                  color: ColorConsts.kCancelButtonColor,
                  fontWeight: FontWeight.w500,
                )),
            badgeStyle: badges.BadgeStyle(
              badgeColor: ColorConsts.kCancelButtonColor
                  .withOpacity(0.2), // Adjust the opacity as needed
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(
                  color: ColorConsts.kCancelButtonColor, width: 1),
            ),
            child: const Text('title'),
          ),
        ),
      );
}
