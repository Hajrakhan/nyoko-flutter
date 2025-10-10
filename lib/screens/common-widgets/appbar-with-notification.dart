import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:path/path.dart';

import '../../Utils/consts/routes.dart';

PreferredSizeWidget appBarWithNotification(context) {
  return AppBar(
    title: SizedBox(
      width: 80,
      child: SvgPicture.asset(
        AppIcons.appLogo,
        fit: BoxFit.contain,
      ),
    ),
    centerTitle: false,
    actions: [
      Padding(
          padding: const EdgeInsets.only(right: 20),
          child: InkWell(
              onTap: () {
                GoRouter.of(context).go('/${AppRoutes.notificationScreen}');
              },
              child: SvgPicture.asset(
                AppIcons.notificationsIcon,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
                color: ColorConsts.kBodyTextColor,
                colorBlendMode: BlendMode.srcATop,
              ))),
    ],
  );
}
