# Auth module – detailed

Everything for login, signup, OTP, forgot password, and reset password. The “am I logged in?” state lives in **splash/auth_controller.dart**; all auth API calls live in **backend/auth.dart**.

---

## Where it lives

| Location | What |
|----------|------|
| `lib/auth/` | Screens, controllers, models, widgets for auth flows. |
| `lib/splash/auth_controller.dart` | Global auth state (tryAutoLogin, logout, isLoggedIn, redirectAfterLogin, isVerifiedPhotographer). |
| `lib/backend/auth.dart` | All auth API calls (login, refresh, verify, signup, forgot, OTP, logout, me, etc.). |

---

## Auth folder structure

```
lib/auth/
├── controller/
│   ├── login_controller.dart      # Form state, login(), signup(), forgetPassword()
│   ├── signup_controller.dart     # Signup form, OTP, verify
│   └── reset_password_controller.dart  # Reset password form
├── models/
│   ├── login.dart                 # LoginModel, TokenData (fromJson for API)
│   └── signup.dart                # SignupModel
├── screens/
│   ├── login_screen.dart
│   ├── signup_screen.dart
│   ├── otp_verification_screen.dart
│   ├── reset_password_screen.dart
│   └── forgot-password/
│       ├── forget_password_screen.dart
│       ├── forgot-password-app.dart
│       └── forgot-password-web.dart
├── widgets/
│   ├── reused_widgets.dart
│   └── web-resued-widget.dart
└── message.dart                   # Shared message/validation strings
```

---

## LocalStorage keys (LocalStorage('nyoko'))

Used by auth and backend/auth:

| Key | Set by | Meaning |
|-----|--------|---------|
| token | Auth.login, Auth.refreshToken, Auth.verifyToken | JWT access token |
| refresh | Auth.login | JWT refresh token (backend uses this key; lib/common.dart legacy uses 'refreshToken') |
| user_id | Auth.login (from JWT payload) | User id at login time |
| id | Auth.me() | Current user id from /user/me/ |
| username | Auth.me() | Current username |
| email | Auth.me() | Current email |
| phone | Auth.me() | Current phone |
| role | Auth.me() | e.g. 'photographer', 'user' |
| data_verified | Auth.me(), setDataVerified() | Photographer verification flag |
| published | Auth.me() | Profile published flag |
| is_staff | Auth.login (from JWT) | Admin flag |
| device_token | AuthController.updateDeviceToken | FCM token (optional) |

**Note:** Prefer **Auth.refreshToken()** and **Auth.verifyToken()** in backend/auth.dart. The top-level **lib/common.dart** has its own refreshToken/verifyToken that use slightly different keys and paths; they are legacy.

---

## AuthController (splash/auth_controller.dart) – detail

**Lifecycle:** Put in InitialBindings; onInit() calls tryAutoLogin().

**Key methods:**

- **tryAutoLogin()** → Returns `Future<bool>`. Calls Auth.verifyToken(); if 200, sets isLoggedIn = true, updateDeviceToken(), return true. Else calls Auth.refreshToken(); if 200, isLoggedIn = true, return true. Else isLoggedIn = false, return false.
- **updateDeviceToken()** → Gets FCM token (web uses vapidKey), POST to `/user/add/device/token/` with body `{ device_token }`, isauthenticated: true. Saves device_token to storage on mobile.
- **logout(context)** → Calls Auth.logout() (clears backend state, deletes device token from API, Google sign out, Analytics.resetAnalytics). Then storage.clear(). Then Notifications.disconnect(). Then Get.delete for: LoginController, PhotoshootController, NotificationController (x2), ProfileController, ChatControllerGetx. BottombarController.onUpdated(0). GoRouter go to `/home?logout`.
- **setDataVerified()** → Sets storage 'data_verified' = true (e.g. after approval).

**Getters (all read from storage):**

- isUserLoggedIn, isAuth (token != null), getUserId, getMyId(), getPhone, getUsername, getUserEmail
- **isVerifiedPhotographer** – currently has an early `return false` in the code, so it always returns false. Intended logic: data_verified == true and role == 'photographer'.
- isDataVerified (data_verified == true), isAdmin (is_staff == true)
- **redirectAfterLogin** – path to navigate to after login; set by redirectToLogin() in app_routes when a protected route is hit unauthenticated.

**Important:** When adding photographer-only flows, fix isVerifiedPhotographer (remove the early return and use storage correctly).

---

## LoginController (auth/controller/login_controller.dart) – detail

**State:** emailController, passwordController (Rx<TextEditingController>), showPass, error (Rx).

**Methods:**

- **login(context, { email, password, required isWeb })**  
  1. EasyLoading.show.  
  2. Auth.login(email, password, context).  
  3. Auth.me().  
  4. If status == 200: lazyPut ChatControllerGetx, BottombarController, SettingController; InitializationController.refreshApp(); EasyLoading.dismiss(); isLoggedIn = true; Analytics.linkUser; then if redirectAfterLogin non-empty, handle special paths (sendamessage, createBooking, createChatAndMessage) and Auth.checkBlocked, else GoRouter.go(redirect); clear redirectAfterLogin. If no redirect: if isVerifiedPhotographer go /dashboard else go /home. Return 200.  
  5. 401 → error = invalidPassword, dismiss loading, return 401.  
  6. 500 → showError server error.  
  7. On exception: show dialog with error.
