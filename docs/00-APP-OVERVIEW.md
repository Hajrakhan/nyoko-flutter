# How the app works – overview

One doc for: how the app runs end-to-end, what each controller does, and what each screen is.

---

## How the app runs (flow)

1. **main.dart** – Storage ready, AuthController put, tryAutoLogin() runs (verify token then refresh if needed). Firebase, timezone, dotenv, Sentry init. Then runApp(MyApp).

2. **app.dart** – MyApp builds with theme, Provider (ProfileP), go_router, EasyLoading, UpgradeAlert. InitialBindings register the global GetX controllers. Firebase notification handlers are set in initState (tap → deep link; foreground → local notification or snackbar for new_message).

3. **First route** – `/` goes to SplashScreen. Splash checks internet; if none, shows NoInternetPage (retry). Else tryAutoLogin(): if true and user is verified photographer → go to `/dashboard`, else → `/home`. If not logged in we still go to `/home` (guest can browse).

4. **Shell (bottom nav)** – After splash you’re inside a ShellRoute with LayoutScaffold1. Bottom bar depends on login and role:
   - **Logged in + photographer:** Tab 0 = Dashboard (Home), 1 = Bookings, 2 = Inbox, 3 = Alerts, 4 = Profile.
   - **Logged in + user:** Tab 0 = Home, 1 = Bookings, 2 = Inbox, 3 = Alerts, 4 = Profile.
   - **Not logged in:** Tab 0 = Home, 1 = Bookings, then same Inbox/Alerts/Profile (hitting protected routes will redirect to login and save the intended path in redirectAfterLogin).

5. **Protected routes** – Photoshoots, Settings, Inbox, Notifications, Dashboard (and nested routes like profile, account, booking detail) use redirectToLogin: if !isLoggedIn we set redirectAfterLogin and go to `/login`. After login we navigate back to that path.

6. **Logout** – AuthController.logout(): Auth.logout(), clear storage, disconnect notifications, delete several GetX controllers (Login, Photoshoot, Notification, Profile, Chat, Messaging), bottombar onUpdated(0), then go to `/home?logout`.

---

## Controllers (GetX) – what they do

Registered in **InitialBindings** (app-wide, lazy or put):

| Controller | File | What it does |
|------------|------|--------------|
| **AuthController** | splash/auth_controller.dart | Global auth: isLoggedIn, tryAutoLogin (verify/refresh token), updateDeviceToken (FCM), logout (clear + delete other controllers), getMyId, isMe, isVerifiedPhotographer, isDataVerified, isAdmin, setDataVerified, redirectAfterLogin. |
| **SettingController** | settings/setting-controller.dart | Settings-level: selectedTab, shareFeedback, inviteOther, switchToEditProfile, switchProfile (user ↔ photographer), isProfileSubmittedForApproval. Uses Profile backend and ChatControllerGetx (unread after switch). |
| **BottombarController** | Utils/navigation/bottombarnew.dart | selectedIndex for bottom nav. onUpdated(index) to switch tab. LayoutScaffold1 uses it to know which tab is active and to navigate. |
| **ChatControllerGetx** | notifications/controller/chat_controller.dart | Conversations list, unread count (hasUnreadMessages, newNotificationCount), createChat. Used by Inbox, MessagingScreen, and for unread badge on bottom bar. |
| **InitializationController** | main.dart | App init (if any extra setup). |
| **LifecycleController** | splash/lifecycle-controller.dart | Listens to app lifecycle (resume/pause) for refresh/sync when app comes back. |

**Put when needed** (per screen or flow):

