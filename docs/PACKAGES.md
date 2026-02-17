# Packages – full doc

Photographer packages: list my packages, view package detail, create package, edit package, portfolio view. PackagesController holds list, selected package, and form state. Uses Bookings backend (getMyPackages, getPackageById, create/update/delete booking item), ProfileController (getMyCurrency), PortfolioController (portfolio images for package). Used from settings/dashboard (my packages) and from home (public package detail).

---

## Where things live

- **packages/packages-controller.dart** – PackagesController. packages list, selectedPackage, form state (title, price, duration, photo, description, location), categories, location (Places), portfolio ids, images. getPackages, getPackageById, create/update/delete package, getAllCatagories, resetControllers, initializeEditPackage.
- **packages/screens/** – packages-screen (list), package-detail (view-package, view-mobile, view-web), portfolio-view-screen (PackagePortfolio), create-package (CreatePackage), edit-package (EditPkgApp).
- **packages/widgets/** – packageslider, packages-photo-element, edit-package-form, create-pkg-form, attach-potfolio, reused-widgets.

---

## PackagesController

**State:** selectedPackage (PackageModel), packages (RxList), isLoading, error, isError. Text controllers: titleController, priceController, durationController, photoController, descriptionController, locationController. locationSelected, currentIndex, formKey, location (Google Place), locationIds, selectedCategory (BookingCatagory), selectedImagePath, file (XFile), portfolioIds, localportfolioIds, imagesFromGallery, localImagesFromGallery, predictions (FindAutocompletePredictionsResponse). ProfileController Get.put, PortfolioController Get.find. catagories, selectedImagePath, bookingItemToBeUpdated (UpdateBookingItem). serviceEnabled, longerThenExpected 5.

**onInit** – getPackages(), profileController.getMyCurrency(), getAllCatagories().

**getPackages()** – Bookings().getMyPackages() → packages.

**getPackageById(packageId)** – Bookings().getPackageById → selectedPackage.

**deletePackage(id, context)** – Bookings().deleteBookingItem(id). 200: packages.refresh(), pop.

**resetControllers()** – Clear predictions, formKey, portfolioIds, all text controllers, images, selectedCategory, locationIds, location, error.

**initializeEditPackage()** – portfolioController.getPortfolioBe(). imagesFromGallery and portfolioIds from selectedPackage.bookingItem.portfolioImages. Fill title, price, duration, photo, description, cover image from selectedPackage. getAllCatagories(), set selectedCategory from package category, location from package.location[0]. Build bookingItemToBeUpdated (UpdateBookingItem) with current form values. Used when editing existing package.

**getAllCatagories()** – Bookings().getCatagories() → catagories.

**createPackage(context, { pop })** – Validate form, build payload (category, title, price, duration, photos, description, cover, portfolio images, location). Bookings create (multipart or JSON). On success pop if true, getPackages(), clear error. Returns bool.

**updatePackage(context, { pop })** – Same but PUT with selectedPackage.bookingItem.id, UpdateBookingItem. updatePackageWithMultipart or updatePackageWithWeb for cover image. Returns bool.

**getter getAllImages** – [cover image, ...selectedPackage.bookingItem.portfolioImages].

Location: Google Places (FlutterGooglePlacesSdk). predictions for autocomplete. locationIds for API. Validators and parse_error for errors.

---

## Screens

**PackagesScreen** – List of packages (Bookings().getMyPackages or controller.getPackages). Navigate to create, edit, or detail.

**PackageDetailScreen** – Takes package id (and maybe photographer id from route). view-package picks view-mobile or view-web. Shows title, price, duration, description, cover, portfolio images, location. From home it’s public; from settings it’s “my” package.

**PackagePortfolio** – Portfolio view for a package (images only).

**CreatePackage** – CreatePkgForm. PackagesController.createPackage. Categories, location, portfolio attach.

**EditPkgApp** – EditPackageForm, selectedPackage from controller. initializeEditPackage already called by caller. updatePackage on save.

---

## Widgets

**PackagesSlider** – Carousel for package images.

**PackagesPortfolioElement** – Single image in package.

**CreatePkgForm** – Form: title, price, duration, photos, description, cover image, portfolio (attach-potfolio), location (Places), category. Submit → controller.createPackage.

**EditPackageForm** – Same fields, pre-filled from selectedPackage. Submit → controller.updatePackage.

**AttachPotfolio** – Attach portfolio images to package (select from portfolioController.portfolio or upload). portfolioIds, imagesFromGallery.

---

## Backend

Bookings: getMyPackages (GET /booking/bookingItem/), getPackageById (GET /booking/bookingItem/$id/), getCatagories (GET /search/categories or booking/catagory). Create: POST multipart. Update: PUT updatePackageWithMultipart/updatePackageWithWeb. Delete: DELETE /booking/bookingItem/?id=$id. Profile.getMyCurrency for display. Portfolio for images in package (portfolio IDs or upload).

---

## Routes

packagesScreen (list), packagesDetailScreen (detail, child of home photographer-profile and of settings profile), editPackageScreen, createPackageScreen, packagesPortfolioScreen. Paths in AppRoutes.
