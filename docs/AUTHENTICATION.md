# Authentication – full doc

Everything that touches login, signup, tokens, session, and logout. Backend auth API lives in backend/auth.dart; global session state in splash/auth_controller.dart; screens and form logic in auth/.

---

## Where things live

- **backend/auth.dart** – Auth class. All auth API calls (login, signup, verify, refresh, me, forgot password, OTP, logout). Same LocalStorage('nyoko') as the rest of the app.
- **splash/auth_controller.dart** – AuthController (GetX). Global: isLoggedIn, tryAutoLogin, logout, redirectAfterLogin, getMyId, isMe, isVerifiedPhotographer, isDataVerified, isAdmin, setDataVerified. Registered in InitialBindings. This is the single source of “am I logged in” and “who am I”.
- **auth/controller/** – LoginController, SignupController, ResetPasswordController. Form state and “what happens after submit”. Not in InitialBindings; put when you open the screen, deleted on logout (LoginController) or when navigating away.
- **auth/screens/** – LoginScreen, SignupScreen, OtpVerificationScreen, ForgotPasswordScreen (forget_password_screen.dart), ResetPassScreen. Forgot has app/web variants (ForgotPasswordApp, ForgotPasswordWeb).
- **auth/models/** – login.dart (LoginModel, TokenData), signup.dart (SignupModel).
- **auth/widgets/** – reused_widgets, web-resued-widget for auth UI.
- **auth/message.dart** – auth-related strings if any.

---

## Token and storage

After login we store in LocalStorage('nyoko'):

- **token** – JWT access token. Sent as Bearer in every authenticated request.
- **refresh** – refresh token. Used only by Auth.refreshToken() to get a new access token.
- **user_id** – from JWT payload (TokenData.userId) at login.
- **is_staff** – from JWT payload (TokenData.isStaff).

After Auth.me() we also store:

- **id** – from /user/me/ response (this is what we use as “current user id” everywhere).
- **username**, **email**, **data_verified**, **published**, **role**, **currency** (currency is response.currency.code).

So: login stores token + refresh + user_id + is_staff; then we call me() and overwrite/append id, username, email, role, etc. Role is 'user' or 'photographer'. data_verified is used to know if photographer is approved.

---

## Backend Auth (auth.dart)

**login(email, password, context)**  
POST /auth/jwt/create with email, password. 200: decode response to LoginModel (access, refresh). Decode JWT payload (middle part base64), parse to TokenData (user_id, is_staff, etc.). Store token, is_staff, refresh, user_id. Return status. Does not call me() – LoginController calls Auth.me() after login.

**signUp(SignupModel)**  
Splits fullName into first_name (first word) and last_name (rest). POST /auth/users/ with first_name, last_name, phone, email, password, re_password. Returns raw Response so caller can check statusCode (201, 400, 500) and body.

**verifyToken()**  
GET token from storage. If null return 0. POST /auth/jwt/verify/ with body { token }. 200 → call me(). 401 → call refreshToken() (to try to recover). Returns status code.

**refreshToken()**  
GET 'refresh' from storage. POST /auth/jwt/refresh with body { refresh }. 200 → decode, set token = data['access'], return 200. Else throw. No me() call here.

**me()**  
GET /user/me/ with Bearer token. 200: decode body, set in storage: id, username, email, data_verified, published, role, currency (from currency.code).

**emailCheck(email)**  
GET /user/check/email/$email. Returns status code. Used before signup to see if email already exists (406 = exists, 200 = ok).

**forgotPassword(email)**  
POST /user/password_reset/ with { email }. Returns status code.

**verifyEmail(email, otp)**  
POST /user/verify/otp/ with { email, otp }. 200 return "success". Else parse body for error or throw with SystemErrorMessages.otpVerificationFailed.

**resendActivation(email)**  
POST /user/resend/otp/ with { email }. Returns Response (caller checks statusCode).

**verifyInvite(code)**  
POST /user/verify/invite/ with { code }. Returns status code.

**checkBlocked(userId, photographerId)**  
POST /user/check/blocked/ with user_id, photographer_id. 200: return data["is_blocked"]. Used on login when redirecting to create-booking or send-message to see if we should block navigation.

**logout()**  
Read device_token from storage. If not empty, DELETE /user/add/device/token/ with body { device_token }, auth true. Then storage.deleteItem('device_token'). Does not clear the rest of storage – AuthController.logout() does storage.clear() after calling Auth.logout().

---

## AuthController (splash)

**onInit** – calls tryAutoLogin().

**tryAutoLogin()**  
Call Auth.verifyToken(). If 200: isLoggedIn = true, updateDeviceToken(), return true. Else call Auth.refreshToken(). If 200: isLoggedIn = true, return true. Else isLoggedIn = false, return false. So: one verify, if fail one refresh, then we know.

**updateDeviceToken()**  
Web: requestPermission, getToken(vapidKey), POST /user/add/device/token/ with device_token, auth true. App: getToken(), same POST, then storage.setItem('device_token', deviceToken).

**logout(context)**  
Auth.logout(), storage.clear(), Notifications.disconnect(), Get.delete for LoginController, PhotoshootController, NotificationController (twice in code), ProfileController, ChatControllerGetx, MessagingController. Then BottombarController.onUpdated(0), GoRouter go to /home?logout.

**redirectAfterLogin** – string. Set by redirectToLogin in app_routes when user hits protected route without login. After successful login we go to this path then clear it.

**getMyId()** – storage.getItem('id').

**getUserId** – same.

**isMe(id, { username })** – true if storage id or username matches. Used to e.g. prevent photographer from booking themselves.

**isAuth** – token != null in Auth.storage.

**isVerifiedPhotographer** – storage data_verified is true and role == 'photographer'.

**isDataVerified** – storage data_verified == true.

**isAdmin** – storage is_staff == true.

**setDataVerified()** – delete then set data_verified = true. Used when we get approval (e.g. notification deep link).

**refreshToken() / verifyToken()** – just forward to Auth.

---

## LoginController

**State:** emailController, passwordController, showPass, error.

**login(context, { email, password, isWeb })**  
EasyLoading show. Call Auth.login(email ?? emailController.text, password ?? passwordController.text). Then Auth.me(). If status 200: lazyPut ChatControllerGetx, BottombarController, SettingController; InitializationController.refreshApp(); EasyLoading dismiss; set AuthController().isLoggedIn = true. Then redirect: if redirectAfterLogin not empty, handle it (if path contains sendamessage/createBooking/createChatAndMessage, get Uid, if not isMe(photographerId) then Auth.checkBlocked; if blocked go home else go redirect or photographer profile; if isMe go to own photographer profile; else just go redirect; clear redirectAfterLogin). If redirect was empty: if isVerifiedPhotographer go /dashboard else go /home, dismiss. On 401: dismiss, error = invalidPassword. On 500: showError serverError. On exception: back, show SimpleDialog with error. dispose: Get.delete<LoginController>.

**signup(context)** – reset, delete SignupController, push /signup.

**forgetPassword(context)** – reset, delete ResetPasswordController, push /forgot-password.

---

## SignupController

**State:** nameController, phoneNumberController, emailController, passwordController, passwordController2, showPass1, showPass, error, isError, otpController, otpFocusNode, formKey2.

**signup(context)**  
If password != passwordController2: isError, error = passwordsDoNotMatch, scroll to top. Else EasyLoading show, Auth.emailCheck(email). Dismiss. If 406: clear error, resendOTP(fromSignup: true), push OTP screen with extra { email }. If not 200: scroll, isError, error = emailAlreadyExist. Else build SignupModel, Auth.signUp(signupModel). 201: clear error, web maybe completeRegistrationEventFacebookPixel, push OTP with extra { email }. 400: scroll, decode body, isError, error = value[0]. 500: isError, error = unableToSignIn. Dismiss in all cases.

**verifyOtp(context, email, isWeb)**  
If otp empty: isError, error = emptyOtp, return. EasyLoading show. Auth.verifyEmail(email, otp). If "success" and password not empty: LoginController().login(context, email: ..., password: ..., isWeb). If status != 200 go to login replace. On catch: isError, error from parseError (or invalidVerificationCode for "Invalid OTP"). finally dismiss.

**resendOTP({ fromSignup })**  
Auth.resendActivation(emailController.text). 200: if !fromSignup set success message; after 2 sec clear error. Else isError, error = body.

---

## ResetPasswordController

**State:** emailController, codeController, passController, npassController, iserr, error, formKey, showPass, showPass2.

**forgetPassword(context, isWeb)**  
If email empty: iserr, error = emptyEmailField. If email regex fail: invalidEmail. EasyLoading show, unfocus. Auth.forgotPassword(email). Then: iserr false, error "", dismiss. If 200 push ResetPassScreen. Else iserr, error = emailNotFound.

**resetPassword(context)**  
If any field empty: iserr, error = pleaseFillAllFields. Else if form validate: if pass != npass: iserr, passwordsDoNotMatch. Else unfocus, EasyLoading show. UserData().resetPassword(code, pass). Dismiss. If "success": snackbar, delete LoginController, replace /login. Else iserr, error = value or unknownErrorMessage. catch: dismiss, iserr, error = jsonEncode(e).

Note: reset password API is UserData().resetPassword (backend/user.dart), not Auth. So forgot = Auth.forgotPassword (sends email); actual reset = UserData (sends code + new password).

---

## Screens

**LoginScreen** – Puts LoginController. LayoutBuilder: width > 600 web() else app(). Form with email, password, show/hide password. If redirectAfterLogin set, show orange banner “login to continue”. Submit calls controller.login. Links: signup, forget password. Validators from Utils/functions/validators.

**SignupScreen** – SignupController. Form: name, phone, email, password, confirm password, privacy checkbox. Submit controller.signup. Link to login.

**OtpVerificationScreen** – Takes required email (from route extra). Puts SignupController. OTP input, verify button (verifyOtp), resend (resendOTP). Web/app layout. After verify we either auto-login and stay or go to login.

**ForgotPasswordScreen** – Puts ResetPasswordController. LayoutBuilder: web = ForgotPasswordWeb, app = ForgotPasswordApp. Just email field and submit (forgetPassword). No code/password here – that’s ResetPassScreen.

**ResetPassScreen** – Reset password form: code (from email link), new password, confirm. ResetPasswordController.resetPassword. On success replace with /login.

---

## Routes

/login, /signup, /otp-verification-screen (extra: email), /forgot-password, /reset-password/:code. All standalone (no shell). redirectToLogin in app_routes sets redirectAfterLogin and returns /login when you hit a protected route; after login we use redirectAfterLogin to go back.

---

## Models

**LoginModel** – email, password, error, token, refreshToken. fromJson only sets token = json['access'], refreshToken = json['refresh']. isValid (email and password not empty), hasError, reset, setError, toJson.

**TokenData** – tokenType, userId, isStaff, exp, email. fromJson from JWT payload (user_id, is_staff, etc.). Used in Auth.login to store user_id and is_staff before me().

**SignupModel** – email, password, fullName, phonenumber, privacyPolicy, error. isValid (all filled + privacy), toMap for API. signUp sends first_name, last_name, phone, email, password, re_password.

---

## Flow summary

1. App start: AuthController.onInit → tryAutoLogin (verify then maybe refresh). Splash then goes home or dashboard or stays guest.
2. Login: LoginScreen → LoginController.login → Auth.login + Auth.me → store token/refresh/id/role/etc. → set isLoggedIn → redirect to redirectAfterLogin or home/dashboard. If coming from create-booking/send-message we check isBlocked.
3. Signup: SignupScreen → emailCheck (406 → go OTP to “verify existing”), else signUp → 201 → OTP screen with email. OTP screen verifyOtp → verifyEmail → then login with same email/password → home or login if fail.
4. Forgot: enter email → forgotPassword → 200 → push ResetPassScreen. Reset: enter code + new password → UserData.resetPassword → success → replace /login.
5. Logout: AuthController.logout → Auth.logout (device token delete), storage.clear(), disconnect notifications, delete a bunch of controllers, go /home?logout.
