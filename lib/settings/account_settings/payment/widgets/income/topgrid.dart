import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

Widget topGridIcome() {
  return Row(
    children: [
      Expanded(
        flex: 1,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              bottomLeft: Radius.circular(10),
            ),
            border: Border.all(
              color: ColorConsts.kCardsColor,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
              ),
              const Text('Total Earned',
                  style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              const SizedBox(
                height: 20,
              ),
              SvgPicture.asset(
                AppIcons.roundedTickIcon,
                height: 32,
                color: ColorConsts.kHeadingsAndLogosColor,
              ),
              const SizedBox(
                height: 20,
              ),
              const Text('Pending Clearance',
                  style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
      Expanded(
        flex: 1,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(
              color: ColorConsts.kCardsColor,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
              ),
              const Text('Pending Clearance',
                  style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              const SizedBox(
                height: 20,
              ),
              SvgPicture.asset(
                AppIcons.rankingIcon,
                height: 32,
                color: ColorConsts.kHeadingsAndLogosColor,
              ),
              const SizedBox(
                height: 20,
              ),
              const Text('600',
                  style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
      Expanded(
        flex: 1,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
            border: Border.all(
              color: ColorConsts.kCardsColor,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
              ),
              const Text('Paid Out',
                  style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              const SizedBox(
                height: 20,
              ),
              SvgPicture.asset(
                AppIcons.checklistsIcon,
                height: 32,
                color: ColorConsts.kHeadingsAndLogosColor,
              ),
              const SizedBox(
                height: 20,
              ),
              const Text(
                'Clear',
                style: TextStyle(
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 12),
              ),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
