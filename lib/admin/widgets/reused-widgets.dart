import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/api-calls.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:shimmer/shimmer.dart';

class ApprovalRequestReusedWidget {
  String aprovalRequestHeading = "Approval Requests";
  String userHeaading = "Users";
  String photographerHeading = "Photographers";

  getHeadingString(String screenName) {
    if (screenName == userScreen) {
      return userHeaading;
    } else if (screenName == approvalRequestScreen) {
      return aprovalRequestHeading;
    } else {
      return photographerHeading;
    }
  }

  onPendingProfileTap(context, int id) {
    var currentPath =
        GoRouter.of(context).routerDelegate.currentConfiguration.fullPath;
    GoRouter.of(context).go(
        '$currentPath/${AppRoutes.pendingphotographerProfile}/${encodeBookingId(id.toString())}');
  }

  onUserProfileTap(context, String id) {
    var currentPath =
        GoRouter.of(context).routerDelegate.currentConfiguration.fullPath;
    GoRouter.of(context).go(
        '$currentPath/${AppRoutes.adminUserProfile}/${encodeBookingId(id)}');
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

  getButtons(width, isWeb, id, context) {
    return Container(
      width: width,
      child: Row(
        children: [
          Expanded(
            child: ApprovalRequestReusedWidget.actionButton(
                isWeb: isWeb,
                title: 'Approve',
                icon: const Icon(Icons.check_circle_outline,
                    color: ColorConsts.kAcceptButtonColor),
                color: ColorConsts.kAcceptButtonColor,
                onPressed: () async {
                  EasyLoading.show();
                  try {
                    int status = await AdminApis().approvePhotographer(id);
                    if (status == 200) {
                      EasyLoading.showSuccess("Approved");
                      Future.delayed(Duration(seconds: 2), () {
                        GoRouter.of(context).pop();
                      });
                    }
                  } catch (e) {
                    String erro1r = parseError(e);
                    showSnackBar(erro1r, false, context);
                  } finally {
                    EasyLoading.dismiss();
                  }
                }),
          ),
          const SizedBox(
            width: 10,
          ),
          Expanded(
            child: ApprovalRequestReusedWidget.actionButton(
                isWeb: isWeb,
                title: 'Reject',
                icon: const Icon(Icons.cancel_outlined,
                    color: ColorConsts.kCancelButtonColor),
                color: ColorConsts.kCancelButtonColor,
                onPressed: () async {
                  EasyLoading.show();
                  try {
                    int status = await AdminApis().rejectPhotographer(id);
                    if (status == 200) {
                      EasyLoading.showSuccess("Rejected");
                      Future.delayed(Duration(seconds: 2), () {
                        GoRouter.of(context).pop();
                      });
                    }
                  } catch (e) {
                    String erro1r = parseError(e);
                    showSnackBar(erro1r, false, context);
                  } finally {
                    EasyLoading.dismiss();
                  }
                }),
          ),
        ],
      ),
    );
  }

  photographerCardLoadinApp() {
    return Center(
      child: Shimmer.fromColors(
        baseColor: ColorConsts.kBackgroundColor,
        highlightColor: ColorConsts.kCardsColor,
        child: Column(
          children: [
            Container(
              height: 200,
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.all(
                  Radius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 200,
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.all(
                  Radius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
