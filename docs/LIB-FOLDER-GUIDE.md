# Lib folder guide – where everything lives

Quick map of `lib/` so you can find login, API, screens, and more without guessing.

---

## Root files

| File | What it does |
|------|----------------|
| `main.dart` | Entry point: storage, AuthController, tryAutoLogin, Firebase, dotenv, Sentry, then runs `MyApp`. |
| `app.dart` | MyApp widget: InitialBindings (registers GetX controllers), theme, GoRouter, EasyLoading, Provider for ProfileP. First route is `/` → Splash. |
| `firebase_options.dart` | Generated Firebase config (API keys, project id). Don’t edit by hand; use FlutterFire CLI. |

---

## `splash/`

Startup and auth state.

| File | What it does |
|------|----------------|
| `splash_screen.dart` | First screen: checks internet, runs `AuthController.tryAutoLogin()`, then goes to home or shows NoInternetPage. |
| `auth_controller.dart` | GetX controller: `tryAutoLogin`, `logout`, `updateDeviceToken`, `isVerifiedPhotographer`, `redirectAfterLogin`. Used everywhere for “is user logged in?”. |
| `no_connection.dart` | No-internet screen with retry. |
| `lifecycle-controller.dart` | App lifecycle (resume, etc.); used for refreshing when app comes to foreground. |

---

## `auth/`

Login, signup, OTP, forgot/reset password.

| Where | What |
|-------|------|
| `screens/` | LoginScreen, SignupScreen, OTP screen, ForgotPassword, ResetPassword. |
| `controller/` | LoginController, SignupController, ResetPasswordController (form logic, API calls via backend/auth). |
| `models/` | LoginModel, TokenData, SignupModel, etc. (fromJson for API responses). |

API calls for auth (login, refresh, verify, register) are in **`backend/auth.dart`**, not here.

---

## `backend/`

All server calls. Each file is a domain (auth, user, profile, bookings, …). They use **`Utils/functions/api.dart`** (`ApiWrapper.get/post/put/multipart` etc.).

| File | Domain |
|------|--------|
| `auth.dart` | Login, refresh token, verify token, register, forgot password, Google sign-in. |
| `user.dart` | User profile, device token. |
| `profile.dart` | Photographer profile, checklist. |
| `bookings.dart` | Bookings, deliverables, proposals. |
| `dispute.dart` | Disputes (often used with bookings). |
| `transactions.dart` | Payments, revenue. |
| `portfolio.dart` | Portfolio uploads. |
| `chat.dart` | Chat messages. |
| `notifications.dart` | WebSocket for real-time notifications. |
| `search.dart` | Search. |
| `locations.dart` | Locations. |
| `profile_provider.dart` | ProfileP (ChangeNotifier) for checklist; used by Provider in app.dart. |
| Others | `raiting`, `photovault`, `announcements`, `common`, `analytics`, `events`, `blogs`, `itinerary-services`, `feed-service`, `add-services`, `location_collections`. |

---

## `Utils/`

Shared config, routes, and helpers.

| Path | What |
|------|------|
| `consts/routes.dart` | Route name constants (e.g. `AppRoutes.homeScreen`, `loginScreen`). |
| `consts/env_file.dart` | BASE_URL, API_VERSION, WSS_URL, app URL, map keys. |
| `consts/` | Colors, styles, alignment, icons. |
| `routes/app_routes.dart` | GoRouter setup (ShellRoute, redirects, first route `/` → Splash). |
| `routes/app_routes_list.dart` | Defines each route (which screen for login, profile, etc.). |
| `navigation/bottombarnew.dart` | BottombarController (selected tab), LayoutScaffold1 (shell with bottom bar). |
| `functions/api.dart` | **ApiWrapper**: get, post, put, delete, multipart, upload helpers; WebSocket. All HTTP goes through this. |
| `functions/` | Validators, common_functions, parse_error, encryption, web-functions. |
| `text_consts/` | Copy strings, error messages. |

---

## `models/`

App-wide data models (fromJson, toJson, etc.). Used by backend and screens.

Examples: `user.dart`, `packages.dart`, `review.dart`, `bookmark.dart`, `chat_model.dart`, `dashboard-data.dart`, `photogapherProfile.dart`, `deliverable.dart`, `event.dart`, `blog.dart`, …  
Some feature-specific models live next to the feature (e.g. `not-used-screen/bookings/.../models/bookings.dart`).

---

## `screens/`

All main UI lives here, grouped by feature.

| Folder | What |
|--------|------|
| `settings/` | Settings screen, setting-controller; profile (profile-controller, portfolio); account (account-screen, change password/email, revenue, delete, blocked); terms, privacy, feedback, invite. |
| `notifications/` | Notifications list, notification_controller; chat/inbox, chat_controller. |
| `saved-locations/` | Saved locations list and collections, saved_locations_controller. |
| `map-screens/` | Map screen, map_controller, markers, search, filters. |
| `location/` | Location detail, reviews, review_controller, location_controller. |
| `itinaries/` | My itineraries, create/edit/view, itinerary-controller. |
| `happening_now/` | Events and blog tabs, events_controller. |
| `explore/` | Explore/feed (explore1, list_view_locations, feed-screen). |
| `user-profile/` | User profile screen, albums, view image, video player. |
| `view-images/` | View images screen. |
| `post-now/` / `add/` | Add photo, contact-us, post-now. |

Pattern: many screens have a `controller/` subfolder and a `screens/` or `widgets/` subfolder.

---

## `not-used-screen/`

Older or alternate implementations. Still in the repo but not the main flow.

| Folder | What |
|--------|------|
| `bookings/` | View-bookings (list, detail, history), create-booking, booking-detail, dispute. |
| `becomeaph/` | Become-photographer flow (screens, onboarding, add-package, add-idcard). |
| `dashboard/` | Dashboard, leaderboard, checklist, calendar. |
| `packages/` | Packages list, edit, portfolio view. |
| `homescreen/` | Old home/search models and UI. |

Use these when you need to compare or reuse logic; main flows may be in `screens/` or wired via different routes.

---

## `Common/`

| File | What |
|------|------|
| `restart.dart` | RestartWidget and `restartApp()` to restart the app (e.g. after logout or major state change). |

---

## “I want to…” → where to look

| Goal | Look in |
|------|--------|
| Change login/signup flow | `auth/`, `backend/auth.dart`, `splash/auth_controller.dart` |
| Change API base URL or env | `Utils/consts/env_file.dart`, `.env` |
| Add or change a route | `Utils/consts/routes.dart`, `Utils/routes/app_routes.dart`, `app_routes_list.dart` |
| Call the API | `Utils/functions/api.dart` (ApiWrapper) + right `backend/*.dart` file |
| Change bottom bar or shell layout | `Utils/navigation/bottombarnew.dart` |
| Change splash or “no internet” | `splash/` |
| Change settings, profile, account screens | `screens/settings/` |
| Change notifications or chat | `screens/notifications/`, `backend/chat.dart`, `backend/notifications.dart` |
| Change map or locations | `screens/map-screens/`, `screens/location/`, `screens/saved-locations/` |
| Change data shapes from API | `models/` and the backend file that parses them |

For a step-by-step run and startup flow, see [GETTING-STARTED](GETTING-STARTED.md).
