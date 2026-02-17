# App entry & routing – full doc

How the app starts (main.dart, app.dart), how routes are built (GoRouter, AppRoutes, AppRouteList), and how the shell (bottom nav) works. Firebase notification handling is in app.dart; see also AUTHENTICATION for auth and SPLASH for first screen.

---

## Where things live

- **lib/main.dart** – Entry. Storage ready, put AuthController, tryAutoLogin(), Firebase, timezone, dotenv, Sentry, setPathUrlStrategy, runApp(RestartWidget(child: MyApp())). runZonedGuarded for Sentry captureException.
- **lib/app.dart** – MyApp (StatefulWidget). Theme, MultiProvider (ProfileP), GetMaterialApp.router, EasyLoading, UpgradeAlert, InitialBindings, Firebase notification setup in initState, navigatorObservers.
- **lib/Utils/routes/app_routes.dart** – GoRouter build (appRoutes), ShellRoute, redirectToLogin, setMetaTags, internetConnection, retryInternetConnection.
- **lib/Utils/routes/app_routes_list.dart** – AppRouteList(). One method per route returning GoRoute.
- **lib/Utils/consts/routes.dart** – AppRoutes static path strings.
- **lib/Utils/navigation/bottombarnew.dart** – BottombarController, LayoutScaffold1 (shell UI). See UTILS.md.

---

## main.dart

**main()** – runZonedGuarded. WidgetsFlutterBinding.ensureInitialized(). LocalStorage('nyoko'). If kIsWeb MetaSEO().config(). await storage.ready. Get.put(AuthController()). try await authController.tryAutoLogin() (catch print). If js.WebFunctions().isMobileBrowser() FocusOutDetector. Firebase.initializeApp(options). FirebaseAnalytics setAnalyticsCollectionEnabled true. FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler). tz.initializeTimeZones(). dotenv.load('.env'). SentryFlutter.init (dsn, tracesSampleRate 1.0, profilesSampleRate 1.0). setPathUrlStrategy(). If web MetaSEO again. runApp(const RestartWidget(child: MyApp())). Zone error handler: print, Sentry.captureException.

So: storage and auth first, then Firebase and env and Sentry, then runApp with RestartWidget wrapping MyApp.

---

## app.dart

**InitialBindings** – Get.lazyPut AuthController, SettingController, BottombarController, ChatControllerGetx. Get.put InitializationController, LifecycleController.

**MyApp initState** – FlutterLocalNotificationsPlugin init (Android/iOS). onDidReceiveNotificationResponse: decode payload (id, for_role, type, uri). If uri photos-redirect launch. If type approval_request_approved: if verified photographer go dashboard else setDataVerified and SettingController.switchProfile(context, false). If isAppLink(uri) strip domain and GoRouter.go('/notifications' + url). FirebaseMessaging requestPermission, getToken. onMessage: add to _messageStreamController. Stream listener: if type new_message Get.snackbar else show local notification with payload. onMessageOpenedApp: same uri/type handling. onBackgroundMessage.

**MyApp build** – EasyLoading config (wave, custom colors, mask). MultiProvider ProfileP. GetMaterialApp.router: no banner, initialBinding, navigatorObservers, themeMode dark, title NYOKO, localizationsDelegates, supportedLocales, theme (light), darkTheme (ColorConsts, AppStyles, date/time picker, dialog, scaffold, appBar). routeInformationParser, routerDelegate, routeInformationProvider from app_routes. builder: EasyLoading.init(UpgradeAlert(child: child)). So theme is dark by default; UpgradeAlert wraps for store update.

---

## GoRouter (app_routes.dart)

**appRoutes** – GoRouter(initialLocation: AppRoutes.initialRoute '/', navigatorKey: rootNavigatorKey, debugLogDiagnostics, routerNeglect). routes: (1) GoRoute path / → SplashScreen. (2) ShellRoute navigatorKey _shellNavigatorKey, pageBuilder NoTransitionPage(LayoutScaffold1(location: state.uri, child: child)), routes: home, photoshoots, settings, inbox, notifications, dashboard (each with nested). Then standalone routes: viewProposal, login, resetPassword, otp, signup, forgotPassword, terms, privacy. errorBuilder: go home, return Scaffold. redirectToLogin(state): if !AuthController().isLoggedIn set redirectAfterLogin (full path with params resolved), Get.delete LoginController, return '/login'.

