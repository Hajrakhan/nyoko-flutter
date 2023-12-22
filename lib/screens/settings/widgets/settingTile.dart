import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget settingTile(
    {required String title,
    required Widget icon,
    required Function() onTap,
    bool? haveUpdate}) {
  return ListTile(
    onTap: onTap,
    // ignore: unnecessary_null_comparison
    leading: icon,
    title: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: ColorConsts.kHeadingsAndLogosColor,
                fontSize: 18,
                fontFamily: 'Jost',
                fontWeight: FontWeight.w400),
          ),
        ),
        const SizedBox(
          width: 5,
        ),
        if (haveUpdate != null && haveUpdate)
          Badge(
            isLabelVisible: false,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 5,
              ),
              decoration: BoxDecoration(
                  color: ColorConsts.kCancelButtonColor,
                  borderRadius: BorderRadius.circular(5)),
              child: const Text(
                'New',
                style: TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontSize: 12,
                  fontFamily: 'Jost',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    ),
    trailing: const Icon(
      Icons.arrow_forward_ios,
      size: 16,
      color: ColorConsts.kBodyTextColor,
    ),
  );
}
