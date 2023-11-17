import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget settingTile(
    {required String title, required Widget icon, required Function() onTap}) {
  return ListTile(
    onTap: onTap,
    // ignore: unnecessary_null_comparison
    leading: icon,
    title: Text(
      title,
      style: const TextStyle(
          color: ColorConsts.kHeadingsAndLogosColor,
          fontSize: 18,
          fontFamily: 'Jost',
          fontWeight: FontWeight.w400),
    ),
    trailing: const Icon(
      Icons.arrow_forward_ios,
      size: 16,
      color: ColorConsts.kBodyTextColor,
    ),
  );
}
