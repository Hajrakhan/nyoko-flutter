# Common module – detailed

Shared helpers and app-wide utilities: token refresh/verify (legacy), date/time/price formatting, app restart, and contact/feedback/invite API. This doc is for the next developer who needs to use or change these.

---

## Where it lives

| Location | What |
|----------|------|
| `lib/common.dart` | Token refresh/verify (legacy), date/time formatters, month names, timeAgo, priceFormatter. |
| `lib/Common/restart.dart` | RestartWidget, restartApp() – full app rebuild. |
| `lib/backend/common.dart` | CommonFunctinalities: contactUs, sendFeedback, sendInvite (API). |

**Note:** ProfileP (checklist) is in `lib/backend/profile_provider.dart` and is documented in BACKEND-MODULE.

---

## lib/common.dart – function list

**Token (legacy – prefer backend/auth.dart)**

- **refreshToken()** → `Future<int>`. Reads storage key **'refreshToken'** (not 'refresh'; backend/auth uses 'refresh'). POST `/auth/jwt/refresh` with body `{ 'token': refreshToken }`. On 200, sets storage 'token' = response.body (raw). Returns 200 or status. Use **Auth.refreshToken()** from backend/auth for correct key and body shape.
- **verifyToken()** → `Future<int>`. Reads 'token'. POST `/auth/jwt/verify` with body `{ 'token': token }`. On 200 sets storage 'token' = response.body. Returns 200 or 401. Prefer **Auth.verifyToken()** in backend/auth (uses /auth/jwt/verify/ and Auth.me()).

**Date / time**

- **dateTimeConverterWhole(DateTime date, { bool timeOnly = false, bool round = false, bool dateOnly = false })**  
  - round: true → round to hour.  
  - timeOnly → "hh:mm a".  
  - dateOnly → same as dateConverter(date).  
  - else → "d MMM yyyy hh:mm a" (e.g. 1 Jan 2021 12:00 AM).
- **dateConverter(DateTime date)** → "d MMM yyyy" (e.g. 1 Jan 2021).
- **dateConverterdMMMYY(DateTime date)** → "d MMM yy" (e.g. 1 Jan 21).
- **monthName(int month)** → Full name (January … December).
- **monthNameShort(int month)** → Short (Jan … Dec).

**Relative time / number**

- **timeAgo(DateTime? date)** → "X years/months/days/hours/minutes/seconds ago" or "just now". Crashes if date is null (caller must ensure non-null).
- **priceFormatter(int price)** → NumberFormat('#,###').format(price) – e.g. 1000 → "1,000".

**Dependencies:** intl (DateFormat, NumberFormat), localstorage, qap/Utils/functions/api.dart (ApiWrapper) for token functions.

---

## lib/Common/restart.dart

- **RestartWidget** – StatefulWidget with required child. Holds a Key; when the key changes, the subtree rebuilds. Used in main.dart: `RestartWidget(child: MyApp())`.
- **RestartWidget.restartApp(BuildContext context)** – Static. Finds _RestartWidgetState via context.findAncestorStateOfType and calls restartApp() on it, which does setState with a new UniqueKey so the whole child tree is recreated.
- **Use case:** After logout or when you need a full app state reset without closing the process.

---

## lib/backend/common.dart – CommonFunctinalities

All static methods; use ApiWrapper.

| Method | Path | Auth | Body / model |
|--------|------|------|--------------|
| contactUs(ContactUsModel) | POST /contact_us/ | false | contactUsModel.toMap() |
| sendFeedback(FeedbackModel) | POST /get_feedback/ | false | feedbackModel.toMap() |
| sendInvite(InviteModel) | POST /post_invite/ | true | inviteModel.toMap() |

**Models:** ContactUsModel (lib/models/contactus.dart), FeedbackModel (feedback.dart), InviteModel (invite.dart). Used from settings (feedback screen, invite screen).

---

## For the next developer

- Use **Auth.refreshToken()** and **Auth.verifyToken()** from backend/auth instead of the top-level refreshToken/verifyToken in common.dart; backend uses storage key 'refresh' and correct API body.
- timeAgo(null) will throw; guard with date != null or provide a default.
- When adding new shared formatters or small utilities used in multiple modules, common.dart is a reasonable place; for API calls, add to the appropriate backend/*.dart or backend/common.dart.
