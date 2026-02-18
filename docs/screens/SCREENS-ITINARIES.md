# Itinaries module (`lib/screens/itinaries/`)

My itineraries: list, create, edit, view, and location-picker modal. Uses backend itinerary-services for API.

---

## Folder structure

```
lib/screens/itinaries/
├── controller/
│   ├── itinerary-controller.dart   # ItineraryController
│   └── add-controller.dart        # AddController (get-in-touch / contact form; shared with add/)
├── screens/
│   ├── itinerary-screen.dart     # Main itinerary list/entry
│   ├── my-itinerary.dart         # My itineraries list
│   ├── create-itinerary.dart     # Create new itinerary
│   ├── edit-itinaries.dart       # Edit existing itinerary
│   ├── view-itenary.dart         # View single itinerary
│   └── location-picker-modal.dart # Pick location to add to itinerary
```

---

## ItineraryController (`controller/itinerary-controller.dart`)

**Role:** Fetch and hold list of user itineraries.

**State:**
- `mapRecomendedLoading` (RxBool)
- `itineraries` (RxList<Itinerary>)

**Methods:**
- **fetchItineraries()** – Sets mapRecomendedLoading = true. Calls ItineraryServices().getItinieraries() → assigns to itineraries (or [] on error). finally mapRecomendedLoading = false.

**Dependencies:** backend/itinerary-services.dart (ItineraryServices, getItinieraries), models/itineraries.dart (Itinerary).

---

## AddController (`controller/add-controller.dart`)

**Note:** This file lives under itinaries but contains the same “get in touch” / contact form logic as the add/ module (business name, email, phone, description, categories). It uses AddServices().getInTouch() and Bookings().getFilteredCatagories(). If the itinerary flow has a separate “add location to itinerary” controller, it may be in another file or inline in the screen.

**State:** businessNameController, selectedCategory, phoneNumberController, searchController, emailController, detailsControler, bookingCategory, showSuccess, error, isError, formKey2, yourScrollController.

**Methods:** clearController(), getAllCategories() (Bookings().getFilteredCatagories()), getInTouch(context) (AddServices().getInTouch({...})), _scrollToTop(), dispose().

**Dependencies:** backend/add-services, backend/bookings, not-used-screen/bookings/models (BookingCatagory), Analytics.

---

## Screens

- **itinerary-screen.dart** – Entry or list of itineraries; uses ItineraryController.
- **my-itinerary.dart** – My itineraries list; fetchItineraries(), navigate to view/edit/create.
- **create-itinerary.dart** – Create new itinerary; calls ItineraryServices().createItinerary(...); may use location-picker-modal to add locations.
- **edit-itinaries.dart** – Edit itinerary; load by id (getItineraryById), update (add/remove/sort locations via itinerary-services), save.
- **view-itenary.dart** – View single itinerary (read-only or with edit CTA).
- **location-picker-modal.dart** – Modal to search/select a location and add it to the current itinerary (addLocationToItinerary).

---

## Backend used

- **backend/itinerary-services.dart** – getItinieraries(), createItinerary(...), getItineraryById(id), addLocationToItinerary(...), deleteItinerary(...), removeLocationFromItinerary(...), sortItineraryLocations(...), verifyOtpOnboarding(...). All return http.Response or parsed models as per that file.

---

## Routes

Paths under shell: e.g. AppRoutes.myItinerariesScreen, createItineraryScreen, editItineraryScreen, viewItineraryScreen (see Utils/consts/routes.dart).
