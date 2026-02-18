# For the next developer

This doc is the starting point for anyone joining the project. It explains how the app is structured, where things live, and what to watch out for.

---

## What this app does

- **Nyoko / QAP** – Flutter app (mobile + web) for booking photographers in Qatar.
- **Users** browse locations and photographers, book shoots, chat, manage profile and account.
- **Photographers** manage profile, packages, calendar, earnings; some flows live in `not-used-screen/` (see below).

---

## Tech stack

| Layer | What we use |
|-------|-------------|
| UI | Flutter, GetX (state + routing helpers), go_router (actual routing) |
| State | GetX (Get.put, Get.find, Rx), Provider (ProfileP in app.dart) |
| HTTP | Custom **ApiWrapper** in `lib/Utils/functions/api.dart` – all API calls go through it |
| Storage | LocalStorage key **`nyoko`** – token, refresh, user_id, id, username, email, role, data_verified, etc. |
| Push / analytics | Firebase (Messaging, Analytics); config in `lib/firebase_options.dart` |
| Env | `lib/Utils/consts/env_file.dart` (BASE_URL, API_VERSION, WSS_URL); app also loads `.env` via flutter_dotenv in main |

**Important:** Use **ScreenUtil** for layout (`.w`, `.h`, etc.) so UI scales; see `.cursor/rules` for the project rule.

---

## How the app starts

1. **main.dart** – WidgetsBinding, LocalStorage('nyoko').ready, AuthController put and tryAutoLogin(), Firebase, dotenv, Sentry, then `runApp(RestartWidget(child: MyApp()))`.
2. **app.dart** – InitialBindings register: AuthController, SettingController, BottombarController, ChatControllerGetx, SavedLocationsController, InitializationController. Provider adds ProfileP. GoRouter’s initial route is `/` → SplashScreen.
3. **SplashScreen** – Checks internet; if ok, calls AuthController.tryAutoLogin() again; then goes to home or shows NoInternetPage.
4. **Shell** – Most routes sit under a ShellRoute that uses LayoutScaffold1 (bottom bar). Routes are in `Utils/consts/routes.dart` and built in `Utils/routes/app_routes.dart` and `app_routes_list.dart`.

---

## Folder map (high level)

| Folder / file | Purpose |
|--------------|---------|
| **lib/auth/** | Login, signup, OTP, forgot/reset password – screens, controllers, models, widgets. |
| **lib/splash/** | SplashScreen, AuthController (global auth state), NoInternetPage, LifecycleController. |
| **lib/backend/** | One file per domain: auth, user, profile, bookings, chat, notifications, etc. All use ApiWrapper. profile_provider.dart has ProfileP (ChangeNotifier for checklist). |
| **lib/Utils/** | routes (GoRouter + AppRoutes consts), consts (env, colors, routes), navigation (BottombarController, LayoutScaffold1), functions (api.dart = ApiWrapper, validators, common_functions, etc.). |
| **lib/models/** | App-wide DTOs (fromJson/toJson) for API and UI. |
| **lib/common.dart** | Token refresh/verify (legacy), date/time/price formatters. |
| **lib/Common/restart.dart** | RestartWidget, restartApp() – full app restart. |
| **lib/screens/** | All main UI: settings, notifications, saved-locations, map-screens, location, itinaries, happening_now, explore, user-profile, view-images, add, common-widgets. |
| **lib/not-used-screen/** | Older/alternate flows: bookings, becomeaph, dashboard, packages, homescreen. Still in repo for reference; main flows may be elsewhere. |

---

## Conventions

- **Auth:** “Am I logged in?” and “current user” come from **AuthController** (`splash/auth_controller.dart`). Never store token/auth state in a random controller; use AuthController and storage.
- **API:** Controllers/screens call **backend/** classes (e.g. `Auth.login`, `Profile.getProfile`). Backend classes call **ApiWrapper**. Don’t call ApiWrapper directly from screens for domain logic.
- **Routes:** Names in `AppRoutes` (`Utils/consts/routes.dart`). Paths and builders in `app_routes.dart` and `app_routes_list.dart`. Protected routes use `redirectToLogin(state)` and set `AuthController.redirectAfterLogin`.
- **GetX:** InitialBindings put global controllers. Others are lazyPut when needed (e.g. LoginController when opening login screen). Logout clears storage and deletes several controllers (see AUTH-MODULE).

---

## Things to watch out for

1. **LocalStorage keys** – Auth uses `token`, `refresh` (not `refreshToken`). lib/common.dart has legacy refreshToken() that reads `refreshToken` – inconsistent with backend/auth which uses `refresh`. Prefer Auth.refreshToken() from backend/auth.
2. **AuthController.isVerifiedPhotographer** – Currently has an early `return false` in code, so it always returns false. Fix when implementing photographer-specific UI.
3. **ProfileP** – The checklist provider used in app is in **backend/profile_provider.dart**, not in lib/providers/ (that file can be empty).
4. **not-used-screen** – Contains bookings, become-a-photographer, dashboard, packages. If you’re changing “live” flows, check whether the active screens live in **screens/** or here; routes will tell you.

---

## Docs index (module-wise)

Read these for deep dives:

| Doc | When to use it |
|-----|----------------|
| [GETTING-STARTED](GETTING-STARTED.md) | Run app, env, first steps |
| [LIB-FOLDER-GUIDE](LIB-FOLDER-GUIDE.md) | “Where is X?” in lib/ |
| [AUTH-MODULE](AUTH-MODULE.md) | Login, signup, tokens, AuthController, storage keys, flows |
| [BACKEND-MODULE](BACKEND-MODULE.md) | ApiWrapper, every backend file, endpoints |
| [COMMON-MODULE](COMMON-MODULE.md) | common.dart, RestartWidget, contact/feedback/invite API |
| [MODELS-MODULE](MODELS-MODULE.md) | lib/models and auth models, file list |
| [SCREENS-MODULE](SCREENS-MODULE.md) | settings, notifications, map, location, etc. – controllers and screens |

---

## Quick “I need to…” guide

- **Change login/signup** → auth/, backend/auth.dart, splash/auth_controller.dart.
- **Add or change an API call** → Add a method in the right backend/*.dart; use ApiWrapper with isauthenticated: true if needed.
- **Change API base URL** → Utils/consts/env_file.dart (and .env if used).
- **Add a new screen/route** → Utils/consts/routes.dart, Utils/routes/app_routes.dart and app_routes_list.dart.
- **Change bottom bar / shell** → Utils/navigation/bottombarnew.dart.
- **Change settings / profile / account** → screens/settings/.
- **Change notifications / chat** → screens/notifications/, backend/notifications.dart, backend/chat.dart.
- **Use shared date/price formatting** → lib/common.dart (dateTimeConverterWhole, dateConverter, timeAgo, priceFormatter).

Good place to start coding: run the app, open GETTING-STARTED and LIB-FOLDER-GUIDE, then the module doc for the area you’re touching.
