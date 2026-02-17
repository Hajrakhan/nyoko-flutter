# Utils – full doc

Shared config, routes, helpers, and widgets. No feature logic – constants, API wrapper, validators, text strings, navigation shell, and reused UI. Env and base URL live here.

---

## Where things live

- **Utils/consts/** – routes, env_file, color_consts, app_styles, web-styles, icons, alignment_consts, navigation_dialogue.
- **Utils/routes/** – app_routes.dart (GoRouter build), app_routes_list.dart (AppRouteList – one GoRoute per screen).
- **Utils/functions/** – api.dart (ApiWrapper + WebSocket), common_functions, validators, parse_error, image_loader, web-functions, random, image_picker, encryption, autocompletetextfieldplaces, tab_bar_properties, facebook_pixel, facebook-pixel-app.
- **Utils/text_consts/** – app_strings, loading_message, text_field_hints, message_texts, notification_types, photoshoot_detail_action_text, errors/validation_errors.
- **Utils/reused-widgets/** – button, default_user_icon, default_image_placeholder, infowidget, share_url, backbutton_icon.
- **Utils/widgets/** – show-images, images.
- **Utils/navigation/** – bottombarnew (BottombarController, LayoutScaffold1), web-app-bar.
- **Utils/firebase_notifications.dart** – Firebase setup used with app.dart.
- **Utils/eliminated-functionality/** – Old/deprecated. Don’t use.

---

## consts

**routes.dart** – AppRoutes. Static strings: initialRoute '/', homeScreen 'home', loginScreen 'login', photoshootsScreen 'photoshoots', photographerProfileScreen 'photographer-profile', messageDetailScreen 'chat', createBooking 'create-booking-screen', dashbaordScreen 'dashboard', calenderScreen 'calender', packagesScreen 'packages', profileScreen 'profile', accountScreen 'account', settinScreen 'settings', inboxScreen 'inbox', notificationScreen 'notifications', etc. Use these instead of hardcoding paths.

**env_file.dart** – envConsts(). BASE_URL (e.g. https://stage.nyoko.com/api/), API_VERSION (v1), WSS_URL, appUrl, GOOGLE_MAP_API_KEY, UX_CAM_APP_KEY, APP_NAME, APP_VERSION. ApiWrapper and WebSocket use these.

**color_consts.dart** – ColorConsts. kHeadingsAndLogosColor, kCardsColor, kTextColor, kBackgroundColor, otherGrey, etc.

**app_styles.dart** – AppStyles, kFontFamily. Typography.

**web-styles.dart** – Web-specific text styles (H1Bold, h8, etc.).

**icons.dart** – AppIcons. homeIcon, dashboardIcon, photoshootIcon, chatIcon2, notificationsIcon, profileIconpng, etc. Asset paths.

**alignment_consts.dart** – AlignmentConstants. formWidth, borderRadius, padding values.

**navigation_dialogue.dart** – Dialog/navigation constants if any.

---

## routes

**app_routes.dart** – Builds GoRouter (appRoutes). initialLocation AppRoutes.initialRoute, navigatorKey rootNavigatorKey. Root route / → SplashScreen. ShellRoute with LayoutScaffold1(location, child), routes: home, photoshoots, settings, inbox, notifications, dashboard (each with nested). Standalone: login, signup, OTP, reset password, forgot password, view proposal, terms, privacy. redirectToLogin(state): if !isLoggedIn set redirectAfterLogin (path with params resolved), delete LoginController, return '/login'. redirect(context) for shell. setMetaTags() for web SEO. internetConnection(), retryInternetConnection(context) – InternetConnectionChecker, on retry push SplashScreen.

**app_routes_list.dart** – Class AppRouteList(). Methods return GoRoute: loginScreen(path), signupScreen, forgotPassword, resetPasswordScreen, otpScreen, photographerProfileScreen (path photographer-profile/:photographerId, decodeBookingId, optional chatId/bookingId), createabooking (create-booking-screen/:photographerid, redirect if own profile or not logged in), messageDetailScreen (chat/:id/:chatId), createChatAndMessage, sendAMessage, photoshootDetailScreen, photoshootHistoryDetailScreen, bookingsHistory, profileScreen, checklistScreen, packagesDetailScreen, etc. All use Utils/functions/encryption encodeBookingId/decodeBookingId for ids in path.

---

## functions

**api.dart** – ApiWrapper: get, post, put, delete (headers, body, isauthenticated). multipart (body file, profile_photo, cover_photo). updatePackageWithMultipart, updatePackageWithWeb. uploadImageByUint8 (bytes, fieldName, imageName, body, isFile). WebSocketWrapper connect/close. Token from LocalStorage('nyoko') when isauthenticated true.

**common_functions.dart** – Helpers e.g. isAppLink(uri) for deep links.

**validators.dart** – Email, password, phone validation.

**parse_error.dart** – parseError(e) – extract user-facing message from exception/API error.

**image_loader.dart** – Load/cache images.

**web-functions.dart** – Web only (conditional import). openUrl, setMetaTags, isMobileBrowser, updateMetaTags. Used in routes and web layouts.

**random.dart** – Stub for non-web (conditional import with dart.library.io).

**image_picker.dart** – Pick image (gallery/camera), check permissions.

**encryption.dart** – encodeBookingId(String), decodeBookingId(String). Encode/decode ids in URLs so they’re not plain. Used in app_routes_list and anywhere we build or read route params.

**autocompletetextfieldplaces.dart** – Place autocomplete (Google Places).

**tab_bar_properties.dart** – Tab bar config.

**facebook_pixel.dart** / **facebook-pixel-app.dart** – completeRegistrationEventFacebookPixel, addToCart, lead. Conditional import. Used in signup and bookings.

---

## text_consts

**app_strings.dart** – AppString. appName, oTPVerificationHeading, otpVerificationBody, error, success, etc.

**loading_message.dart** – LoadingMessage. signingIn, verifying, inProgress.

**text_field_hints.dart** – Hints for form fields.

**message_texts.dart** – MessageTexts, SuccessMessage (profileUpdated, packageUpdated, otpSent, passwordReset), etc.

**notification_types.dart** – Notification type strings.

**photoshoot_detail_action_text.dart** – Action button text for booking detail.

**errors/validation_errors.dart** – ValidationErrors (invalidPassword, emailAlreadyExist, passwordsDoNotMatch, pleaseFillAllFields, emptyOtp, emptyEmailField, invalidEmail, invalidPDFFile, invalidImageType), SystemErrorMessages (serverError, otpVerificationFailed, invalidVerificationCode, failedToAddFeedback, emailNotFound, unknownErrorMessage, unableToSignIn, pDFUploadFailed). Use these instead of hardcoding copy.

---

## navigation

**bottombarnew.dart** – BottombarController: selectedIndex (RxInt), onUpdated(index). LayoutScaffold1: takes location (current path), child (route content). Uses Get.put(BottombarController()). Computes selectedIndex from location (home/dashboard 0, photoshoots 1, inbox 2, notifications 3, settings 4). getItem(): if logged in, 5 items – tab 0 = dashboard (if photographer) or home, 1 = photoshoots, 2 = inbox (anyNew: hasUnreadMessages), 3 = alerts (anyNew: newNotificationCount or haveNewNotificationsOnOtherSide), 4 = profile. If not logged in, same but tab 0 always home. BottomNavigationBar (if width < 600) with onTap _goOtherTab. _goOtherTab: if same index go with ?refresh=timestamp else set selectedIndex and router.go(location). Body is SafeArea with child. Used as ShellRoute child in app_routes.

**web-app-bar.dart** – Web app bar widget.

---

## Reused widgets / widgets

Buttons, default user/image placeholders, infowidget (message box), share_url, backbutton_icon. show-images, images. Used across auth, settings, becomeaph, etc.

---

## Rule

.cursor/rules/scrren-utils-rule.mdc: use ScreenUtil (or similar) for sizes so layouts work on all screen sizes. Don’t hardcode pixels for layout.
