# Settings module (`lib/screens/settings/`)

Settings, profile, and account management: main settings screen, terms/privacy, feedback, invite, account (password, email, revenue, delete, blocked), profile (view/edit, portfolio, liked photos, visited locations).

---

## Folder structure

```
lib/screens/settings/
├── setting-controller.dart           # SettingController (main settings logic)
├── widgets/
│   ├── settingTile.dart
│   ├── reused-widgets.dart
│   ├── field-shimmer-loader.dart
│   └── buttons.dart
├── screens/
│   ├── settings-screen.dart          # Main settings
│   ├── terms-and-conditions-screen.dart
│   ├── privacypolicy.dart
│   ├── invite.dart
│   ├── feedback.dart
│   └── account/
│       ├── account-screen.dart
│       ├── account-web.dart
│       ├── account-app.dart
│       ├── change_password_screen.dart
│       ├── change_email_screen.dart
│       ├── delete_account.dart
│       ├── revenue.dart
│       ├── account_setting_controller.dart
│       ├── blocked_model.dart
│       └── widgets/ (withdraw.dart, account-setting-list.dart)
├── profile/
│   ├── controller/
│   │   ├── profile-controller.dart   # ProfileController
│   │   ├── user-profile-controller.dart
│   │   ├── porfolio_controller.dart  # PortfolioController
│   │   └── visited_locations_controller.dart
│   ├── screens/
│   │   ├── profile-screen.dart
│   │   ├── profile-screen-web.dart
│   │   ├── profile-screen-app.dart
│   │   └── visited_locations_screen.dart
│   ├── tabs/
│   │   ├── profile-tab.dart
│   │   ├── profile-tab-web.dart
│   │   ├── portfolio-tab.dart
│   │   ├── liked-photos.dart
│   │   ├── edit-profile-tab.dart
│   │   └── edit-profile-web.dart
│   └── widgets/
│       ├── profilewidgets.dart
│       ├── portfolio_upload_btton.dart
│       ├── portfolio_element.dart
│       ├── inpurfeild.dart
│       └── about-section.dart
└── account_settings/
    ├── account_setting_controller.dart  # AccountController
    ├── blocked_model.dart
    ├── widgets/ (withdraw, account-setting-list)
    └── screens/ (revenue, delete_account, change_password_screen, change_email_screen)
```

---

## SettingController (`setting-controller.dart`)

**Role:** Main settings: feedback, invite, profile switch, approval status. Used by settings screen and related flows.

**State:**
- `selectedTab`, `isSelected` (RxInt)
- `authController` (Get.find<AuthController>)
- `termsAndConditionsUrl`, `privacyPolicyUrl` (strings)
- Contact form: `emailController`, `questionController`, `detailsController` (TextEditingController)
- `areYouPhotographer` (RxBool), `formKey` (GlobalKey<FormState>)
- `error`, `isAbleToRequest` (RxString), `isError` (RxBool)

**Methods:**
- **clearFeilds()** – Clears contact form and error state.
- **shareFeedback(context, fullname, email, isWeb)** – Validates; calls `CommonFunctinalities.sendFeedback(FeedbackModel(...))`. On 201: success message, Analytics; on failure: error. Uses WebReusedWidgets().successMessageBox on web.
- **inviteOther(context, isWeb)** – Validates email; `CommonFunctinalities.sendInvite(InviteModel(email))`. On 201: success; else failure dialog.
- **onCancel(context, isWeb)** – clearFeilds; on web navigates to dashboard or home by role; else pop.
- **isProfileSubmittedForApproval()** – Calls `Profile.profileSubmittedForApproval()`; sets `isAbleToRequest`. If result 'approved', sets storage `data_verified` = true. Returns the status string.
- **switchToEditProfile(context, isWeb)** – If not verified photographer: EasyLoading, `Profile.switchProfile()`. Then Get.put ProfileController, getFullProfile(), initializeController(), pop, dismiss loading. Refreshes ChatControllerGetx unread count, BottombarController.onUpdated(4). Navigates to settings profile tab (encodeBookingId(0)).
- **switchProfile(context, isWeb)** – EasyLoading, `Profile.switchProfile()`. On done: dismiss, isSelected=0, refresh chat unread, bottombar.onUpdated(0). Navigate: if value "user" go home else dashboard (replace on web, go on app).

