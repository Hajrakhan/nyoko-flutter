import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';

class ApprovalRequestReusedWidget {
  String heading = "Approval Requests";

  onProfileTap(context, int id) {
    var currentPath =
        GoRouter.of(context).routerDelegate.currentConfiguration.fullPath;
    GoRouter.of(context).go(
        '$currentPath/${AppRoutes.adminPhotoProfile}/${encodeBookingId(id.toString())}');
  }

  static Widget actionButton(
      {required String title,
      bool? isWeb = false,
      Widget? icon,
      required Color color,
      bool disabled = false,
      double horizontalPadding = 0,
      required Function onPressed}) {
    return Container(
      decoration: const BoxDecoration(
        // color: Colors.black.withOpacity(0.9),
        borderRadius: BorderRadius.all(
          Radius.circular(10),
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: () async => onPressed(),
        icon: icon!,
        label: FittedBox(
            fit: BoxFit.fitWidth,
            child: Text(title, style: AppStyles.mediumSemiBoldBody())),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(7),
            side: BorderSide(
              color: color,
            ),
          ),
          padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding, vertical: isWeb == true ? 20 : 15),
        ),
      ),
    );
  }
}
