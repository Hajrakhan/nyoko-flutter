# Backend / API – full doc

All server calls go through **Utils/functions/api.dart** (ApiWrapper). No UI in lib/backend – only request/response and parsing into models. Base URL and version come from **Utils/consts/env_file.dart**: envConsts().BASE_URL (e.g. https://stage.nyoko.com/api/), API_VERSION (v1), WSS_URL (wss://stage.nyoko.com). Full URL = BASE_URL + API_VERSION + path, e.g. .../api/v1/booking/.

---

## ApiWrapper (Utils/functions/api.dart)

Token for authenticated calls: LocalStorage('nyoko').getItem('token'). Header: Authorization: Bearer $token. Content-Type application/json for get/post/put/delete.

- **get(path, { headers, isauthenticated, token1 })** – GET. token1 overrides storage token if set.
- **post(path, { headers, body, isauthenticated })** – POST, body jsonEncode(body).
- **put(path, { headers, body, isauthenticated })** – PUT, body jsonEncode(body).
- **delete(path, { headers, isauthenticated, body })** – DELETE, optional body.
- **multipart(path, { headers, body, isauthenticated })** – POST multipart. body can have 'file', 'profile_photo', 'cover_photo' (file path) – added as MultipartFile.fromPath. Other keys go as fields.
- **updatePackageWithMultipart(path, ...)** – PUT multipart for package update. body['cover_image'] from path, body['portfolio_images'] as string (brackets stripped). Rest as fields.
- **updatePackageWithWeb(path, imageBytes, ...)** – PUT multipart for web, cover_image from Uint8List.
- **uploadImageByUint8(path, ...)** – multipart with image bytes (fieldName, imageName, body, isFile etc.). Used for profile pic, cover, chat file, ID card, portfolio PDF on web.
- **WebSocket** – WebSocketWrapper in same file (or nearby) uses WSS_URL for notifications and chat. connect(path), close(channel).

---

## auth.dart – Auth

Static class, same storage = LocalStorage('nyoko').

- POST /auth/jwt/create – login (email, password). Returns access + refresh. We decode JWT payload, store token, refresh, user_id, is_staff.
- POST /auth/users/ – signup (first_name, last_name, phone, email, password, re_password). Returns Response; caller checks 201/400/500.
- POST /auth/jwt/refresh – body { refresh }. Returns new access; we set token.
- POST /auth/jwt/verify/ – body { token }. 200 → me(); 401 → refreshToken().
- GET /user/me/ – auth. We store id, username, email, data_verified, published, role, currency.code.
- GET /user/check/email/$email – email exists check. 406 = exists.
- POST /user/password_reset/ – body { email }. Forgot password.
- POST /user/verify/otp/ – body { email, otp }. Verify email OTP.
- POST /user/resend/otp/ – body { email }. Resend OTP.
- POST /user/verify/invite/ – body { code }. Invite code.
- POST /user/check/blocked/ – body user_id, photographer_id. Returns is_blocked.
- DELETE /user/add/device/token/ – body { device_token }, auth. Logout: remove device from server.

---

## user.dart – UserData

- GET /user/$id/ – user by id. Returns UserModel (fromJson).
- GET /user/portfolio/$id/ – portfolio images for user. Returns list PortfolioImage.
- GET /user/block/ – auth. Blocked users list. blockedModelFromJson.
- POST /user/block/ – auth, body { blocked_user: id }. Block user.
- DELETE /user/block/?blocked_user=$id – auth. Unblock.
- DELETE /user/account/deletion/ – auth, body { password, action }. Delete account.
- POST /settings/report/complaints/ – auth, body title, against_user, details, other, template_id. Report user.
- POST /user/bookmarks/ – auth, body { bookmarked_user: id }. Bookmark.
- GET /user/bookmarks/ – auth. List bookmarks. bookmarkedModelFromJson.
- GET /user/profile/checklist/ – auth. Profile checklist (onboarding). Returns JSON map.
- GET /settings/report/ – auth. Report templates. templateFromJson.
- POST /user/availability/ – auth, body SetAvailibityModel.toMap(). Set availability.
- POST /user/reset/password/ – no auth, body { code, password }. Reset password after forgot. Returns 200 or error in body.

---

## profile.dart – Profile

Static, storage = LocalStorage('nyoko').

- GET /user/profile/ – auth. Current user profile. ProfileModel.fromJson.
- POST /user/switch/role/ – auth. Switch user/photographer. We toggle role in storage and return "user" or "photographer".
- PUT /user/profile/ – auth, body profile.toMap(). Update profile.
- POST /user/profilepic/ – auth, multipart profile_photo (path). Update profile image. Also updateProfileImageWeb(Uint8List).
- POST /user/cover/ – auth, multipart cover_photo. updateCoverPhoto(path) or updateCoverImageWeb(bytes).
- POST /auth/users/set_email/ – auth, UpdateEmailModel. 204 = success.
- POST /auth/users/set_password/ – auth, UpdatePasswordModel. Set new password.
- GET /user/update/currency/ – auth. Get currency options.
- POST /user/update/currency/ – auth, body { currency: code }. Set currency.
- POST /user/request/approval/ – auth. Submit for photographer approval (become a photographer). 201 = success. becomeAPhotographer().
- GET /user/request/approval/ – auth. Status: approved / not approved / error. profileSubmittedForApproval().
- GET /user/dashboard/ – auth. Dashboard data. dashbaordDataFromJson. getDashboardData().
- Portfolio: GET /user/portfolio/ (auth), DELETE /user/portfolio/?id=$id (auth), multipart add (portfolio.dart).
- updatePortfolioWeb (PDF bytes), uploadIdCardWeb (bytes) – used in become-a-photographer flow.

---

## bookings.dart – Bookings

Instance class. BookingModel from view-bookings/models/bookings.dart. PackageModel etc. from models/packages.dart.

- GET /booking/ – auth. List my bookings. List BookingModel.
- GET /booking/booking/$id/ – auth. Single booking. BookingModel.
- POST /booking/proposal/ – auth, body proposal map. sendProposal. 201 = success.
- POST /booking/ – auth, body booking.toMap(). bookPackage. 201 = success. Web: Facebook pixel addToCart, lead on success.
- PUT /booking/ – auth, body. revisePackage. 200.
- POST /chat/message/ – auth, body. Send message (e.g. from booking flow).
- POST /chat/revision/ – auth. Revision message.
- POST /booking/dispute/ – auth, body { booking: id, reason }. startaDispute.
- GET /booking/dispute/?booking_id=$bookingId – auth. getDisputeDetails. List BookingDsipute.
- GET /booking/catagory/?id=$id – catagory. BookingCatagory.
- GET /booking/catagory/availability/ – categories with availability.
- GET /search/categories – no auth. getFilteredCatagories. Categories for filters.
- GET /booking/bookingItem/ – auth. My packages (getMyPackages). List.
- GET /booking/bookingItem/$id/ – auth. Single package.
- POST (multipart) create package, PUT update package, DELETE /booking/bookingItem/?id=$id – package CRUD. updatePackageWithMultipart, updatePackageWithWeb for update.
- PUT /booking/update/status/ – auth. Update booking status (accept, confirm, deliver, etc.).
- POST /files/external-link/ – auth. External link for deliverable (photovault).
- GET /booking/availability/$id/$date/ – auth. Availability for photographer/date.
- PUT (availability update), GET for availability list. getFilteredCatagories uses /search/categories.

---

## transactions.dart – TransactionsBe

- GET /payment/topten/ – auth. Leaderboard. topTenModelFromJson. getTopTen().
- GET /payment/ – auth. Payments list. transactionModelFromJson. payments().

---

## search.dart – SearchData

- GET /search/user?format=json&searchterm=$search&offset=&limit=&category= – optional auth. searchUser. Returns list SearchedUserModel.
- GET /search/photographer/searched/$search?name=$search – auth optional. searchPhotographerUsername. List UserModel.
- GET /user/photographer/$id/?format=json – auth optional. getPhotographerProfileById. PhotographerFullProfile. Web: updateMetaTags with name, about, profilePhoto.

---

## raiting.dart

- GET /review/user/$id/ – reviews for user (public).
- GET /review/$id/ – auth. Review detail.
- POST /review/ – auth, body. Create review.
- POST /review/reply – auth. Reply to review.

---

## portfolio.dart

- GET /user/portfolio/ – auth. My portfolio images.
- DELETE /user/portfolio/?id=$id – auth. Delete image.
- POST multipart – add portfolio image (file path).

---

## photovault.dart

- POST /files/make-new-dilivry-folder/ – auth. Create delivery folder.
- DELETE (folder) – auth.
- GET (deliveries) – auth. getFolder, get all deliveries, get delivery by bookingId. DeliverableModel, etc.

---

## locations.dart

- POST /booking/location/ – body (location payload). Create or resolve location for booking.

---

## notifications.dart – Notifications

WebSocket: WebSocketWrapper.connect('/ws/notifications/'). Stream: pong, or event (e.g. new_message → ChatControllerGetx.getUnreadMessagesCount), or new_notifications → NotificationModel, then getUnreadMessagesCount. Timer every 30s checkSockets. disconnect(), reconnect().

- GET /notification/ – auth. getNotifications(). List NotificationModel.
- POST /notification/mark_all_as_read/ – auth. Mark all read.
- POST /notification/read/$id/ – auth. Mark one read.
- POST (device token etc. if any).

---

## chat.dart – ChatController

- GET /chat/ or GET /chat/$pageSize/$pageKey/?role=$role – auth. getChats. List ChatModel.
- GET /notification/unread_chats_and_notifications/ – auth. getUnreadMessagesCount. UnreadNotifications.
- POST /chat/file/ – auth, multipart, body chat_id. sendFileByWeb (image or file). Returns MessageModel.
- POST /chat/ – auth, body. Create chat.
- POST /chat/message/ – auth, body. Send message.
- POST /chat/seen/ – auth. Mark seen.
- GET (messages for a chat – pagination). Chat WebSocket if any in same file or api.dart.

---

## announcements.dart – AnnouncementsData

- GET /notification/announcements/?offset=$offset&limit=$limit – no auth. getAnnouncements. List AnnouncementModel.

---

## common.dart – CommonFunctinalities

- POST /contact_us/ – no auth, ContactUsModel.toMap(). contactUs.
- POST /get_feedback/ – no auth, FeedbackModel.toMap(). sendFeedback.
- POST /post_invite/ – auth, InviteModel.toMap(). sendInvite.

---

## dispute

Dispute API is on Bookings class: POST /booking/dispute/, GET /booking/dispute/?booking_id=. Model BookingDsipute in backend/dispute.dart (id, booking, reason, status, user, created, updated). No separate Dispute backend file – it’s in bookings.dart.

---

## Summary by domain

- **Auth/session:** Auth (login, signup, verify, refresh, me, forgot, OTP, logout, check blocked).
- **User:** UserData (user by id, portfolio, block, bookmarks, delete account, report, checklist, availability, reset password).
- **Profile:** Profile (get/update profile, switch role, profile pic, cover, set email/password, currency, request approval, dashboard, portfolio, ID card, PDF portfolio).
- **Bookings:** Bookings (list, get, proposal, book, revise, message, revision, dispute, categories, booking items CRUD, status update, external link, availability).
- **Payments:** TransactionsBe (top ten, payments list).
- **Search:** SearchData (search user, search photographer by username, photographer profile by id).
- **Reviews:** raiting (get reviews, create, reply).
- **Portfolio:** portfolio (list, add, delete).
- **Photovault:** photovault (create folder, get folder/deliveries, delete).
- **Locations:** locations (create/resolve location for booking).
- **Notifications:** Notifications (WebSocket, get list, mark read).
- **Chat:** ChatController (chats list, unread count, create chat, send message, send file, seen).
- **Announcements:** AnnouncementsData (list paginated).
- **Misc:** CommonFunctinalities (contact, feedback, invite).

All use ApiWrapper; auth uses isauthenticated: true and the same token from storage. Errors are returned as status codes or in response body; callers (controllers/screens) parse and show messages.
