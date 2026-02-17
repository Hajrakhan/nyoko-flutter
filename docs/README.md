# Nyoko – Code docs

Flutter app for booking photographers in Qatar. Clients browse/book photographers; photographers manage profile, packages, calendar, earnings.

Start with **00-APP-OVERVIEW** for flow, all controllers, and screens. Then use the index below for full module docs (same style as AUTHENTICATION, BACKEND, BECOME-PHOTOGRAPHER: detailed, dev-note style).

**Index**

- [00 – App overview – flow, controllers, screens](00-APP-OVERVIEW.md)
- [App entry & routing](APP-ENTRY-AND-ROUTING.md) – main, app, GoRouter, AppRouteList, Firebase, routes
- [Authentication](AUTHENTICATION.md) – login, signup, OTP, tokens, AuthController, backend Auth
- [Backend / API](BACKEND.md) – ApiWrapper, every backend file and endpoint
- [Become a photographer](BECOME-PHOTOGRAPHER.md) – flow, controller, steps, backend
- [Models](MODELS.md) – lib/models and view-bookings/models, file by file
- [Splash](SPLASH.md) – SplashScreen, AuthController, LifecycleController, no connection
- [Utils](UTILS.md) – consts, routes, functions, text_consts, navigation
- [Settings](SETTINGS.md) – SettingController, profile, account, ProfileController, PortfolioController
- [Packages](PACKAGES.md) – PackagesController, list/detail/create/edit, backend
- [Notifications](NOTIFICATIONS.md) – NotificationController, ChatControllerGetx, screens, WebSocket
- [Home screen](HOMESCREEN.md) – HomeController, PhotographerController, ReviewsController, screens
- [Dashboard](DASHBOARD.md) – DashboardController, leaderboard, checklist
- [Bookings](BOOKINGS.md) – PhotoshootController, BookingDetailController, CreateBookingController, screens
- [Common & providers](COMMON-AND-PROVIDERS.md) – common.dart, RestartWidget, ProfileP, GlobalRouteObserver

**Stack:** Flutter (mobile + web), GetX + Provider, go_router, http + ApiWrapper, LocalStorage('nyoko'), Firebase (push, analytics). Env in `Utils/consts/env_file.dart`. ScreenUtil for responsive layouts (see .cursor/rules).
