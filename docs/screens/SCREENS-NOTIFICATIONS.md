# Notifications module (`lib/screens/notifications/`)

Notifications list (with announcements), tabs by role (user/photographer), and chat/inbox: unread counts, chat list, and handling of real-time notification payloads (WebSocket).

---

## Folder structure

```
lib/screens/notifications/
├── controller/
│   ├── notification_controller.dart   # NotificationController
│   └── chat_controller.dart          # ChatControllerGetx
├── screens/
│   └── notifications/
│       ├── notifications.dart
│       ├── notification-app.dart
│       ├── notifications-web.dart
│       └── reuse-widgets.dart
├── tabs/
│   └── notification_tab.dart
└── widgets/
    ├── notification_loading.dart
    └── nothing-found.dart
```

---

## NotificationController (`controller/notification_controller.dart`)

**Role:** Load and display notifications, filter by role and time, mark read, handle tap (navigate), and react to real-time notification events (notificationRecieved).

**State:**
- `notificationsList` (RxList<NotificationModel>)
- `announcements` (RxList<AnnouncementModel>)
- `isLoading` (RxBool)
- `tabNumber` (RxInt) – which tab is selected (user vs photographer notifications)
- `chatControllerGetx` (Get.find)
- `flutterLocalNotificationsPlugin` (FlutterLocalNotificationsPlugin)

**Methods:**
- **fetchAllNotifications()** – Sets tabNumber = 0, calls getNotifications(), fetchAnnouncements(offset: 0, limit: 10).
- **getNotifications()** – Sets isLoading = true; notificationsList = await Notifications().getNotifications(); refresh; isLoading = false.
- **getNotificationsByRole(role)** – Filters notificationsList by `forRole` ('photographer' or 'user').
- **notifications** (getter) – Returns list filtered by AuthController().isVerifiedPhotographer and tabNumber (which role’s notifications to show).
- **getPhotographerUnreadCount** / **getUserUnreadCount** – From chatControllerGetx.unreadNotifications (photographerUnreadNotifications / userUnreadNotifications).
- **todayNotifications**, **oldNotifications**, **thisWeekNotifications**, **thisMonthNotifications**, **thisYearNotifications**, **previousYearsNotifications** – Filter notifications by date ranges for grouped UI.
- **addNotification(NotificationModel)** – Inserts at 0 if not already present (by id).
- **readAllNotifications()** – Marks all in list as read, calls Notifications().markAllAsRead(), refreshes chatControllerGetx unread count.
- **deleteNotifications()** – Clears list and Notifications().deleteNotifications().
- **onTapNotification(NotificationModel, context)** – If unread, marks as read and Notifications().markNotificationAsRead(id); refreshes chat unread. Then builds path from notification.url (strip qap.qa / api.qap.qa), GoRouter.of(context).go(currentPath + url).
- **fetchAnnouncements({offset, limit})** – isLoading = true; announcements = await AnnouncementsData.getAnnouncements(offset, limit); isLoading = false.
- **notificationRecieved(NotificationModel)** – Called when a new notification arrives (e.g. from WebSocket). addNotification(notification). By type: 'new_chat' → chatControllerGetx.getUnreadMessagesCount(); booking-related types → PhotoshootController.getBookingsBe(); 'approval_request_approved' → set storage data_verified = true; 'approval_request_rejected' → getNotifications(); else getBookingsBe().

**Dependencies:** backend/notifications (Notifications class), backend/announcements (AnnouncementsData), ChatControllerGetx, AuthController, models (notification, announcement), not-used-screen/bookings view-bookings controller (PhotoshootController), GoRouter, LocalStorage.

---

## ChatControllerGetx (`controller/chat_controller.dart`)

**Role:** Unread message/notification counts and current chat for inbox/messaging UI.

**State:**
- `unreadNotifications` (Rx<UnreadNotifications>) – from backend chat
- `chatController` (ChatController instance from backend/chat)
- `chat` (Rx<ChatModel>)
- `tabNumber` (RxInt)
- `isLoading` (RxBool)

**Methods:**
- **getUnreadMessagesCount()** – Calls ChatController.getUnreadMessagesCount() (backend). Comment in code suggests result is assigned to unreadNotifications; ensure backend returns UnreadNotifications and it’s assigned.
- **newMessagesCount** – photographer ? photographerUnreadChats : userUnreadChats.
- **hasUnreadMessages** – (photographerUnreadChats ?? 0) > 0 || (userUnreadChats ?? 0) > 0.
- **newMessagesCountPhotographer** / **newMessagesCountUser** – Unread chat counts by role.
- **newNotificationCount** – photographer ? photographerUnreadNotifications : userUnreadNotifications.
- **haveNewNotificationsOnOtherSide** – For “other” role (user vs photographer) unread chats + notifications.
- Getters: **getLocation**, **getId** (other party id), **chatId**, **avatar** (other party profile photo).

**Dependencies:** backend/chat (ChatController, getUnreadMessagesCount), models (chat_model, unread_messages_model), AuthController.

---

## Screens

- **notifications.dart** / **notification-app.dart** / **notifications-web.dart** – Main notifications UI; use NotificationController and ChatControllerGetx; show list (grouped by time), announcements, tabs.
- **notification_tab.dart** – Tab content for notifications (e.g. inside a tabbed layout).
- Inbox and chat messaging screens use ChatControllerGetx and backend/chat (get chats, send message, etc.).

---

## Widgets

- **notification_loading.dart** – Loading indicator for notifications.
- **nothing-found.dart** – Empty state.
- **reuse-widgets.dart** – Shared notification list/chip widgets.

---

## Backend used

- **backend/notifications.dart** – getNotifications(), markAllAsRead(), markNotificationAsRead(id), deleteNotifications(), WebSocket (initiateSocket, etc.).
- **backend/announcements.dart** – getAnnouncements(offset, limit).
- **backend/chat.dart** – getUnreadMessagesCount(), getChats(), and messaging APIs.

---

## Routes

Notifications screen path: AppRoutes.notificationScreen ('notifications'). Sub-routes (e.g. feedback) can be nested. Deep links from notification.url are appended to current path in onTapNotification.
