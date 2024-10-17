import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';

Widget chatTile(
    {required String? title,
    required String? subtitle,
    required String? time,
    required String? image,
    required bool isSeen,
    required Function onTap,
    context}) {
  return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: !isSeen ? ColorConsts.kCardsColor : Colors.transparent,
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        border: Border.all(color: ColorConsts.kCardsColor, width: 2),
      ),
      child: InkWell(
          onTap: () => onTap(),
          child: Row(children: [
            image == '' || image == null
                ? defaultUserIcon()
                : Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: imageLoader(image, height: 50, width: 50),
                  ),
            const SizedBox(
              width: 12,
            ),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: MediaQuery.of(context).size.width * 0.4,
                          child: Text(
                            '$title'.capitalize ?? '',
                            style: AppStyles.smallBodySemiBold(
                                ColorConsts.kHeadingsAndLogosColor),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(time ?? '', style: AppStyles.caption())
                      ],
                    ),
                    Row(
                      children: [
                        if (subtitle == "Photo")
                          const Padding(
                            padding: EdgeInsets.only(right: 5),
                            child: Icon(
                              Icons.image,
                              color: ColorConsts.kBodyTextColor,
                              size: 15,
                            ),
                          ),
                        if (subtitle == "File")
                          const Padding(
                            padding: EdgeInsets.only(right: 5),
                            child: Icon(
                              Icons.insert_drive_file,
                              color: ColorConsts.kBodyTextColor,
                              size: 15,
                            ),
                          ),
                        if (subtitle == "Location")
                          const Padding(
                            padding: EdgeInsets.only(right: 5),
                            child: Icon(
                              Icons.location_on,
                              color: ColorConsts.kCancelButtonColor,
                              size: 15,
                            ),
                          ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.5,
                          child: Text(subtitle ?? "",
                              softWrap: true,
                              style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontSize: 12,
                                fontWeight: isSeen
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis),
                        )
                      ],
                    )
                  ]),
            ),
          ])));
}
