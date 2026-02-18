# Common widgets module (`lib/screens/common-widgets/`)

Shared UI used across screens: app bar with logo and notification icon.

---

## Folder structure

```
lib/screens/common-widgets/
└── appbar-with-notification.dart   # appBarWithNotification(context)
```

---

## appBarWithNotification (`appbar-with-notification.dart`)

**Role:** Returns a PreferredSizeWidget (AppBar) with app logo (left) and notification icon (right). Tapping the icon navigates to notifications screen.

**Signature:** `PreferredSizeWidget appBarWithNotification(context)`

**Implementation:**
- **Title:** SizedBox with Image.asset(AppIcons.appLogo), width 80, fit BoxFit.contain, centerTitle: false.
- **Actions:** InkWell with SvgPicture.asset(AppIcons.notificationsIcon); onTap: GoRouter.of(context).go('/${AppRoutes.notificationScreen}').

**Dependencies:** Flutter material, flutter_svg, go_router, Utils/consts (color_consts, icons, routes). path package is imported but may be unused.

**Usage:** Used by ExploreScreen and any other screen that needs a consistent app bar with notification entry (e.g. feed, map).
