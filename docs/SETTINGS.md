# Settings – full doc

Main settings screen, profile (view/edit, portfolio), account (password, email, currency, blocked, delete, revenue, payment), and related screens (terms, privacy, feedback, invite, bookmarked users, become photographer, packages). SettingController for settings-level actions; ProfileController and PortfolioController for profile; AccountController for account.

---

## Where things live

- **settings/setting-controller.dart** – SettingController. shareFeedback, inviteOther, switchProfile, switchToEditProfile, isProfileSubmittedForApproval, onCancel. In InitialBindings.
- **settings/screens/** – settings-screen (SettingScreen), terms-and-conditions-screen, privacypolicy, invite, feedback, bookmarkeduser-screen. account/ – account-screen, account-app, account-web.
- **settings/profile/** – controller (profile-controller, porfolio_controller), screens (profile-screen, profile-screen-app, profile-screen-web), tabs (profile-tab, profile-tab-web, edit-profile-tab, edit-profile-web, portfolio-tab), widgets (profilewidgets, portfolio_upload_btton, portfolio_element, inpurfeild, about-section).
- **settings/account_settings/** – account_setting_controller (AccountController), blocked_model, widgets (account-setting-list), screens (change_password, change_email, change_currency, blocked_users, delete_account, revenue, payment), payment/ (payment.dart, widgets: add_creditcard, paypal_connect, storage_connect_button, storage_connected, income/).
- **settings/widgets/** – settingTile, reused-widgets, field-shimmer-loader, buttons.

---

## SettingController

**State:** selectedTab, isSelected, authController, chatControllerGetx, emailController, questionController, detailsController (feedback/invite), formKey, areYouPhotographer, error, isAbleToRequest, isError. termsAndConditionsUrl, privacyPolicyUrl.

**clearFeilds()** – Clear feedback/invite fields and errors.

**shareFeedback(context, fullname, email, isWeb)** – If question or details empty set error pleaseFillAllFields. Else if form validate: EasyLoading show, CommonFunctinalities.sendFeedback(FeedbackModel(...)). 201: success args (Thank you, pop twice). Web: onPressed pop, clearFeilds, replace dashboard or home, WebReusedWidgets.successMessageBox. App: push SuccessMessageScreen. Else error failedToAddFeedback.

**inviteOther(context, isWeb)** – If email empty error pleaseFillAllFields. Else validate, EasyLoading, sendInvite(InviteModel(email)). 201: success (Invitation Sent); web same pattern as feedback. Else push failure SuccessMessageScreen.

**onCancel(context, isWeb)** – clearFeilds. Web: selectedTab 0, go dashboard or home. Else pop.

**isProfileSubmittedForApproval()** – Profile.profileSubmittedForApproval(). If 'approved' set data_verified in storage. Return value.

**switchToEditProfile(context, isWeb)** – If !isVerifiedPhotographer EasyLoading, Profile.switchProfile(). Put ProfileController, getFullProfile(), initializeController(), pop, dismiss, chatControllerGetx.getUnreadMessagesCount(), bottombar onUpdated(4). Go to settings/profile/0 (encodeBookingId(0)). Same for web and app.

**switchProfile(context, isWeb)** – EasyLoading, Profile.switchProfile(). Dismiss, isSelected 0, getUnreadMessagesCount, bottombar onUpdated(0). Web: replace home or dashboard by value (user vs photographer). App: go home or dashboard. Used after approval notification in app.dart.

---

## ProfileController

**State:** profile (ProfileModel), photographerProfile (PhotographerFullProfile), portfolioController (Get.put PortfolioController), isLoading, isProfileLoadin, error, isError, transactions. Edit fields: firstName, lastName, gender, homeAdress, dobController, initialValue, phoneController, languageController, bioController, cameraController, otherEquipmentController, selectedCurrency, currency. genderOptions, formKey.

**onInit** – getFullProfile().

**getProfile()** – Profile.getProfile() → profile.

**getFullProfile()** – getProfile(), then SearchData().getPhotographerProfileById(profile.value.id) → photographerProfile. If isVerifiedPhotographer portfolioController.getPortfolioBe(). isLoading false.

**getProfilePortfolio()** – getProfile + getPortfolioBe.

**initializeController()** – Fill text controllers and gender from profile (firstName, lastName, homeAdress, dateBirth, phone, languages, about, camera). Clear error.

**editProfile(context, { goBackToFirstTab })** – Validate profileImage, coverImage, isAdult(selectedDate). Build ProfileModel from controllers, Profile.updateProfile(profileModel). 200: error = profileUpdated, getProfile(), return true. Else error fillMandatoryFields. Exceptions → parseError to error.

**getTransactions()** – TransactionsBe.payments() → transactions.

**getCurrency()** – Profile.getCurrency() → list CurrencyModel.

**getMyCurrency()** – storage currency or 'USD' → selectedCurrency.

**updateCurrency(context)** – If currency set, Profile.updateCurrency(currency.value). 200: selectedCurrency, storage set currency, error success. Else error failedToUpdateCurrency.

**uplaodIdCard(nationalId)** – Profile.uploadIdCard. **uplaodPortfolioPdf(portfolio)** – Profile.uploadPortfoliopdf. **becomePhotographer()** – Profile.becomeAPhotographer().

**uploadCoverPhoto(context)** – check permissions, pickImage. Web: updateCoverImageWeb(bytes). Else updateCoverPhoto(path). 200: getProfile(), success. Same for profile photo (uploadProfilePhoto). **reset()** – dispose text controllers.

---

## PortfolioController

**State:** portfolio (RxList PortfolioImage), currentPage, error, isError, imagesLimit 30.

**getPortfolioBe()** – Portfolio.getPortfolio() → portfolio.

**uploadPortfolio(context)** – check permissions, pickImages (max 30 - portfolio.length). For each image addPortfolioBe. addPortfolioBe: Web Portfolio.addPortfolioWeb(bytes), else Portfolio.addPortfolio(path). 201: getPortfolioBe().

**removePortfolio(id)** – remove from list where element.id == id.

**deletePortfolio(id, context)** – Portfolio.deletePortfolio(id). 200: showSnackBar, removePortfolio.

---

## AccountController

**File:** account_settings/account_setting_controller.dart. State and methods for change password, change email, change currency, blocked users, delete account, revenue, payment. Uses Profile (set_password, set_email, updateCurrency), UserData (getBlockedUsers, blockUser, unblockUser, deleteUser), TransactionsBe, backend payment endpoints.

---

## Screens

**SettingScreen** – Main list: tiles to profile, account, terms, privacy, feedback, invite, bookmarked users, become photographer, onboard, packages. Uses SettingController. Tab or list layout.

**AccountScreen** – Wrapper; account-app / account-web. Links to change password, email, currency, blocked, delete, revenue, payment.

**ProfileScreen** – Takes currentIndex (from route :index). Get.delete ProfileController, ReviewsController on enter. ProfileController getFullProfile, then profile-screen-app or profile-screen-web. Tabs: ProfileShow/ProfileShowWeb (view), EditProfile/EditProfileWeb (edit form), PotfolioWidget (portfolio list + upload).

**ChangePassword, ChangeEmailScreen, ChangeCurrency, BlockedUsersScreen, DeleteAccount, RevenueScreen, PaymentsScreen** – Each uses backend (Profile, UserData, TransactionsBe) and shows form or list. Payment widgets: add card, PayPal, storage connect, income (withdrawcard, topgrid, table).

**TermsAndConditions, PrivacyPolicy, InviteScreen, FeedBackScreen, BookMarkedUserScreen** – Content or form. Feedback and invite use SettingController.shareFeedback, inviteOther.

---

## Routes

All under /settings. profile/:index (index from path, decodeBookingId). account, then change_currency, delete_account, Blocked-users, change_email, change_password, revenue, bookmarkeduser, become-photographer, onboard-as-photographer, packages, terms-and-conditions, send-invite, privacy-policy, feedback.
