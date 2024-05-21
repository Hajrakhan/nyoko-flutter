import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget settingTile(
    {required String title,
    required Widget icon,
    required Function() onTap,
    bool? haveUpdate}) {
  return ListTile(
    onTap: onTap,
    leading: icon,
    title: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style:
                AppStyles.bodyLarge(color: ColorConsts.kHeadingsAndLogosColor),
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
              child: Text('New',
                  style: AppStyles.captionSemiBold(
                      color: ColorConsts.kHeadingsAndLogosColor)),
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

Widget divider() => const Divider(
      color: ColorConsts.kCardsColor,
      thickness: 0.5,
    );