**Dependencies:** AuthController, CommonFunctinalities (backend/common), Profile (backend/profile), Analytics, ChatControllerGetx, BottombarController, AppRoutes, WebReusedWidgets, SuccessMessageScreen, auth/message (ScreenArguments).

---

## ProfileController (`profile/controller/profile-controller.dart`)

**Role:** Load and edit user profile, photographer profile, portfolio, currency, become photographer.

**State:**
- `profile` (Rx<ProfileModel>), `photographerProfile` (Rx<PhotographerFullProfile>)
- `portfolioController` (Get.put PortfolioController)
- `isLoading`, `isProfileLoadin`, `error`, `isError`, `transactions` (Rx<TransactionModel>)
- Form: `firstName`, `lastName`, `gender`, `homeAdress`, `dobController`, `initialValue`, `phoneController`, `languageController`, `bioController`, `cameraController`, `otherEquipmentController`
- `selectedCurrency`, `currency`, `genderOptions`, `selectedDate`, `formKey`

**Methods:**
- **getProfile()** – Profile.getProfile(), then initializeController().
- **getFullProfile()** – getProfile(), then SearchData().getPhotographerProfileById(profile.value.id) → photographerProfile. If verified photographer, portfolioController.getPortfolioBe(). Then initializeController().
- **getProfilePortfolio()** – getProfile() + portfolioController.getPortfolioBe().
- **initializeController()** – Fills form from profile (firstName, lastName, gender, homeAdress, dob, phone, language, bio, camera).
- **editProfile(context, {goBackToFirstTab})** – Validates profile/cover photo, age ≥18, form. Builds ProfileModel, calls Profile.updateProfile(profileModel). On success can navigate.
- **uploadCoverPhoto** / **uploadProfilePhoto** – Path or web (Uint8List); Profile.updateCoverPhoto/updateProfileImage or updateCoverImageWeb/updateProfileImageWeb.
- **becomePhotographer()** – Profile.becomeAPhotographer().
- **getCurrency()** – Profile.getCurrency(); **updateCurrency(code)** – Profile.updateCurrency(code).
- **reset()** – Disposes text controllers.

**Dependencies:** backend/profile, backend/search, backend/transactions, models (profile, photogapherProfile, currency, transection), PorfolioController, common (monthName), AuthController, Utils (image_picker, parse_error, validation errors).

---

## AccountController (`account_settings/account_setting_controller.dart`)

**Role:** Change email, change password, blocked users, account actions.

**State:** `isSelected`, `showPassword` (x3), `error`, `isError`, `passwordController`, `newEmailController`, `repatEmailController`, `newPasswordController`, `confirmPasswordController`, `usernameController`, `isLoading`, `blockedUsers` (RxList<BlockedModel>).

**Methods (typical):** **onChangeEmail(context, isWeb)** – Validates password and new/repeat email; UpdateEmailModel; Profile.setEmail(). **Change password** – UpdatePasswordModel; Profile.setPassword(). **Blocked users** – Load and list blocked users (BlockedModel). Other account screens (revenue, delete) use backend/profile and backend/user as needed.

**Dependencies:** backend/profile, backend/user, models (updateemail, updatepassword), AuthController, SettingController, blocked_model, AppRoutes, parse_error, validation.

---

## Other controllers

- **PortfolioController** (`porfolio_controller.dart`) – Portfolio list, add/delete; calls backend/portfolio.
- **UserProfileController** – User profile view (e.g. for visited profile).
- **VisitedLocationsController** – Visited locations list/screen.

---

## Backend used

- **backend/profile.dart** – getProfile, updateProfile, updateProfileImage, updateCoverPhoto, becomeAPhotographer, profileSubmittedForApproval, switchProfile, getCurrency, updateCurrency, setEmail, setPassword, etc.
- **backend/common.dart** – sendFeedback, sendInvite.
- **backend/search.dart** – getPhotographerProfileById.
- **backend/transactions.dart** – payments/transactions for revenue.
- **backend/user.dart** – Used for account-related API (e.g. blocked, delete).

---

## Routes

Settings and sub-routes are under the shell; paths use AppRoutes.settinScreen, AppRoutes.profileScreen, AppRoutes.accountScreen, etc. (see Utils/consts/routes.dart and app_routes_list.dart). Profile tab index is encoded with encodeBookingId(0) in some navigations.