**Shell children** – /home (HomeScreen), /photoshoots (PhotoshootScreen), /settings (SettingScreen), /inbox (InboxScreen), /notifications (NotificationsScreen), /dashboard (DashboardScreen). Each has nested routes (e.g. home has photographer-profile/:photographerId, package-detail). Paths use AppRoutes.*. Web: some routes redirect or openUrl to sync URL.

---

## AppRouteList (app_routes_list.dart)

Class with methods that return GoRoute. Examples: loginScreen(path), signupScreen, forgotPassword, resetPasswordScreen(path), otpScreen(path, builder with extra email), photographerProfileScreen (path photographer-profile/:photographerId, decodeBookingId, optional chatId/bookingId in path or extra, builder PhotographerScreen(id, chatId, bookingId)), createabooking (path create-booking-screen/:photographerid, redirect if isMe(photographer) to profile else if not logged in redirectAfterLogin and return login, builder CreateBookingScreen(id, packageDetailId)), messageDetailScreen (path chat/:id/:chatId, redirect redirect(context), builder MessagingScreen(id, chatId, name, avatar from extra)), createChatAndMessage (path create-chat-and-message/:photographerId, FutureBuilder createChat then redirect to send-a-message), sendAMessage (path sendamessage/:chatId), photoshootDetailScreen (path photoshoot-details/:id, ViewBookingDetailScreen(bookingId)), photoshootHistoryDetailScreen (path photoshoot-detail-hisory/:history-id), bookingsHistory, profileScreen (path profile/:index, Get.delete ProfileController ReviewsController, ProfileScreen(currentIndex)), checklistScreen, packagesDetailScreen, and others. All use Utils/functions/encryption encodeBookingId/decodeBookingId for ids in path. redirect(context) and redirectToLogin(state) used where auth required.

---

## Route constants (routes.dart)

AppRoutes.initialRoute '/', homeScreen 'home', loginScreen 'login', photoshootsScreen 'photoshoots', photographerProfileScreen 'photographer-profile', messageDetailScreen 'chat', createBooking 'create-booking-screen', dashbaordScreen 'dashboard', calenderScreen 'calender', packagesScreen 'packages', profileScreen 'profile', accountScreen 'account', settinScreen 'settings', inboxScreen 'inbox', notificationScreen 'notifications', resetPasswordScreen 'reset-password/:code', otpScreen 'otp-verification-screen', signupScreen 'signup', forgotPassword 'forgot-password', termsAndConditions, privacyPolicyScreen 'privacy-policy', bookmarkedUserScreen 'bookmarkeduser', revenueScreenScreen 'revenue', leaderBoardScreen 'leaderboard', checklistScreen 'checklist', photoshootDetailScreen 'photoshoot-details', photoshootDetailHistoryScreen 'photoshoot-detail-hisory', sendinviteScreen 'send-invite', becomePhotographerScreen 'become-photographer', onBoardAsPhotographerScreen 'onboard-as-photographer', viewProposal, createProposal, etc. Use these strings when building paths or navigating.

---

## Flow

1. main() runs storage, AuthController, tryAutoLogin, Firebase, dotenv, Sentry, runApp RestartWidget(MyApp).
2. MyApp build: InitialBindings register controllers. Router shows initialLocation /. GoRouter builds route tree: / → SplashScreen; shell routes under LayoutScaffold1.
3. SplashScreen checks connection and tryAutoLogin; navigates to dashboard (if verified photographer) or home. So user lands on splash then immediately on home or dashboard (or no-connection page).
4. All other navigation: shell routes show LayoutScaffold1 with bottom bar and child = current route widget. Standalone routes (login, signup, etc.) show without shell. redirectToLogin sends unauthenticated users to login and saves path in redirectAfterLogin.
