# Splash – full doc

First screen and global auth state. SplashScreen runs tryAutoLogin then navigates. AuthController holds session; LifecycleController refreshes data when app resumes. No separate “splash controller” – logic is in AuthController and the screen.

---

## Where things live

- **splash/splash_screen.dart** – SplashScreen. First route (/). Checks internet, tryAutoLogin, then go dashboard or home (or home if not logged in). NoInternetPage on no connection.
- **splash/auth_controller.dart** – AuthController (GetX). Global session: tryAutoLogin, isLoggedIn, logout, redirectAfterLogin, getMyId, isMe, isVerifiedPhotographer, setDataVerified, updateDeviceToken, etc. In InitialBindings. Full detail in AUTHENTICATION.md.
- **splash/lifecycle-controller.dart** – LifecycleController. Listens to app lifecycle; on resumed calls refreshControllers() (getUnreadMessagesCount if logged in). In InitialBindings.
- **splash/no_connection.dart** – NoInternetPage. Shown when InternetConnectionChecker has no connection. onRetry callback: retry then push SplashScreen again. retryInternetConnection in app_routes.dart does the same.

---

## SplashScreen

StatefulWidget. AuthController controller = Get.find(). initState: _navigateAfterDelay() which immediately calls _checkLoginStatus() (no delay).

**_checkLoginStatus()** – InternetConnectionChecker.instance.hasConnection. If false: Navigator.push NoInternetPage(onRetry: () => retryInternetConnection(context)). If true: await controller.tryAutoLogin(). If true: if isVerifiedPhotographer go /dashboard else go /home. If tryAutoLogin false: go /home, Notifications.disconnect(). So guest always lands on home.

**retryInternetConnection** – local method: check connection again, if true push SplashScreen (replace current). app_routes.retryInternetConnection(context) is similar – used from no_connection retry.

**build** – LayoutBuilder: maxWidth > 600 → splashScreenWeb(context) else splashScreen(). splashScreen(): Scaffold, body Center with Container and DecorationImage assets/splash.gif. splashScreenWeb(): Scaffold, Center, SizedBox width 30% of screen, Image assets/splash_web.gif.

---

## LifecycleController

GetxController with WidgetsBindingObserver. onInit: addObserver(this). didChangeAppLifecycleState: if state == resumed and !kIsWeb, refreshControllers(). refreshControllers: if isLoggedIn get ChatControllerGetx and call getUnreadMessagesCount(). onClose: removeObserver. So on resume we refresh unread count for the badge.

---

## NoInternetPage

StatelessWidget. Takes onRetry. Shows no-internet message and a retry button that calls onRetry. Typically onRetry = () => retryInternetConnection(context) which rechecks and pushes SplashScreen.

---

## Flow

1. App starts, GoRouter initialLocation / → SplashScreen.
2. SplashScreen initState → _checkLoginStatus. Check internet → if no, show NoInternetPage; if yes, tryAutoLogin.
3. tryAutoLogin (AuthController): verifyToken then maybe refreshToken; set isLoggedIn. Return true/false.
4. If true and verified photographer → go /dashboard. If true and not → go /home. If false → go /home, Notifications.disconnect().
5. User never “stays” on splash – we always navigate. Retry from no-connection brings us back to splash and we run the same check again.
