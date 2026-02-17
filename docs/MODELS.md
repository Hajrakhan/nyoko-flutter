# Models – full doc

All data classes in lib/models/ (and view-bookings/models, auth/models). Used by backend to parse API responses and by controllers/screens. Most have fromJson/fromMap; many have toJson/toMap for sending. No business logic – just shape of data.

---

## Where they live

- **lib/models/** – main model folder. One file per domain (user, profile, booking item, chat, etc.).
- **lib/bookings/view-bookings/models/bookings.dart** – BookingModel and related for bookings list/detail.
- **lib/auth/models/** – LoginModel, TokenData (login.dart), SignupModel (signup.dart). See AUTHENTICATION.md.
- **lib/settings/account_settings/blocked_model.dart** – BlockedModel for blocked users list.

---

## lib/models/ – file by file

**user.dart** – UserModel. fromJson. Used in search, profile, chat.

**profile.dart** – ProfileModel. fromJson, toMap. Current user profile (name, bio, images, location, etc.). Used by ProfileController, Profile backend.

**photogapherProfile.dart** – Photographer public profile and related. ReviewByUserId, Review (fromMap), CreateReview. PhotographerFullProfile (fromMap: firstName, lastName, about, profilePhoto, coverImage, booking_items, portfolio_images, reviews, user_settings, busy_hours). BookingItem, UserSettings, BookingLocation, LocationId, CatagoryId, BusyHours. Used by photographer profile screen, home, search.

**packages.dart** – PackageModel, BookingItem (title, price, duration, coverImage, portfolioImages, locations), Location, CreateBookingItem, UpdateBookingItem. Used by packages flow and bookings.

**portfolio-images.dart** – PortfolioImage (id, user, file). Used by portfolio lists.

**proposal.dart** – ProposalModel, PhotographerReviews, ProposalBookingModel. Proposals for bookings.

**transection.dart** – TransactionModel (data list), Transaction, BookingId, BookingItemId, Photographer, StatusId. Payments/transactions and leaderboard.

**dropboxFile.dart** – DropboxFileModel, BookingDiliverable, Booking, BookingItemId. Photovault/deliverables.

**deliverable.dart** – DeliverableModel, Booking. Deliverables.

**file.dart** – FileModel. Generic file (e.g. chat).

**dashboard-data.dart** – DashbaordData. dashbaordDataFromJson. Dashboard stats.

**chat_model.dart** – ChatModel, Chat, ErId, MessageModel, FileMessage. Chats and messages list/detail.

**bookmark.dart** – BookmarkedUserModel. bookmarkedModelFromJson. Bookmarked photographers.

**notification.dart** – NotificationModel. fromMap. Single notification (type, for_role, message, uri, etc.).

**unread_messages_model.dart** – UnreadNotifications. fromJson. Unread counts for chats/notifications.

**reviews.dart** – ReviewsModel. Reviews list.

**searched.dart** – SearchedModel, Bookingitem, Location. Search results.

**topten.dart** – TopTenModel, Datum. topTenModelFromJson. Leaderboard.

**template.dart** – Template. templateFromJson. Report templates.

**prediction.dart** – Google Places: PlacesAutocompleteResponse, Prediction, PlaceDetails, Result, AddressComponents, Geometry, Viewport, Photos. Autocomplete and place details.

**location.dart** – LocationsModel. Locations list.

**invite.dart** – InviteModel. toMap. Email invite.

**feedback.dart** – FeedbackModel. toMap. Feedback form.

**currency.dart** – CurrencyModel. Currency options.

**contactus.dart** – ContactUsModel. toMap. Contact form.

**checklist.dart** – ChecklistModel. fromMap. Photographer onboarding checklist.

**availibility.dart** – SetAvailibityModel. toMap. Availability payload.

**announcement.dart** – AnnouncementModel. fromMap. Announcements.

**updatepassword.dart** – UpdatePasswordModel. toMap. Password change.

**updateemail.dart** – UpdateEmailModel. toMap. Email change.

---

## view-bookings/models/bookings.dart

BookingModel – id, status, photographer, user, package/booking item, date/time, location, bookingStatus (name), revisedForm (for revision chain), etc. fromMap. Used by PhotoshootController, BookingDetailController, Bookings backend. Other classes in same file for nested data (e.g. status, photographer summary).

---

## Usage pattern

Backend: response body → json.decode or utf8.decode → Model.fromJson(data) or Model.fromMap(data). Return model or list. Controllers hold Rx<Model> or RxList<Model>, call backend, assign. Screens Obx on those. When sending: model.toMap() or build map, pass to ApiWrapper.post/put.

Adding a new API response: add or extend a model in lib/models/ (or feature models folder), use in backend and screen.
