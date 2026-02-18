# Screens module – detailed

All main UI lives under **lib/screens/**, grouped by feature. Each area has screens, usually a controller, and often widgets. This doc gives enough detail for the next developer to find code and understand dependencies.

---

## Structure overview

```
lib/screens/
├── settings/           # Settings, profile, account
├── notifications/      # Notifications list, chat/inbox
├── saved-locations/    # Saved locations and collections
├── map-screens/        # Map, markers, search, filters
├── location/           # Location detail, reviews
├── itinaries/          # My itineraries, create/edit/view
├── happening_now/       # Events and blog tabs
├── explore/            # Explore / feed
├── user-profile/       # User profile, albums, view image/video
├── view-images/        # View images screen
├── add/                # Add photo, contact-us, post-now
├── post-now/           # Contact us (alternate)
└── common-widgets/     # Shared UI (e.g. app bar with notification)
```

---

## Settings (screens/settings/)

**SettingController** – `setting-controller.dart`

- **State:** selectedTab, authController ref, termsAndConditionsUrl, privacyPolicyUrl, contact form (emailController, questionController, detailsController), areYouPhotographer, formKey, error, isAbleToRequest, isError.
- **Methods:** clearFeilds(), **shareFeedback(context, fullname, email, isWeb)** – validates, calls CommonFunctinalities.sendFeedback(FeedbackModel), shows success/error; **inviteOther(context, isWeb)** – CommonFunctinalities.sendInvite(InviteModel); **switchProfile(context, …)** – Profile.switchProfile(), then navigate; **switchToEditProfile(context)** – navigate to edit profile; **isProfileSubmittedForApproval()** – Profile.profileSubmittedForApproval(), sets isAbleToRequest, may set data_verified in storage.
- **Dependencies:** AuthController, CommonFunctinalities (backend/common), Profile (backend/profile), Analytics.

**Screens:** settings-screen.dart; terms-and-conditions-screen, privacypolicy, invite, feedback; account/ (account-screen, account-web, account-app, change_password_screen, change_email_screen, delete_account, revenue, blocked); profile/ (profile-screen, profile-screen-web, profile-screen-app, visited_locations_screen); profile/tabs (profile-tab, profile-tab-web, portfolio-tab, liked-photos, edit-profile-web, edit-profile-tab).

**ProfileController** – `profile/controller/profile-controller.dart`

- **State:** profile (ProfileModel), photographerProfile (PhotographerFullProfile), portfolioController, isLoading, form fields (firstName, lastName, gender, homeAdress, dob, phone, language, bio, camera, etc.), selectedCurrency, transactions.
- **Methods:** getProfile() → Profile.getProfile(); getFullProfile() → getProfile() + SearchData().getPhotographerProfileById(); editProfile() → Profile.updateProfile(); uploadCoverPhoto/uploadProfilePhoto (path or web bytes) → Profile.updateCoverPhoto/updateProfileImage; becomePhotographer() → Profile.becomeAPhotographer(); getCurrency() → Profile.getCurrency(); updateCurrency; and others for portfolio, ID card, publish.
- **Dependencies:** backend/profile, backend/search, backend/transactions, models (profile, photogapherProfile, currency, transection), PorfolioController, common (date).

**Other controllers:** user-profile-controller, porfolio_controller (portfolio_controller), visited_locations_controller; account_setting_controller, blocked_model.

**Widgets:** settingTile, reused-widgets, field-shimmer-loader, buttons; profile (profilewidgets, portfolio_upload_btton, portfolio_element, inpurfeild, about-section); account (withdraw, account-setting-list).

**Backend used:** profile.dart, common.dart (sendFeedback, sendInvite), user (for profile/account flows).

---

## Notifications (screens/notifications/)

**NotificationController** – `controller/notification_controller.dart`

- **State:** notificationsList (RxList<NotificationModel>), announcements (RxList<AnnouncementModel>), isLoading, tabNumber, chatControllerGetx ref.
- **Methods:** fetchAllNotifications() – tabNumber=0, getNotifications(), fetchAnnouncements(offset, limit); getNotifications() – Notifications().getNotifications(); fetchAnnouncements(); getNotificationsByRole(role); **notifications** getter – filters by forRole and tabNumber (photographer vs user); getPhotographerUnreadCount, getUserUnreadCount (from chatControllerGetx.unreadNotifications); todayNotifications, oldNotifications, thisWeekNotifications, thisMonthNotifications, thisYearNotifications, previousYearsNotifications (filter by date); onTapNotification – handles navigation/deep link by notification type.
- **Dependencies:** backend/notifications (WebSocket + HTTP), backend/announcements, ChatControllerGetx, AuthController, models (notification, announcement).

**ChatControllerGetx** – `controller/chat_controller.dart`

- Unread count, chat list, getUnreadMessagesCount(), createChat; used by inbox and messaging screens.
- **Dependencies:** backend/chat.

**Screens:** notifications (notifications.dart, notification-app, notifications-web), notification_tab. Inbox and chat screens use ChatControllerGetx.

**Widgets:** notification_loading, nothing-found, reuse-widgets.

---

## Saved locations (screens/saved-locations/)

**SavedLocationsController** – `controller/saved_locations_controller.dart`

- **State:** collections (RxList<LocationCollection>), collectionItems (collection id → list of SavedLocationItem), collectionPreviews, collectionLoading, collectionHasNext, collectionPage, locationMembership (location id → set of collection ids), inFlightSaves, errorMessage, collectionsLoading, collectionMutationInProgress.
- **Methods:** loadCollections({force}) – LocationCollectionsApi().getCollections(); loadCollectionItems(collectionId, {force}); addCollection(name); updateCollection(id, name); deleteCollection(id); addLocationToCollection(locationId, collectionId); removeLocationFromCollection(locationId, collectionId); get defaultCollection. ever(AuthController.isLoggedIn) to load on login and reset on logout.
- **Dependencies:** backend/location_collections, models/location_collection, AuthController, not-used-screen/homescreen/models/mapLocation (SavedLocationItem).

**Screens:** saved-locations.dart (list), collection_detail_screen.dart. **Widgets:** save_to_collection_sheet.dart.

---

## Map screens (screens/map-screens/)

**MapController** – `controller/map_controller.dart` – map state, markers, search, filters.

**Screens:** map_screen.dart. **Parts:** map_map_search, map_map_markers, map_map_carousel. **Widgets:** map_filter_modal, location_card. **Utils:** map_marker_icon_factory.

**Backend:** locations (and possibly location_collections for saved state).

---

## Location (screens/location/)

**LocationController** – location data. **ReviewController** – reviews, add review (backend raiting).

**Screen:** screen/location.dart – location detail with reviews. **Widgets:** review_summary_card, review_section, review_card, rating, add_review_dialog.

**Backend:** locations, raiting (getReviewsByBookingId, postReview, replyToReview).

---

## Itinaries (screens/itinaries/)

**ItineraryController**, **AddController** – create/edit/list itineraries and locations.

**Screens:** itinerary-screen, my-itinerary, create-itinerary, edit-itinaries, view-itenary, location-picker-modal.

**Backend:** itinerary-services.dart (createItinerary, getItineraryById, addLocationToItinerary, deleteItinerary, removeLocationFromItinerary, sortItineraryLocations, etc.).

---

## Happening now (screens/happening_now/)

**EventsController**, **BlogsController** – events and blogs data.

**Screens:** happening_now.dart (main), blog_detail_screen. **Tabs:** events_tab, blog_tabs.

**Backend:** events.dart, blogs.dart.

---

## Explore (screens/explore/)

**Screen:** explore1.dart – main explore/feed. **Tabs:** list_view_locations, feed-screen.

**Backend:** feed-service, locations.

---

## User profile (screens/user-profile/)

**Screens:** user-profile.dart, new-user-profile.dart/screen.dart, video-player-screen, and view-images. **Widgets:** full-view-image, album_grid, settings-drawer.

Used for viewing a user’s profile and media; may use profile or user backend and PhotographerFullProfile / UserModel.

---

## View images (screens/view-images/)

**Screen:** screen.dart – full-screen image viewer.

---

## Add / Post now (screens/add/, screens/post-now/)

**AddController** – add-controller.dart. **Screens:** post-now.dart, contact-us.dart (add and post-now both have contact-us). Contact form uses backend common (contactUs) and possibly add-services.

---

## Common widgets (screens/common-widgets/)

**appbar-with-notification.dart** – shared app bar with notification icon/behavior.

---

## Summary – “I want to…”

| Task | Folder / file |
|------|----------------|
| Settings, profile, account, password, email, revenue, delete, feedback, invite | screens/settings/ |
| Notifications list, announcements, inbox, chat | screens/notifications/ |
| Saved locations, collections | screens/saved-locations/ |
| Map, markers, search, filters | screens/map-screens/ |
| Location detail, reviews | screens/location/ |
| Itineraries | screens/itinaries/ |
| Events, blogs | screens/happening_now/ |
| Explore / feed | screens/explore/ |
| User profile, albums, video | screens/user-profile/ |
| View single image | screens/view-images/ |
| Add photo, contact us | screens/add/, screens/post-now/ |
| Shared app bar | screens/common-widgets/ |

**Routes:** `Utils/consts/routes.dart` (names), `Utils/routes/app_routes.dart` and `app_routes_list.dart` (builders). **Shell / bottom bar:** `Utils/navigation/bottombarnew.dart` (BottombarController, LayoutScaffold1).

---

## For the next developer

- When adding a new screen under an existing area, follow the same pattern: controller in controller/, screen in screens/ or at folder root, widgets in widgets/ if reusable.
- Controllers are typically GetX (Get.put/Get.find); ensure they are created where the route/shell expects (e.g. InitialBindings vs lazyPut when entering screen).
- SavedLocationsController is in InitialBindings (fenix: true); NotificationController is lazyPut in refreshApp after login. Check app_routes and InitialBindings when adding new global controllers.