- **signup(context)** → reset(), Get.delete SignupController, push /signup.
- **forgetPassword(context)** → reset(), Get.delete ResetPasswordController, push /forgot-password.
- **reset()** → clear email/password text and error.
- **showPassword()** → toggle showPass.

dispose() calls Get.delete<LoginController>().

---

## SignupController (auth/controller/signup_controller.dart) – detail

**State:** name, phone, email, password (and confirm) controllers; otpController, otpFocusNode; formKey2; showPass/showPass1; error, isError.

**Flow:** Submit signup → Auth.signUp(signupModel). On success, navigate to OTP screen. On OTP screen, user enters OTP → Auth.verifyEmail(email, otp). On success, can redirect to login or home. resendActivation calls Auth.resendActivation(email).

---

## ResetPasswordController (auth/controller/reset_password_controller.dart)

Handles reset-password form (code from email link + new password). Calls backend to reset password; on success navigates accordingly.

---

## Backend Auth (lib/backend/auth.dart) – method list

All static methods on class **Auth**. Storage = LocalStorage('nyoko').

| Method | HTTP | Path / action | Notes |
|--------|------|----------------|-------|
| login(email, password, context) | POST | /auth/jwt/create | Body: email, password. On 200: parse JWT, save token, refresh, user_id, is_staff. |
| refreshToken() | POST | /auth/jwt/refresh | Body: refresh (from storage key 'refresh'). On 200: save data['access'] as token. |
| verifyToken() | POST | /auth/jwt/verify/ | Body: token. On 200: Auth.me(). On 401: refresh. Returns status. |
| me() | GET | /user/me/ | isauthenticated: true. On 200: save id, phone, username, email, data_verified, published, role. |
| signUp(signup) | POST | (registration endpoint) | Returns response. |
| forgotPassword(email) | POST | /user/password_reset/ | Body: email. |
| verifyEmail(email, otp) | POST | /user/verify/otp/ | Body: email, otp. Returns token etc. on success. |
| resendActivation(email) | POST | /user/resend/otp/ | Body: email. |
| verifyInvite(code) | POST | /user/verify/invite/ | Body: code. |
| checkBlocked(userId, photographerId) | POST | /user/check/blocked/ | Body: user_id, photographer_id. Returns is_blocked. |
| autoLogin(token, refreshToken, context) | - | - | Saves token, refresh, user_id, is_staff; Auth.me(); lazyPut Chat, Bottombar, Setting; InitializationController.refreshApp(); isLoggedIn = true. |
| logout() | DELETE | /user/add/device/token/ | Body: device_token. Then GoogleSignIn.signOut(), Analytics.resetAnalytics(). Does not clear storage (AuthController.logout does storage.clear()). |

---

## Models

- **LoginModel** – email, password, error, token, refreshToken. fromJson uses json['access'] and json['refresh']. toJson for request: email, password.
- **TokenData** – from JWT payload: tokenType, userId, isStaff, exp, email. Used to save user_id and is_staff after login.
- **SignupModel** – fullName, email, phone, password, etc.; toMap() for signup API.

---

## Routes

- Login: `/login` (AppRoutes.loginScreen)
- Signup: `/signup`
- OTP: `/otp-verification-screen`
- Forgot: `/forgot-password`
- Reset: `/reset-password/:code`

Defined in `Utils/consts/routes.dart`; builders in `Utils/routes/app_routes_list.dart`. Protected routes use **redirectToLogin(state)** in app_routes.dart: if not isLoggedIn, set AuthController.redirectAfterLogin = target path, Get.delete LoginController, return path to login screen.

---

## Flow summary

1. **App start** → Splash calls AuthController.tryAutoLogin() (verify then refresh); sets isLoggedIn; navigates to home.
2. **Protected route** → redirectToLogin sets redirectAfterLogin and sends user to /login.
3. **Login** → LoginController.login() → Auth.login() → Auth.me() → save user to storage → refreshApp() → navigate to redirectAfterLogin or /dashboard (if verified photographer) or /home.
4. **Signup** → SignupController → Auth.signUp → OTP screen → Auth.verifyEmail → redirect.
5. **Forgot** → Forgot screen → Auth.forgotPassword(email) → user gets email → Reset screen with code → ResetPasswordController → backend reset.
6. **Logout** → AuthController.logout() → Auth.logout() (device token delete, Google sign out, analytics reset) → storage.clear() → disconnect socket → delete listed controllers → go /home?logout.

---

## For the next developer

- Fix **isVerifiedPhotographer** (remove early `return false`) when you need photographer-specific redirects.
- Use **Auth.refreshToken/verifyToken** from backend/auth; avoid relying on lib/common.dart token helpers (wrong storage key for refresh).
- When adding new global state cleared on logout, add the corresponding Get.delete in **AuthController.logout()** so state is clean after logout.
