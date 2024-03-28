import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

final tabBarProperties = TabBarProperties(
    height: 50,
    isScrollable: true,
    padding: EdgeInsets.zero,
    margin: const EdgeInsets.only(bottom: AlignmentConstants.spaceBetweenCards),
    background: Container(
      decoration: const BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius:
            BorderRadius.all(Radius.circular(AlignmentConstants.borderRadius)),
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
