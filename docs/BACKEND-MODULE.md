# Backend module – detailed

All server calls go through **ApiWrapper** in `lib/Utils/functions/api.dart`. The **lib/backend/** folder has one file per domain; each uses ApiWrapper and returns responses or parsed models. This doc gives method-level detail for the next developer.

---

## ApiWrapper (lib/Utils/functions/api.dart)

**Config:** Base URL and API version from `Utils/consts/env_file.dart` (BASE_URL, API_VERSION). Token is read from `LocalStorage('nyoko')` when `isauthenticated: true`.

**Methods:**

| Method | Signature (concept) | Use |
|--------|---------------------|-----|
| get | get(path, { headers, isauthenticated: false, token1 }) | GET. If isauthenticated, adds Bearer token from storage (or token1). |
| post | post(path, { headers, body, isauthenticated }) | POST with jsonEncode(body). |
| put | put(path, { headers, body, isauthenticated }) | PUT with jsonEncode(body). |
| delete | delete(path, { headers, isauthenticated, body }) | DELETE; optional body. |
| multipart | multipart(path, { headers, body, isauthenticated }) | POST multipart. body can contain 'file', 'profile_photo', 'cover_photo' (file paths). |
| updatePackageWithMultipart | (path, ...) | Package update with multipart. |
| uploadImageByUint8 / addPortfolio etc. | Various | Helpers for specific upload flows (see api.dart). |

**WebSocket:** Connection to WSS_URL (from env) for real-time notifications; used by backend/notifications.dart.

**Important:** Controllers and screens should not call ApiWrapper directly for domain logic. They call backend classes (e.g. Auth.login, Profile.getProfile); backend classes call ApiWrapper.

---

## Backend files – overview

| File | Purpose |
|------|--------|
| auth.dart | Login, refresh, verify, signup, forgot, verifyEmail, resendActivation, verifyInvite, me(), logout, autoLogin, checkBlocked. |
| user.dart | User profile, device token, get profile checklist (used by ProfileP). |
| profile.dart | Profile get/update, portfolio, cover/ID upload, become photographer, approval, currency, dashboard, setEmail/setPassword, getCurrency, getMyMapUploads, getMapUploads, getSharedWithMe, getMyShoots, switchProfile, switchToUser. |
| profile_provider.dart | ProfileP (ChangeNotifier): getChecklist() → UserData().getProfileChecklist() → ChecklistModel. |
| bookings.dart | Bookings list/detail, create, deliverables, proposals, calendar. |
| dispute.dart | Dispute create/list. |
| transactions.dart | getTopTen(), payments(). |
| portfolio.dart | getPortfolio(), deletePortfolio(), addPortfolio (path or Uint8List). |
| photovault.dart | deleteFile(deliverableId, fileId). |
| chat.dart | getChats(), getUnreadMessagesCount(). |
| notifications.dart | WebSocket getNewNotifications(), getNotifications(), initiateSocket(), disconnect(), reconnect(). |
| announcements.dart | getAnnouncements(). |
| common.dart | CommonFunctinalities: contactUs(), sendFeedback(), sendInvite(). |
| locations.dart | Location search, detail, collections. |
| location_collections.dart | Saved collections. |
| search.dart | Search. |
| raiting.dart | getPhotogrpaherUserReviewsByUserId(), getReviewsByBookingId(), postReview(), replyToReview(). |
| analytics.dart | App analytics (device id, session, logActivity, linkUser, flush) – not REST. |
| events.dart | Events API. |
| blogs.dart | Blogs API. |
| itinerary-services.dart | createItinerary, verifyOtpOnboarding, getItineraryById, addLocationToItinerary, deleteItinerary, removeLocationFromItinerary, sortItineraryLocations. |
| feed-service.dart | Feed. |
| add-services.dart | Add/post. |

---

## auth.dart – method list (detail)

See **AUTH-MODULE.md** for full table. Summary: POST /auth/jwt/create (login), /auth/jwt/refresh (refresh), /auth/jwt/verify/ (verify), GET /user/me/ (me), POST /user/password_reset/, /user/verify/otp/, /user/resend/otp/, /user/verify/invite/, /user/check/blocked/, DELETE /user/add/device/token/ (logout). Storage keys: token, refresh, user_id, id, username, email, phone, role, data_verified, published, is_staff.

---

## profile.dart – main methods

- getProfile(), updateProfile(ProfileModel), updateProfileImage(path), updateProfileImageWeb(Uint8List), updateCoverPhoto(path), updateCoverImageWeb(Uint8List)
- uploadIdCard(path), uploadIdCardWeb(Uint8List), uploadPortfoliopdf(path), updatePortfolioWeb(Uint8List)
- setEmail(UpdateEmailModel), setPassword(UpdatePasswordModel)
- getCurrency(), updateCurrency(code)
- becomeAPhotographer(), profileSubmittedForApproval()
- getDashboardData(), getMyMapUploads(), getMapUploads(id), getSharedWithMe(), getMyShoots(), addShared(deliverableid)
- switchProfile(), switchToUser()
- updatePublishUnpublish()

All use ApiWrapper with isauthenticated: true unless otherwise documented.

---

## profile_provider.dart – ProfileP

- **getChecklist()** – Calls UserData().getProfileChecklist() (from backend/user.dart), parses to ChecklistModel, sets checklist, isLoading, notifyListeners(). Used by Provider in app.dart; UI (e.g. checklist screen) listens to ProfileP for checklist state.

---

## user.dart

- User profile fetch, device token (add/delete). **getProfileChecklist()** – used by ProfileP.getChecklist(); returns map for ChecklistModel.fromMap().

---

## notifications.dart

- **getNewNotifications()** – Returns WebSocket channel (WSS_URL).
- **getNotifications()** – Fetches notifications list (HTTP).
- **initiateSocket()** – Called after login (InitializationController.refreshApp).
- **disconnect()** – On logout.
- **reconnect()** – When coming back online.

---

## common.dart (backend)

- **CommonFunctinalities.contactUs(ContactUsModel)** – POST /contact_us/, no auth.
- **CommonFunctinalities.sendFeedback(FeedbackModel)** – POST /get_feedback/, no auth.
- **CommonFunctinalities.sendInvite(InviteModel)** – POST /post_invite/, isauthenticated: true.

Models: lib/models/contactus.dart, feedback.dart, invite.dart.

---

## Env

- **BASE_URL**, **API_VERSION**, **WSS_URL** in `lib/Utils/consts/env_file.dart`. Used by ApiWrapper and WebSocket. Can be overridden via .env if wired in env_file.

---

## For the next developer

- Adding a new endpoint: add a static method in the right backend file; use ApiWrapper.get/post/put/delete/multipart with isauthenticated: true when the API requires auth.
- Token is always read from LocalStorage('nyoko') by ApiWrapper when isauthenticated is true; no need to pass token from controllers if using backend classes.
- ProfileP is the only ChangeNotifier in backend; it’s provided in app.dart. Don’t put other global Provider state in backend unless by design; keep GetX and Provider usage consistent with the rest of the app.
