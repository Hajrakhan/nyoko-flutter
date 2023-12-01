import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

// colors
// const Color kCardsColor = Color.fromARGB(255, 43, 43, 43);
//kPrimaryColor

const String kFontFamily = 'Lato';
//regEx
const String kEmailRegEx = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
const String kPasswordRegEx = r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9]).{8,}$';
// text styles
const TextStyle kTitleTextStyle = TextStyle(
  fontFamily: kFontFamily,
  fontSize: 24,
  fontWeight: FontWeight.w700,
  //capitalize all letters

  letterSpacing: 2,
  color: ColorConsts.kHeadingsAndLogosColor,
);

const TextStyle inboxHeadingStyle = TextStyle(
  fontFamily: kFontFamily,
  fontSize: 30,
  fontWeight: FontWeight.w700,
  //capitalize all letters

  letterSpacing: 2,
  color: ColorConsts.kHeadingsAndLogosColor,
);

const TextStyle kSubtitleTextStyle = TextStyle(
  fontFamily: kFontFamily,
  fontSize: 18,
  fontWeight: FontWeight.w700,
  color: ColorConsts.kHeadingsAndLogosColor,
);

const TextStyle kBodyTextStyle = TextStyle(
  fontFamily: kFontFamily,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: ColorConsts.kHeadingsAndLogosColor,
);
//input field placeholder text style
const TextStyle kInputFieldTextStyle = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: ColorConsts.kHeadingsAndLogosColor);
// Bottom Navigation Bar Icons
const String homeIcon = 'assets/icons/home.svg';
const String photoshootIcon = 'assets/icons/photoshoot.svg';
const String inboxIcon = 'assets/icons/inbox.svg';
const String withdrawIcon = 'assets/icons/withdraw.svg';

const String helpIcon = 'assets/icons/help.svg';
const String profileIcon = 'assets/icons/profile.svg';
const String settingsIcon = 'assets/icons/settings.svg';
const String dashboardIcon = 'assets/icons/dashboard.svg';
const String packagesIcon = 'assets/icons/packages.svg';
const String rankingIcon = 'assets/icons/ranking.svg';
const String checklistsIcon = 'assets/icons/checklist.svg';
const String roundedTickIcon = 'assets/icons/roundedTick.svg';
const String exploreIcon = 'assets/icons/explore.svg';
// Topbar Icons
const String notificationsIcon = 'assets/icons/notifications.svg';

//Text colors
const Color kTextColor = Color(0xFFFFFFFF);
