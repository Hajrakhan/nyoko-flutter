class AppRoutes {
  static String initialRoute = '/';
  static String loginScreen = 'login';
  // static String signupinviteScreen = 'redeem-invitation';
  static String sendinviteScreen = 'send-invite';

  static String forgotPassword = 'forgot-password';
  static String signupScreen = 'signup';
  static String otpScreen = 'otp-verification-screen';
  static String resetPasswordScreen = 'reset-password/:code';
  static String successMessageScreen = 'success';
  static const bookingsWeb = 'bookings';
  static const bookingsHistory = 'bookings-history';
  static const photoshootsScreen = 'photoshoots';

  static const inboxScreenWeb = 'inbox';

  static const messageDetailScreen = 'Messages-screen/:id/:chatId';
  static const messageDetailScreenWeb = 'Messages-screen-web/:id/:chatId';

  static const bottomBarNew = 'bottombarnew/:selectedIndex';

  static const String becomePhotographerScreen = 'become-photographer';
  static const String becomePhotographerScreenWeb = 'become-a-photographer';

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

  static const photoshootDetailScreen = 'photoshoot-details/:id';
  static const viewPhotosScreenWeb = 'viewPphotosScreen';
  static const viewPhotosScreen = 'view-photos-screen';

  static const uploadPhotosScreen = 'upload-screen/:bookingId/:bookingStatus';

  static const viewPictureScreen = 'viewPictureScreen';

  static const packagesScreen = 'packages';
  static const viewPackageScreen = 'packages-view';
  static const editPackageScreen = 'editPkg';
  static const createPackageScreen = 'createPkg';

  static const settingsScreen = 'settings';
  static const accountScreen = 'account-page';
  static const accountScreenWeb = 'account';

  static const profileScreen = 'profile-page';
  static const profileScreenWeb = 'profile';
  static const profileScreenPortfolioWeb = 'portfolio';

  static const profileScreenWebId = 'profile/:id';

  static const blockedUsersScreen = 'Blocked-users';
  static const changeCurrencyScreen = 'change_currency';
  static const changeEmailScreen = 'change_email';
  static const changepasswordScreen = 'change_password';
  static const chatsScreen = 'notifications-page';
  static const notificationUser = 'notifications';

  static const contactUsScreen = 'contactUs';
  static const feedbackScreen = 'feedback';

  static const changeUsernameScreen = 'change_username';
  static const deleteAccountScreen = 'delete_account';

  static const String bookmarkedUserScreen = 'bookmarkeduser';

  static const revenueScreenScreen = 'revenue';
  static const addPaymentScreen = 'add_payment';

  static String termsAndConditions = 'TermsAndConditions';
  static String termsAndConditionswithourisgnup = 'Terms-And-Conditions';

  static String privacyPolicyScreen = 'privacyPolicy';
  static String privacyPolicyWithourSignup = 'privacy-policy';

  static const leaderBoardScreen = 'leaderboard';

  //web routes
  static const photographerProfileWeb = 'photographer-profile/:id/:fromChat';
}
