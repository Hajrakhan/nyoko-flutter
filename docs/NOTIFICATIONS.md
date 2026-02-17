# Notifications – full doc

In-app notifications list, announcements, inbox (conversation list), and messaging (chat thread). NotificationController for notifications and announcements; ChatControllerGetx for conversations and unread counts (in InitialBindings). MessagingController for one chat screen. Backend: Notifications (GET list, mark read, WebSocket), AnnouncementsData, ChatController (chats, messages, send, create, unread). Firebase handling in app.dart.

---

## Where things live

- **notifications/controller/notification_controller.dart** – NotificationController. notificationsList, announcements, tabNumber, getNotifications, fetchAnnouncements, notifications getter (filter by role + tab), today/old/thisWeek/thisMonth/thisYear/previousYears getters, addNotification, readAllNotifications, deleteNotifications, onTapNotification, notificationRecieved (from WebSocket). Uses ChatControllerGetx for unread.
- **notifications/controller/chat_controller.dart** – ChatControllerGetx. unreadNotifications, chat (current), getUnreadMessagesCount, hasUnreadMessages, newNotificationCount, createChat. In InitialBindings. Used by bottom bar badge and inbox.
- **notifications/screens/notifications/** – NotificationsScreen, notifications-web, notification-app, notification_tabs, reuse-widgets.
- **notifications/screens/messages/** – MessagingScreen, messaging-app, messages-web, messaging-controller (MessagingController), Widgets (show_messages, select-location, chat_loading).
- **notifications/screens/inbox/** – inbox-user: inbox_screen, inbox-tab, inbox-screen-web, inbox-screen-app.
- **notifications/tabs/** – notification_tab, inbox-messages-tab-web, chat-widget, annoucements_tab.
- **notifications/widgets/** – chattile, message (MessageTile), booking_tile, annoumcement_card, image_tile, map_tile, viewPicture, pdf_view_screen, notification_loading, nothing-found, lazy_loading_chat.

---

## NotificationController

**State:** notificationsList (RxList NotificationModel), announcements (RxList AnnouncementModel), isLoading, tabNumber (0 or 1 for which role tab), chatControllerGetx Get.find(), flutterLocalNotificationsPlugin.

**fetchAllNotifications()** – tabNumber 0, getNotifications(), fetchAnnouncements(0, 10).

**getNotifications()** – Notifications().getNotifications() → notificationsList.

**getNotificationsByRole(role)** – Filter list by for_role 'photographer' or 'user'. Sets isLoading true.

**getter notifications** – Filter by isVerifiedPhotographer and tabNumber: photographer tab 0 = for_role photographer, tab 1 = user; user tab 0 = user, tab 1 = photographer.

**getPhotographerUnreadCount / getUserUnreadCount** – From chatControllerGetx.unreadNotifications (photographerUnreadNotifications, userUnreadNotifications).

**todayNotifications, oldNotifications, thisWeekNotifications, thisMonthNotifications, thisYearNotifications, previousYearsNotifications** – Filter notifications by date for grouped display.

**addNotification(notification)** – Insert at 0 if not already in list (by id).

**readAllNotifications()** – Mark all in list read, chatControllerGetx.getUnreadMessagesCount, Notifications().markAllAsRead().

**deleteNotifications()** – notificationsList clear, Notifications().deleteNotifications().

**onTapNotification(notification, context)** – If !read mark read, markNotificationAsRead(id), getUnreadMessagesCount. url: strip nyoko.com and api.nyoko.com, go currentPath + url with extra { app: true }.

**fetchAnnouncements(offset, limit)** – AnnouncementsData.getAnnouncements() → announcements.

**notificationRecieved(notification)** – From WebSocket. addNotification(notification). If type new_chat: getUnreadMessagesCount. If booking types: get PhotoshootController (put if not found), getBookingsBe(). If approval_request_approved: set data_verified in storage. If approval_request_rejected: getNotifications(). Else getBookingsBe().

---

## ChatControllerGetx

**State:** unreadNotifications (UnreadNotifications), chatController (ChatController backend), chat (current ChatModel), tabNumber, isLoading.

**getUnreadMessagesCount()** – ChatController.getUnreadMessagesCount() → unreadNotifications. GET /notification/unread_chats_and_notifications/.

**newMessagesCount** – photographerUnreadChats or userUnreadChats by role.

**hasUnreadMessages** – (photographerUnreadChats ?? 0) + (userUnreadChats ?? 0) > 0.

**newNotificationCount** – photographerUnreadNotifications or userUnreadNotifications by role. Used for alerts tab badge.

**haveNewNotificationsOnOtherSide** – For badge: if photographer show user side unread (chats + notifications), else photographer side. So both tabs can show a dot.

**createChat(id, u)** – chatController.createChat(id, u). Returns ChatModel. Used when opening “send message” from photographer profile (create then redirect to chat).

**getId, chatId, avatar** – From chat.value (other user id, chat id, avatar by role). Used in messaging screen.

---

## MessagingController

**File:** notifications/screens/messages/messaging-controller.dart. One chat: load messages, send text/file, mark seen. Used by MessagingScreen. Get.delete on logout.

---

## Screens

**NotificationsScreen** – Stateful. Fetches notifications and announcements. Picks NotificationAppScreen or NotificationsScreenWeb. Tabs: NotificationTab (notifications list, grouped by time), AnnouncementsTab (announcements). onTapNotification navigates. readAll, delete. Put NotificationController.

**InboxScreen** – Conversation list from ChatController.getChats. Picks InboxScreenApp or InboxScreenWeb. Tap → MessagingScreen with id and chatId (encodeBookingId in path). Route chat/:id/:chatId.

**MessagingScreen** – Thread. MessagingController for messages and send. show_messages, chat_loading, select-location (map). App/web layouts. Route: messageDetailScreen chat/:id/:chatId. createChatAndMessage creates chat then redirects to send-a-message/:chatId. sendAMessage path under photographer profile.

---

## Widgets

**chattile** – One row in conversation list. **MessageTile** – One message bubble. **BookingTile** – Notification item for booking. **annoumcement_card** – Announcement card (AnnouncementWebView for web). **ImageTile, MapTile** – Inline image/map in chat or notification. **ViewPictureScreen, HomePagePDFPDF** – Full screen image/PDF. **notification_loading** – Shimmer. **nothing-found** – Empty state. **lazy_loading_chat** – Lazy load older messages.

---

## Backend

Notifications: getNotifications (GET /notification/), markAllAsRead (POST), markNotificationAsRead(id), deleteNotifications. WebSocket: connect /ws/notifications/, stream → notificationRecieved or getUnreadMessagesCount. AnnouncementsData.getAnnouncements(offset, limit). ChatController: getChats (GET /chat/ or paginated), getUnreadMessagesCount (GET /notification/unread_chats_and_notifications/), createChat (POST /chat/), send message (POST /chat/message/), send file (multipart /chat/file/), seen (POST /chat/seen/). See BACKEND.md.

---

## Routes

notificationScreen (shell), inboxScreen (shell). messageDetailScreen: chat/:id/:chatId. createChatAndMessage: create-chat-and-message/:photographerId (creates chat then redirects). sendAMessage: send-a-message/:chatId under photographer profile.
