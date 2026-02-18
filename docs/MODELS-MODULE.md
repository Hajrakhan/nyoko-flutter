# Models module – detailed

App-wide data shapes for API requests/responses and passing data between screens. Most live in **lib/models/**; auth-specific ones in **lib/auth/models/**. This doc helps the next developer find and use the right model.

---

## Where they live

- **lib/models/** – main folder; one or more classes per file, usually with fromJson/fromMap/toJson/toMap.
- **lib/auth/models/** – LoginModel, TokenData, SignupModel.
- Some features keep models next to the feature (e.g. not-used-screen/bookings/.../models/bookings.dart).

---

## lib/models/ – file list and main classes

| File | Main class(es) | Typical use |
|------|----------------|-------------|
| user.dart | UserModel | User profile from API |
| profile.dart | ProfileModel | Profile edit/display |
| checklist.dart | ChecklistModel | Photographer checklist (booking_item, portfolio, profile_completed, profile_completion_percentage) |
| dashboard-data.dart | DashbaordData | Dashboard stats |
| topten.dart | TopTenModel | Leaderboard / top ten |
| transection.dart | TransactionModel | Payments |
| packages.dart | Package-related | Packages |
| photogapherProfile.dart | Photographer profile | Public photographer profile |
| publicportfolio.dart | Portfolio | Public portfolio |
| portfolio-images.dart | PortfolioImage | Single portfolio image |
| review.dart / reviews.dart | Review, ReviewByUserId, CreateReview | Reviews and create review payload |
| bookmark.dart | Bookmark | Bookmarked items |
| chat_model.dart | ChatModel | Chat list item |
| notification.dart | NotificationModel | Notification item |
| announcement.dart | AnnouncementModel | Announcement |
| unread_messages_model.dart | UnreadNotifications | Unread message count |
| deliverable.dart | Deliverable | Booking deliverable |
| proposal.dart | Proposal | Booking proposal |
| quote.dart | Quote | Quote |
| my-submissions.dart | SubmissionsModel, MySubmissionsModel | Map uploads / submissions |
| my-shoots.dart | MyShootsModel | My shoots / shared with me |
| stepModel.dart | Step model | Multi-step flows |
| location.dart | Location | Location data |
| location_collection.dart | Location collection | Saved collections |
| visited_location.dart | Visited location | Visited places |
| itineraries.dart | Itinerary | Itinerary |
| event.dart | Event | Event |
| blog.dart | Blog | Blog |
| file.dart | File model | File reference |
| dropboxFile.dart | Dropbox file | Dropbox |
| video.dart | Video | Video |
| updatepassword.dart | UpdatePasswordModel | Change password request |
| updateemail.dart | UpdateEmailModel | Change email request |
| feedback.dart | FeedbackModel | Feedback form (name, subject, message, email) |
| invite.dart | InviteModel | Invite (email) |
| contactus.dart | ContactUsModel | Contact form |
| currency.dart | CurrencyModel | Currency |
| availibility.dart | Availability | Availability |
| template.dart | Template | Template |
| prediction.dart | Prediction | Prediction |
| searched.dart | Searched | Search result |

---

## Typical pattern

- **fromJson(Map)** or **fromMap(Map)** – parse API response or map.
- **toJson()** / **toMap()** – send to API or store.
- Some have **copyWith(...)** for immutable updates.
- Used by: **backend/** (parse responses, build request bodies), **screens/controllers** (hold or pass data).

---

## Auth models (lib/auth/models/)

- **login.dart** – **LoginModel**: email, password, error, token, refreshToken; fromJson uses json['access'], json['refresh']. **TokenData**: decoded JWT payload (userId, isStaff, exp, email, etc.).
- **signup.dart** – **SignupModel**: fullName, email, phone, password, etc.; toMap for signup API.

---

## ChecklistModel (used by ProfileP)

- **checklist.dart** – bookingItem, portfolio, profileCompleted, profileCompletionPercentage. fromMap keys: "booking_item_exists", "portfolio_exists", "profile_completed", "profile_completion_percentage". Used by backend/profile_provider.dart and checklist UI.

---

## For the next developer

- When the API adds a new field, add it to the corresponding model and to fromJson/toJson (or fromMap/toMap) so parsing doesn’t drop it.
- New API entity → add a new file (or class) in lib/models/ and use it from the right backend file and screens.
- Naming: many files are lowercase with underscores (e.g. photogapherProfile.dart – note typo “photogapher”); keep existing names to avoid breaking imports.
