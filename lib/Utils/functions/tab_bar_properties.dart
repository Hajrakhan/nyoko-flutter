import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';

class TabBarPropertiesGet {
  static TabBarProperties web(context) => TabBarProperties(
      height: 50,
      padding: EdgeInsets.symmetric(
          horizontal: AlignmentConstants.getHorizontalPaddingWeb(context)),
      isScrollable: true,
      labelPadding: EdgeInsets.all(0.0),
      margin:
          const EdgeInsets.only(bottom: AlignmentConstants.spaceBetweenCards),
      indicatorColor: ColorConsts.kHeadingsAndLogosColor,
      indicatorPadding: const EdgeInsets.symmetric(
          horizontal: AlignmentConstants.indicatorPadding),
      labelColor: ColorConsts.kHeadingsAndLogosColor,
      unselectedLabelColor: ColorConsts.kBodyTextColor,
      labelStyle: WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor),
      unselectedLabelStyle: WebStyles.h8(ColorConsts.kBodyTextColor));

  static final app = TabBarProperties(
      height: 50,
      isScrollable: true,
      padding: EdgeInsets.zero,
      margin:
          const EdgeInsets.only(bottom: AlignmentConstants.spaceBetweenCards),
      background: Container(
        decoration: const BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.all(
              Radius.circular(AlignmentConstants.borderRadius)),
        ),
      ),
      indicatorColor: ColorConsts.kHeadingsAndLogosColor,
      // indicatorPadding: EdgeInsets.zero,
      indicatorPadding: const EdgeInsets.symmetric(
          horizontal: AlignmentConstants.indicatorPadding),
      labelColor: ColorConsts.kHeadingsAndLogosColor,
      unselectedLabelColor: ColorConsts.kBodyTextColor,
      labelStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ));
}
