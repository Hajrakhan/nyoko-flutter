import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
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
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2), // Shadow color
            blurRadius: 6, // Spread of shadow
            offset: const Offset(2, 4), // Position of shadow
          ),
        ],
        color: ColorConsts.kBackgroundColor,
        borderRadius: BorderRadius.all(
          Radius.circular(AlignmentConstants.borderRadius),
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: () async => onPressed(),
        icon: icon!,
        label: FittedBox(
            fit: BoxFit.fitWidth,
            child: Text(title, style: AppStyles.mediumSemiBoldBody())),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            side: BorderSide(
              color: color,
            ),
          ),
          elevation: 6,
          padding: EdgeInsets.symmetric(
              horizontal: 0, vertical: isWeb == true ? 20 : 15),
        ),
      ),
    );
  }
}
