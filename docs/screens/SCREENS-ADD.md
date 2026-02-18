# Add module (`lib/screens/add/`)

“Add” / “Get in touch” and “Post now”: contact form (business name, email, phone, description) and post-now screen. Uses AddController for form state and AddServices/Bookings for API.

---

## Folder structure

```
lib/screens/add/
├── add-controller.dart       # AddController
├── screens/
│   ├── post-now.dart         # Post now screen
│   └── contact-us.dart       # Contact us / get in touch form
```

---

## AddController (`add-controller.dart`)

**Role:** Form state for “get in touch” and category list for any dropdown; submit via AddServices.getInTouch().

**State:**
- `businessNameController`, `phoneNumberController`, `searchController`, `emailController`, `detailsControler` (Rx<TextEditingController>)
- `selectedCategory` (Rx<BookingCatagory>), `bookingCategory` (RxList<BookingCatagory>)
- `showSuccess`, `error` (RxString), `isError` (RxBool), `formKey2`, `yourScrollController`

**Methods:**
- **clearController()** – Clears all text controllers; showSuccess = false.
- **getAllCategories()** – bookingCategory = await Bookings().getFilteredCatagories(); refresh.
- **getInTouch(context)** – Builds body { business_name, email, phone, description }; AddServices().getInTouch(body).then: if "success" set success state; else parse error and set isError, error. EasyLoading.dismiss(). Analytics.trackCustomEvent('get_in_touch', ...).
- **_scrollToTop()** – yourScrollController.animateTo(0).
- **dispose()** – Disposes text controllers.

**Dependencies:** backend/add-services.dart (AddServices.getInTouch), backend/bookings.dart (Bookings.getFilteredCatagories), not-used-screen/bookings/view-bookings/models/bookings.dart (BookingCatagory), Analytics, EasyLoading.

---

## Screens

- **contact-us.dart** – Contact / get in touch form: business name, email, phone, description (and optionally category from bookingCategory). Uses AddController; on submit getInTouch(context). Success/error message or redirect.
- **post-now.dart** – “Post now” flow (e.g. submit a post or request); may reuse AddController or have its own submit to add-services/bookings.

---

## Backend used

- **backend/add-services.dart** – getInTouch(body) – POST with business_name, email, phone, description; returns "success" or error body.
- **backend/bookings.dart** – getFilteredCatagories() – Returns list of BookingCatagory for dropdown.

---

## Routes

Paths: AppRoutes.addScreenRoute ('add'), addPhotoScreen ('add-photo'), getInTouchScreen ('get-in-touch'). Built in app_route_list (addPhoto, getInTouchScreen). Same AddController is used under itinaries (add-controller.dart there has same logic).