| Controller | File | What it does |
|------------|------|--------------|
| **LoginController** | auth/controller/login_controller.dart | Login form, call Auth.login, then navigate to redirectAfterLogin or default. Deleted on logout. |
| **SignupController** | auth/controller/signup_controller.dart | Signup form and submit. |
| **ResetPasswordController** | auth/controller/reset_password_controller.dart | Reset password form (code from route). |
| **ProfileController** | settings/profile/controller/profile-controller.dart | Full profile load, edit form. Used by profile screen and switchToEditProfile. |
| **PortfolioController** | settings/profile/controller/porfolio_controller.dart | Portfolio images add/remove/reorder. Used by profile portfolio tab and by PackagesController. |
| **AccountController** | settings/account_settings/account_setting_controller.dart | Account settings flows (password, email, currency, blocked, delete, revenue, payment). |
| **PackagesController** | packages/packages-controller.dart | My packages list, selected package, create/edit form (title, price, duration, location, portfolio), getPackages, getAllCatagories. Uses ProfileController, PortfolioController. |
| **NotificationController** | notifications/controller/notification_controller.dart | Notifications list, announcements, tab (user/photographer), fetchAllNotifications, getNotifications, filtered list by role. Uses ChatControllerGetx for unread. |
| **MessagingController** | notifications/screens/messages/messaging-controller.dart | One chat: messages list, send message. Used by MessagingScreen. Deleted on logout. |
| **HomeController** | homescreen/controller/home_controller.dart | Categories (getFilteredCatagories), bookmarked users, bookmarkUser, getPhotographerByUsername (search). For home and search. |
| **PhotographerController** | homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart | Load photographer by id, packages, portfolio (public profile). For PhotographerScreen. |
| **ReviewsController** | homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart | Reviews for a photographer, submit review. For reviews screen. Deleted when entering profile screen. |
| **DashboardController** | dashboard/dashboard-controller.dart | Dashboard data (Profile.getDashboardData), top ten (TransactionsBe.getTopTen), checklist (UserData.getProfileChecklist). For dashboard, leaderboard, checklist screens. |
| **PhotoshootController** | bookings/view-bookings/controller/booking_controller.dart | Bookings list: getBookingsBe, then split into pendingBookings, pastBookings, cancelledBookings. setDiscardedBookings for revision chain. For photoshoots screen and booking history. Deleted on logout. |
| **BookingDetailController** | bookings/booking-detail/controller/booking-detail-controller.dart | One booking: setSelectedBooking, getDeliverables (photovault link), accept/decline/confirm/deliver/complete/cancel, submit review, open dispute. For ViewBookingDetailScreen. |
| **CreateBookingController** | bookings/create-booking/controller/create-booking-controller.dart | Create/revise booking form: photographer, package, date, time, location. bookPackage, revisePackage. |
| **DisputeController** | bookings/dispute/dispute-controller.dart | Dispute form and submit. For dispute screen. |
| **BecomePhotographerController** | becomeaph/become-photo-controller.dart | Become-a-photographer steps and form state. For BecomePhotographerScreen. |

---

## Screens – what is what

**Entry & shell**

- **SplashScreen** – First screen. Checks connection, tryAutoLogin, then go to dashboard (if verified photographer) or home. NoInternetPage on no connection.
- **LayoutScaffold1** – Shell with bottom nav. Renders the child route (Home, Photoshoots, Inbox, Alerts, Profile/Settings, or Dashboard for photographers).

**Home flow**

- **HomeScreen** – Picks layout: HomeScreenApp or HomeScreenWeb. Shows home content (slider, search, photographer list).
- **HomeScreenApp** / **HomeScreenWeb** – Home layout for app vs web.
- **PhotographerScreen** – Public photographer profile (id from route, optional chatId/bookingId). Picks PhotographerScreenApp or PhotographerScreenWeb. Tabs: profile, packages, reviews, etc.
- **PhotographerScreenApp** / **PhotographerScreenWeb** – Layout for photographer profile.
- **PhotographerPortfolioMobile** – Portfolio tab on photographer profile.
- **ReviewsScreen** – List of reviews for a photographer. addReviewScreen – form to add review.
- **PackageDetailScreen** – One package view. Picks PackageDetailMobile or PackageDetailWeb.

**Bookings (photoshoots)**

- **PhotoshootScreen** – Bookings list (actual class in bookings_screen-app.dart). Uses PhotoshootController. Picks PhotoshootScreenApp or PhotoshootScreenWeb. Tabs for pending/past/cancelled.
- **BookingHistory** – Past bookings list.
- **ViewBookingDetailScreen** – Single booking detail. Uses BookingDetailController. Picks BookingDetailApp or BookingDetailWeb. Actions, deliverable link, review form.
- **CreateBookingScreen** – Create or revise booking. Uses CreateBookingController. Date, time, location, package.
- **ReviseBookingScreen** – Revise existing booking.
- **ViewProposalScreen** – View a proposal. CreateProposal – create proposal form.
- **CalenderScreen** – Calendar view for photographer’s bookings.
- **Dispute** – Dispute screen. Uses DisputeController.
- **ExternalLinkScreen** – Photovault external link (e.g. deliverables).

**Packages (my packages)**

