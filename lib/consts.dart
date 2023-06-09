import 'package:flutter/material.dart';

// colors
const Color kPrimaryColor = Color.fromARGB(255, 43, 43, 43);
const Color kSecondaryColor = Color(0xFFFFFFFF);
const Color kHighlightColor = Color(0xFF717AFF);
const Color kBackgroundColor = Color.fromARGB(255, 26, 26, 26);
const Color kBottonBarBackgroundColor = Color(0xFF282828);
const Color kAccentColor = Color(0xFF515151);
const Color kInputFieldColor = Color(0x2EFFFFFF);
const Color kAuthButtonColor = Color(0x83FFFFFF);
const Color kPortfolioButtonColor = Color.fromARGB(85, 87, 87, 87);
const Color kPortfolioButtonIconColor = Color.fromARGB(255, 167, 167, 167);
const Color kCommonContainerColor = Color(0xFF1A1A1A);
// fonts
const String kFontFamily = 'notoSans';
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
  color: kSecondaryColor,
);

const TextStyle kSubtitleTextStyle = TextStyle(
  fontFamily: kFontFamily,
  fontSize: 18,
  fontWeight: FontWeight.w700,
  color: kSecondaryColor,
);

const TextStyle kBodyTextStyle = TextStyle(
  fontFamily: kFontFamily,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: kSecondaryColor,
);
//input field placeholder text style
const TextStyle kInputFieldTextStyle = TextStyle(
  fontFamily: kFontFamily,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: kSecondaryColor,
);
// Bottom Navigation Bar Icons
const String homeIcon = 'assets/icons/home.svg';
const String photoshootIcon = 'assets/icons/photoshoot.svg';
const String inboxIcon = 'assets/icons/inbox.svg';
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
