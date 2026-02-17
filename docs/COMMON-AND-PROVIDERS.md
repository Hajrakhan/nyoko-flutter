# Common & providers – full doc

Shared helpers and app-wide state that are not feature-specific: token refresh/verify (legacy path), date/price/relative-time formatting, app restart, profile provider (checklist), and navigation observer. Auth token flow normally uses backend Auth; common.dart has an alternate/legacy token path.

---

## Where things live

- **lib/common.dart** – refreshToken(), verifyToken(), dateTimeConverterWhole(), dateConverter(), dateConverterdMMMYY(), monthName(), monthNameShort(), timeAgo(), priceFormatter(). Uses ApiWrapper and LocalStorage('nyoko'). Uses Intl DateFormat.
- **lib/Common/restart.dart** – RestartWidget, restartApp(). Wraps app in main.dart.
- **lib/backend/profile_provider.dart** – ProfileP (ChangeNotifier). checklist, isLoading, getChecklist(). Used by checklist screen. Registered in app.dart as ChangeNotifierProvider(create: (_) => ProfileP()). Note: lib/providers/profile_p.dart exists but is empty; the real class is in backend.
- **lib/navigation_observer.dart** – GlobalRouteObserver (NavigatorObserver). Logs push/pop/replace; on web calls facebookPixel.pageView() on didPush. Passed in app.dart navigatorObservers.

---

## common.dart

**refreshToken()** – storage.getItem('refreshToken'). If null return 401. POST /auth/jwt/refresh with body { token: refreshToken }, headers Content-Type application. 200: storage.setItem('token', response.body), return 200. Else return statusCode. Note: backend Auth.refreshToken() uses key 'refresh' and body { refresh }. So this is a different key/body; may be legacy or alternate.

**verifyToken()** – storage.getItem('token'). If null return 401. POST /auth/jwt/verify with body { token }. 200: storage.setItem('token', response.body), return 200. Else return statusCode. Main auth path is Auth.verifyToken() in backend which also calls me() and refresh on 401.

**dateTimeConverterWhole(DateTime date, { timeOnly, round, dateOnly })** – If round true, round date to hour. timeOnly: DateFormat 'hh:mm a'. dateOnly: delegate to dateConverter(date). Else DateFormat 'd MMM yyyy hh:mm a'. Used in booking detail and anywhere we show date/time.

**dateConverter(DateTime date)** – DateFormat 'd MMM yyyy'.

**dateConverterdMMMYY(DateTime date)** – DateFormat 'd MMM yy'.

**monthName(int month)** – 1..12 to full month name (January..December).

**monthNameShort(int month)** – 1..12 to short name (Jan..Dec).

**timeAgo(DateTime? date)** – Relative string: X years/months/days/hours/minutes/seconds ago, or "just now". Used in notifications, chat, reviews.

**priceFormatter(int price)** – NumberFormat('#,###').format(price). Used for package price, revenue, etc.

---

## Common/restart.dart

**RestartWidget** – StatefulWidget, takes child. KeyedSubtree with UniqueKey. _RestartWidgetState.restartApp() sets new UniqueKey so subtree rebuilds. RestartWidget.restartApp(context) finds _RestartWidgetState and calls restartApp(). Used in main: runApp(RestartWidget(child: MyApp())). So anywhere you have context you can RestartWidget.restartApp(context) to force full app rebuild (e.g. after logout or critical update).

---

## ProfileP (backend/profile_provider.dart)

**State:** isLoading (bool?), checklist (ChecklistModel?).

**getChecklist()** – isLoading true. UserData().getProfileChecklist() then ChecklistModel.fromMap(response). checklist = result, isLoading false, notifyListeners(). Used by checklist screen (Consumer ProfileP, Provider.of ProfileP.getChecklist()). So checklist data can be shared via Provider instead of only DashboardController.

---

## GlobalRouteObserver

Extends NavigatorObserver. didPush: _logRouteChange('Pushed', route, previousRoute), super.didPush, if kIsWeb facebookPixel.pageView(). didPop, didRemove, didReplace: same log. _logRouteChange prints action and route name. In app.dart: navigatorObservers: [NavigatorObserver()] – might be this observer or default; if this one, every push logs and web gets pageView.
