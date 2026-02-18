# Location module (`lib/screens/location/`)

Single location detail: fetch by slug (and optional Google Places id), show nearby locations, and reviews (app + Google) with filters and add-review dialog.

---

## Folder structure

```
lib/screens/location/
├── controller/
│   ├── location_controller.dart   # LocationController
│   └── review_controller.dart     # ReviewController
├── screen/
│   └── location.dart              # Location detail screen
└── widgets/
    ├── review_summary_card.dart
    ├── review_section.dart
    ├── review_card.dart
    ├── rating.dart
    └── add_review_dialog.dart
```

---

## LocationController (`controller/location_controller.dart`)

**Role:** Load one location by slug and optional Google Places id; load nearby locations; compute combined rating and total review count.

**State:**
- `location` (Rx<ExploreLocation?>)
- `isLoading` (RxBool)
- `nearbyLocations` (RxList<ExploreLocation>)
- `isNearbyLoading` (RxBool)

**Methods:**
- **fetchLocationBySlug(slug, google_places_id)** – Sets isLoading = true. Calls SearchData().getLocationBySlug(slug, google_places_id) → location.value. If result has id containing "google_places", calls fetchNearbyLocations(latitude, longitude); else fetchNearbyLocations(id: result.id). On null result clears nearbyLocations. finally isLoading = false.
- **getRating()** – Combines Google rating and app rating: (googleStars + appStars) / totalReviews(); returns string with one decimal (e.g. "4.5").
- **totalReviews()** – (location.value?.totalReview ?? 0) + (Google count; if googleRating "0.0" then 0 else 5).
- **fetchNearbyLocations({id, latitude, longitude})** – isNearbyLoading = true; SearchData().getNearbyLocations(id / latitude / longitude) → nearbyLocations.assignAll(result); isNearbyLoading = false.

**Dependencies:** backend/search (SearchData), not-used-screen/homescreen/models/mapLocation (ExploreLocation).

---

## ReviewController (`controller/review_controller.dart`)

**Role:** Load reviews for a location (app + Google), filter by tab (all / app / Google), show summary, and submit new review (app).

**State:**
- `reviews` (RxList<Review>), `localReviews` (RxList<Review>)
- `reviewSummary` (Rx<ReviewSummary?>)
- `isLoading` (RxBool), `selectedTab` (RxString: 'all', 'app', 'google')
- `error` (RxString), `googlePlacesId` (RxString), `currentLocationId` (RxString)

**Methods:**
- **fetchReviews(locationId, {googlePlacesId})** – Sets isLoading, error = '', currentLocationId. Fetches local reviews via _fetchLocalReviews(locationId); if googlePlacesId provided, _fetchGoogleReviews(googlePlacesId). Merges into allReviews; filters by selectedTab (ReviewType.all / app / google); _updateReviewSummary(allReviews); reviews.value = filtered.
- **_fetchLocalReviews(locationId)** – Uses API (backend/raiting or locations) to get reviews for location.
- **_fetchGoogleReviews(googlePlacesId)** – Calls Google Places or app backend that proxies it; returns List<Review> with type ReviewType.google.
- **_updateReviewSummary(allReviews)** – Computes totalRating, reviewsByType, ratingDistribution; sets reviewSummary (ReviewSummary model).
- **setSelectedTab(tab)** – selectedTab.value = tab; refetch or filter existing reviews.
- **submitReview(locationId, rating, text, ...)** – Validates; calls backend (e.g. Raiting.postReview or equivalent for location); on success refetches reviews and summary.
- **replyToReview(reviewId, text)** – If API supports; Raiting.replyToReview.

**Dependencies:** backend/raiting (getReviewsByBookingId or location-based review API), models/review (Review, ReviewSummary, ReviewType), Utils/functions/api (ApiWrapper if direct call), env (for API base).

---

## Screen

- **screen/location.dart** – Location detail page: hero image, title, rating (LocationController.getRating()), total reviews (totalReviews()), description, nearby section (LocationController.nearbyLocations), and reviews section (ReviewController.reviews, reviewSummary, selectedTab). Uses review_summary_card, review_section, review_card, rating widget, and add_review_dialog for submit. Typically receives slug (and optional google_places_id) from route; onInit calls fetchLocationBySlug and fetchReviews.

---

## Widgets

- **review_summary_card.dart** – Shows review summary (average, distribution, counts by type).
- **review_section.dart** – Tab bar (all/app/google) + list of review_card.
- **review_card.dart** – Single review: author, rating, text, date, type badge.
- **rating.dart** – Star display (read-only or input for add review).
- **add_review_dialog.dart** – Dialog: rating picker, text field; submit calls ReviewController.submitReview.

---

## Backend used

- **backend/search.dart** – getLocationBySlug(slug, google_places_id), getNearbyLocations(id / latitude / longitude).
- **backend/raiting.dart** – postReview, replyToReview; and location-based review fetch if available (or backend/locations).

---

## Routes

Location detail is typically `/location/:slug` with optional query param for google_places_id. Defined in app_routes or app_route_list (e.g. locationDetailScreen).