- **PackagesScreen** – List of my packages. Uses PackagesController.
- **PackageDetailScreen** (in packages/) – Same widget used for “my” package detail and for public package (from home). view-mobile / view-web variants.
- **PackagePortfolio** – Portfolio view for a package.
- **CreatePackage** / **EditPkgApp** – Create/edit package forms. Use CreatePkgForm, EditPackageForm.

**Notifications & chat**

- **NotificationsScreen** – Notifications + announcements. Uses NotificationController. Picks NotificationAppScreen or NotificationsScreenWeb. Tabs: notifications, announcements.
- **NotificationTab** / **AnnouncementsTab** – Tab content.
- **InboxScreen** – Conversation list. Picks InboxScreenApp or InboxScreenWeb. Uses ChatControllerGetx.
- **MessagingScreen** – One chat thread. Uses MessagingController. Picks MessagingScreenApp or MessagingScreenWeb. Send message, show messages, optional map/location.

**Dashboard (photographer)**

- **DashboardScreen** – Photographer home. Uses DashboardController. Picks DashboardScreenApp or DashboardWebScreen. Links to calendar, packages, profile, leaderboard, checklist, create proposal.
- **LeaderBoardScreen** – Top ten. Picks LeaderboardAppScreen or LeaderboardScreenWeb. LeaderboardWidget for list.
- **ChecklistScreen** – Onboarding checklist. Picks ChecklistScreenApp or ChecklistScreenWeb.

**Settings & profile**

- **SettingScreen** – Main settings list (profile, account, terms, privacy, feedback, invite, bookmarked users, become photographer, packages, etc.). Uses SettingController for switch profile / feedback / invite.
- **AccountScreen** – Wrapper for account section. Picks AccountScreenApp or AccountScreenWeb. Links to change password, email, currency, blocked users, delete account, revenue, payment.
- **ProfileScreen** – My profile view/edit. Uses ProfileController. Picks ProfileScreenApp or ProfileScreenWeb. Tabs: ProfileShow / ProfileShowWeb, EditProfile / EditProfileWeb, PotfolioWidget (portfolio tab).
- **ChangePassword** – Change password form.
- **ChangeEmailScreen** – Change email form.
- **ChangeCurrency** – Currency picker.
- **BlockedUsersScreen** – Blocked users list.
- **DeleteAccount** / **DeleteAccountWidget** – Delete account flow.
- **RevenueScreen** / **RevenueScreenWidget** – Revenue/earnings.
- **PaymentsScreen** – Payment methods (add card, PayPal, storage connect, income widgets).
- **BookMarkedUserScreen** – Bookmarked photographers.
- **TermsAndConditions** / **TermsAndConditionsScreenWidget** – Terms.
- **PrivacyPolicy** / **PrivacyPolicyScreenWidget** – Privacy policy.
- **InviteScreen** – Send invite (email).
- **FeedBackScreen** – Feedback form.

**Auth (no shell)**

- **LoginScreen** – Login form. Uses LoginController.
- **SignupScreen** – Signup form. Uses SignupController.
- **OtpVerificationScreen** – OTP entry (email in extra).
- **ForgotPasswordScreen** – Request reset link. App/web variants.
- **ResetPassScreen** – New password (code in route). Uses ResetPasswordController.

**Become a photographer**

- **BecomePhotographerScreen** – Main container. Uses BecomePhotographerController. Picks BecomePhotographerScreenApp or BecomePhotographerScreenWeb. Onboarding steps (profile, ID, portfolio, packages).
- **BecomePhotographerScreenApp** / **BecomePhotographerScreenWeb** – Layouts.

**Other**

- **ViewPictureScreen** – Full-screen image (e.g. from chat).
- **HomePagePDFPDF** – PDF viewer.
- **NoPhotoshoot** – Empty state for bookings list.
- **NoInternetPage** – No connection + retry.

---

## Quick reference – bottom bar indices

When logged in:

- **Photographer:** 0 = Dashboard, 1 = Bookings, 2 = Inbox, 3 = Alerts, 4 = Profile (settings).
- **User:** 0 = Home, 1 = Bookings, 2 = Inbox, 3 = Alerts, 4 = Profile (settings).

When not logged in: 0 = Home, 1 = Bookings, then Inbox / Alerts / Profile (redirect to login when you tap them).

Inbox shows unread badge (ChatControllerGetx.hasUnreadMessages). Alerts shows badge when newNotificationCount or haveNewNotificationsOnOtherSide.

---

For per-module details (files, routes, backend) see the other docs in this folder (01–14).
