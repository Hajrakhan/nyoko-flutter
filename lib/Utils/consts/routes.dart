class AppRoutes {
  static String splash = '/';
  static String splashScreen = 'splash';
  static String loginScreen = 'login';
  static String signupinviteScreen = 'sign-up-invitation';
  static String inviteScreen = 'invitation';
  static String sendinviteScreen = 'invitationsend';

  static String forgotPassword = 'forgotpass';
  static String signupScreen = 'signup';
  static String otpScreen = 'otp-screen';
  static String resetPasswordScreen = 'resetpass/:code';
  static String successMessageScreen = 'message';

  static const messageDetailScreen = 'Messages-screen/:id/:chatId';
  static const messageDetailScreenWeb = 'Messages-screen-web/:id/:chatId';

  static const inboxScreenWeb = 'inbox-screen';

  static const bottomBarNew = 'bottombarnew/:selectedIndex';

  static const String becomePhotographerScreen = 'become-photographer';
  static const String becomePhotographerScreenWeb = 'become-photographerWeb';

  static const String onBoardAsPhotographerScreen = 'onboard-as-photographer';

  static const checklistScreen = 'checklist';
  static const checklistWeb = 'checklistWeb';

  static const homeScreenPhotographer = 'dashboard';
  static const dashbaordScreen = 'dashboardScreen';
  static const dashbaordScreenWeb = 'dashboardScreenWeb';
  static const dashbaordScreenWeb2 = 'dashboardScreenWeb2';

  static const exploreScreen = 'explore';
  static const homeScreenUser = 'home';
  static const searchScreen = 'searched/:searched';
  static const String calenderScreen = 'calender';
  static const homeScreenWeb = 'homeScreenWeb';

  static const bookingDetailsScreen = 'booking-details';

  static const photographerProfileScreen = 'photographer-profile/:id';

  static const photoshootsScreen = 'photoshoots';
  static const photoshootsScreenWeb = 'photoshootsWeb';

  static const photoshootDetailScreen = 'photoshoot-details/:id';
  static const viewPhotosScreen = 'view-photos-screen';
  static const uploadPhotosScreen = 'upload-screen/:bookingId/:bookingStatus';

  static const viewPictureScreen = 'viewPictureScreen';

  static const packagesScreen = 'packages';
  static const viewPackageScreen = 'packages-view';
  static const editPackageScreen = 'editPkg';
  static const createPackageScreen = 'createPkg';

  static const settingsScreen = 'settings';
  static const accountScreen = 'account';
  static const accountScreenWeb = 'accountWeb';

  static const profileScreen = 'profile';
  static const profileScreenWeb = 'profileWeb';
  static const profileScreenPortfolioWeb = 'profileWeb/portfolio';

  static const profileScreenWebId = 'profileWeb/:id';

  static const blockedUsersScreen = 'Blocked-users';
  static const changeCurrencyScreen = 'change_currency';
  static const changeEmailScreen = 'change_email';
  static const changepasswordScreen = 'change_password';
  static const chatsScreen = 'notifications';
  static const notificationUser = 'notificationUser';

  static const contactUsScreen = 'contactUs';
  static const feedbackScreen = 'feedback';

  static const changeUsernameScreen = 'change_username';
  static const deleteAccountScreen = 'delete_account';

  static const String bookmarkedUserScreen = 'bookmarkeduser';

  static const revenueScreenScreen = 'revenue';
  static const addPaymentScreen = 'add_payment';

  static String termsAndConditions = 'TermsAndConditions';
  static String termsAndConditionswithourisgnup =
      'TermsAndConditionsWithourSignup';

  static String privacyPolicyScreen = 'privacy-policy';
  static String privacyPolicyWithourSignup = 'privacy-policy-without-signup';

  static const leaderBoardScreen = 'leaderboard';

  //web routes
  static const photographerProfileWeb = 'photographerProfileWeb/:id/:fromChat';
  static const bookingsWeb = 'bookingsWeb';
}
