# Home screen – full doc

Main discovery: home screen (browse, search), photographer cards, public photographer profile, package detail, and reviews. HomeController for categories and bookmarks; PhotographerController for one photographer profile; ReviewsController for reviews. No shell – home is inside the bottom-nav shell. Folder typo: photogrpaher.dart (not photographer).

---

## Where things live

- **homescreen/controller/home_controller.dart** – HomeController. categories, bookmarkedUsers, getPhotographerByUsername, bookmarkUser, getAllCategories, getBookMarkedPhotographers.
- **homescreen/screens/** – home_screen (picks layout), homescreen-app, home-screen-web.
- **homescreen/widgets/** – slider (ImagesSlider), search_photographer (SearchPhotographer), photographer_card_app, photographer_card_web, package_slider_web, user-lazy-loading.
- **homescreen/models/** – searchedUser.dart (SearchedUserModel).
- **homescreen/photogrpaher.dart/profile/** – controller (photographer_controller), screens (photographer, photographer_app, photographer_web, photographer-portfolio), widgets (loading-app).
- **homescreen/photogrpaher.dart/reviews/** – controller (reviews-controller), screens (reviews_screen, add-review-section), widgets (reviewCard, reviewSection-app, review-section-web, rating-widget).

---

## HomeController

**State:** pageSize 5, tabController (late), allSearchedUsers, bookmarkedUsers (RxList BookmarkedUserModel), isLoading, categories (RxList BookingCatagory), selectedCategory (Rx BookingCatagory?).

**onInit** – getAllCategories().

**getAllCategories()** – Bookings().getFilteredCatagories() → categories. Used for filter chips or dropdown on home/search.

**getBookMarkedPhotographers()** – UserData().getBookmarkUser() → bookmarkedUsers.

**bookmarkUser(photographerId)** – UserData().bookmarkUser(photographerId). Returns true if 200.

**getPhotographerByUsername(search)** – SearchData().searchPhotographerUsername(search) → List UserModel. Used by search bar.

---

## PhotographerController

**State:** photographerProfile (PhotographerFullProfile), searchedUserModel, loading.

**getPhotographerProfileById(id, { packageDetailId })** – SearchData().getPhotographerProfileById(id) → photographerProfile. If packageDetailId set, CreateBookingController.selectedPkg = matching booking item from photographerProfile.bookingItems.

**isPhotographer(context)** – AuthController().isVerifiedPhotographer.

**isMe(id, username)** – Compare storage id or username.

**Getters:** profilePhoto, fullName, coverPhoto, homeLocation, about, getRating (totalRating + totalReviews by role), getAllImages (cover + portfolioImages).

---

## ReviewsController

**State:** reviews (List Review), averageAndCount, _reviewsByUserId (ReviewByUserId), loading, allReviews, selectedIndex, showAllReviewsPhotographer, showAllReviewsUser.

**reviewsByUserId** – getter for _reviewsByUserId.value.

**fetchReviewsCountandAvrage()** – storage id, SearchData().getPhotographerProfileById(id) → averageAndCount = [totalRating, totalReviews].

**fetchAllReviewsByUserId(id)** – BookingReviwsData.getPhotogrpaherUserReviewsByUserId(id) → _reviewsByUserId.

**fetchReviewsByBookingId(id)** – BookingReviwsData.getReviewsByBookingId(id) → reviews. Used for booking-specific reviews.

Profile screen deletes ReviewsController on enter so we get fresh data.

---

## Screens

**HomeScreen** – Stateful. LayoutBuilder: width > 600 home-screen-web else homescreen-app. Shows slider, search, list of photographers (from search or featured). Uses HomeController.

**HomeScreenApp / HomeScreenWeb** – List with photographer cards (PhotographerCardApp, PhotographerCardWeb), search, slider. Lazy load or pagination (user-lazy-loading). Categories filter.

**PhotographerScreen** – Stateful. Takes id (from route photographerId, decoded). Optional chatId, bookingId (path or extra). Get PhotographerController, getPhotographerProfileById(id). Picks PhotographerScreenApp or PhotographerScreenWeb. Tabs: profile info, packages, reviews, portfolio. Links: book (create booking), send message (create chat or open chat).

**PhotographerScreenApp / PhotographerScreenWeb** – Layout and tabs. Package list, portfolio tab (PhotographerPortfolioMobile).

**ReviewsScreen** – List of reviews for photographer. fetchAllReviewsByUserId or fetchReviewsByBookingId. ReviewCard, rating widget. addReviewScreen – form to add review (after booking completed). Uses ReviewsController.

**PackageDetailScreen** – In package-detail: view-package picks view-mobile or view-web. One package: title, price, duration, description, images, location. From home it’s public; from settings it’s my package. Same widget.

---

## Widgets

**ImagesSlider** – Carousel (e.g. splash or featured). **SearchPhotographer** – Search field, calls getPhotographerByUsername or searchUser, shows results. **PhotographerCardApp / PhotographerCardWeb** – One card: photo, name, rating, tap → photographer profile. **PackagesSliderWeb** – Package carousel on web. **user-lazy-loading** – Lazy list of users/photographers. **loading-app** – Loading shimmer for photographer profile.

---

## Backend

SearchData: searchUser (search term, pagination, category), searchPhotographerUsername, getPhotographerProfileById (PhotographerFullProfile). Bookings: getFilteredCatagories. UserData: getBookmarkUser, bookmarkUser. BookingReviwsData (raiting): getPhotographerUserReviewsByUserId, getReviewsByBookingId. See BACKEND.md.

---

## Routes

home is shell child. Nested: photographer-profile/:photographerId (PhotographerScreen, id decoded). package detail under photographer or under settings. create-booking-screen/:photographerid (optional :packageDetailId) under profile. send-a-message/:chatId, create-chat-and-message/:photographerId. All use encodeBookingId/decodeBookingId for ids.
