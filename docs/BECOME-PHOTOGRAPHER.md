# Become a photographer – full doc

Flow for a user to register as a photographer: complete profile, portfolio, package, ID card, then submit for approval. Backend uses Profile.request/approval and profile/portfolio/ID APIs. Separate onboarding “welcome” screen (onboard-as-photographer) explains the benefits then can lead into this flow.

---

## Where things live

- **becomeaph/become-photo-controller.dart** – BecomePhotographerController. Checklist state (isProfileComplete, isPortfolioComplete, isPackageUploaded, isCardAttached, isChecklistComplete), becomePhotographer(), updateProfile(), updatePackage(), uploadPortfolioPdf(), uploadIdCardWeb(). Uses ProfileController and PackagesController (Get.put).
- **becomeaph/screens/** – BecomePhotographerScreen (picks app vs web), BecomePhotographerScreenApp, BecomePhotographerScreenWeb. App version uses Onboarding package with pages: checklist, editProfile, portfolioUplaod, addPackage, idCard, success.
- **becomeaph/widgets/** – add-package.dart (AddPackage), add-idcard.dart (AddIdCard), portfolio-uplaod, Update-profile, become-photo-widgets, message (ProfileInReviewApp etc.), custom-dialogue (CustomDialog).
- **becomeaph/onboarding.dart** – OnboardasPhotographer. Carousel/welcome screens (“Your New Headquarters”, “Automation”, “Always In Control”) with images and CTA to start become-photographer or go to dashboard/home. Not the same as the Onboarding package used inside BecomePhotographerScreenApp.
- **Backend** – Profile.becomeAPhotographer() = POST /user/request/approval/. Profile.profileSubmittedForApproval() = GET /user/request/approval/. Profile.updatePortfolioWeb (PDF), Profile.uploadIdCardWeb (image bytes). Profile and Portfolio and Bookings for profile/portfolio/package CRUD.

---

## BecomePhotographerController

**State:** nationalId (RxString, path or URL of uploaded ID), currentIndex (RxInt), portfolio (RxString, PDF name/path), error, isError. places = FlutterGooglePlacesSdk for location. RegExp urlRegex for URL check.

**becomePhotographer()** – Calls Profile.becomeAPhotographer(). Returns status string: "success" or error message from backend. Backend: POST /user/request/approval/, auth. 201 → "success"; else decodedJson['error'] or "Try again later".

**updateProfile(context)** – profileController.editProfile(context, goBackToFirstTab: false). If true: clear profile errors, EasyLoading showSuccess profileUpdated, delay 3s, dismiss, return true. Else false.

**uploadPortfolioPdf(context)** – Check permissions. FilePicker pickFiles type pdf. If web: bytes → Profile.updatePortfolioWeb(imageBytes). 200: dismiss, showSuccess "Uploaded", set profileController.profile.value.pdfAttached = true, portfolio.value = filename. Else: path → profileController.uplaodPortfolioPdf(path). success: portfolio.value = path, profile.pdfAttached = true. Invalid file type: showSnackBar invalidPDFFile. catch: showSnackBar pDFUploadFailed.

**uploadIdCardWeb(context)** – ImagePicker pickImage gallery. Allowed png, jpg, jpeg. Read bytes, Profile.uploadIdCardWeb(bytes). "success": nationalId = path, dismiss, profileController.isError false, profile.cardAttached = true. Else set profileController.error. Invalid type: showSnackBar invalidImageType.

**updatePackage(context)** – If packages not empty: selectedPackage = packages[0], packagesController.updatePackage(pop: false, context). Else packagesController.createPackage(context, pop: false). On success: clear error, showSuccess packageUpdated, delay 2s, return true. Else false.

**publishUnpublishPhotographer()** – Empty. Not used.

**Getters (checklist):**
- isChecklistComplete = isProfileComplete && isPortfolioComplete && isPackageUploaded && isCardAttached.
- isPortfolioComplete = portfolioController.portfolio.length >= 10.
- isPackageUploaded = packagesController.packages.isNotEmpty.
- isCardAttached = profileController.profile.value.cardAttached == true.
- isProfileComplete = profileImage != "" && coverImage != "" && firstName != "" && homeLocation != "" && about != "".

So the flow is: complete profile (pic, cover, name, location, about), add at least 10 portfolio images, add at least one package, attach ID card. Then submit request/approval.

---

## Screens and pages (app)

**BecomePhotographerScreen** – LayoutBuilder: width > 600 → BecomePhotographerScreenWeb, else BecomePhotographerScreenApp.

**BecomePhotographerScreenApp** – Puts ProfileController (Get.find), PackagesController (Get.put), BecomePhotographerController (Get.put). ScrollController, currentIndex (local state 0..5). Onboarding widget (package: onboarding), startPageIndex: currentIndex, onPageChange: clear errors and set currentIndex. pages: checklist(), editProfile(), portfolioUplaod(), addPackage(), idCard(), success(context). Back button: if currentIndex 0 pop twice, else set currentIndex 0. Close: pop twice.

**checklist()** – PageModel with checklist UI. Shows progress (0–100 Complete). Text “Complete these steps to become a photographer.” Then getFields for: (1) Complete your Profile – check profileImage, coverImage, firstName, homeLocation, about; tap → currentIndex 1. (2) Upload at least 10 portfolio images – check portfolioController.portfolio.length >= 10; tap → currentIndex 2. (3) Add a Package – check packages.isNotEmpty; tap → currentIndex 3 (if packages exist, set selectedPackage and initializeEditPackage). (4) Verify your Identity – check profile.idCard != null or nationalId != ""; tap → currentIndex 4. Then a big button: if all four are done (profile complete, 10+ portfolio, package, cardAttached), call profileController.becomePhotographer(). If status "success", set currentIndex 5 (success page). Else show error (profileController.error). So the “submit” happens from the checklist page when everything is green.

**editProfile()** – EditProfile tab (settings/profile). User fills profile: pic, cover, name, location, about. On continue/callback the app can move to next page (portfolioUplaod).

**portfolioUplaod()** – Portfolio upload: at least 10 images (PortfolioController, portfolio tab or portfolio upload widget). Continue → currentIndex 3 (addPackage).

**addPackage()** – AddPackage.view(context, onPressed, false). onPressed: becomephotographerController.updatePackage(context); if true setState currentIndex 4. So add or edit one package then move to ID.

**idCard()** – ID card upload. AddIdCard.view with uploadIdCard = becomephotographerController.uploadIdCardWeb (or path version for app). When done user can go to success or submit from checklist. (In this flow success is only after submit; so ID page usually has “Continue” that could go to success screen that says “submitted for approval” or similar.)

**success(context)** – Final page after becomePhotographer() returns "success". Typically “You’re all set”, “We’ll review and notify you”, maybe button to go home/dashboard.

Web version (BecomePhotographerScreenWeb) will have same steps in a different layout (e.g. stepper or single scroll). Same controller and same backend.

---

## Widgets

**AddPackage** – view(context, onPressed, isWeb). Heading “Add a Package”, description, form with packagesController.formKey. Uses attach-potfolio and package form fields (title, price, duration, etc.). Submit: onPressed (which in app calls updatePackage then moves to index 4). ReusedWidgets, validators, shimmer for loading.

**AddIdCard** – view(context, isWeb, onPressed, uploadIdCard). Heading “Add your ID card”, description, error from profileController. ID preview (if nationalId set): image or placeholder. Button to upload: calls uploadIdCard (uploadIdCardWeb or file picker for app). Ensure ID is visible and valid type (png, jpg, jpeg).

**portfolio-uplaod** – Portfolio upload UI (min 10 images). Used in portfolioUplaod page.

**Update-profile** – Wrapper or copy of edit-profile content for use in become-photographer flow.

**become-photo-widgets** – Shared UI (headings, buttons, etc.).

**message.dart** – ProfileInReviewApp: message shown when profile is under review (e.g. after submit). CustomDialog for dialogs.

---

## Onboarding (onboard-as-photographer)

**onboarding.dart** – OnboardasPhotographer. List of 3 items: title, description, image (and webImage). currentIndex for carousel. changeIndex. Used when user first taps “become a photographer” to show benefits (dashboard, automation, control). Then CTA to actually start the flow (BecomePhotographerScreen) or go to dashboard/home. SettingController may be used to switch context. So: onboarding = welcome carousel; become-photographer screen = the actual steps (checklist → profile → portfolio → package → ID → success).

---

## Backend used

- **POST /user/request/approval/** – auth. Submit for photographer approval. 201 = success. Called when all steps done and user taps submit on checklist. Profile.becomeAPhotographer().
- **GET /user/request/approval/** – auth. Get status: approved / not approved / error. Profile.profileSubmittedForApproval(). Used elsewhere (e.g. settings) to show “already submitted” or “approved”.
- **Profile.getProfile(), updateProfile(), updateProfileImage/Web, updateCoverPhoto/Web** – profile and images.
- **Profile.updatePortfolioWeb(bytes)** – portfolio PDF (multipart).
- **Profile.uploadIdCardWeb(bytes)** – ID card image (multipart). Backend likely sets profile.idCard or cardAttached.
- **Portfolio** – GET /user/portfolio/, add (multipart), delete. For the 10+ images.
- **Bookings** – getMyPackages, create package, update package. For “add a package” step.
- **UserData.getProfileChecklist()** – GET /user/profile/checklist/. Optional for showing checklist state from server.

After approval, backend sets user as photographer (or data_verified). App gets approval via notification (approval_request_approved) or when user opens app and we call profileSubmittedForApproval or me(). Then we set data_verified in storage and switchProfile or go to dashboard (see app.dart and SettingController).

---

## Routes

- **become-photographer** – BecomePhotographerScreen. Under settings (e.g. /settings/become-photographer).
- **onboard-as-photographer** – OnboardasPhotographer (onboarding.dart). Under settings. Entry from “Become a photographer” in settings can go to onboarding first then to become-photographer screen.

---

## Flow summary

1. User goes to settings → Become a photographer. Can see onboarding (OnboardasPhotographer) first or go straight to BecomePhotographerScreen.
2. BecomePhotographerScreen (app): Onboarding with 6 pages. Page 0 = checklist: show 4 items (profile, 10 portfolio, package, ID). When all done, button calls becomePhotographer() → POST /user/request/approval/. Success → go to page 5 (success). Page 1 = edit profile. Page 2 = portfolio upload. Page 3 = add package (PackagesController). Page 4 = ID card (uploadIdCardWeb or file). Page 5 = success message.
3. Web: same steps in BecomePhotographerScreenWeb layout.
4. After submit, backend queues for admin approval. When approved, user gets notification or on next me() we get data_verified/role; we set data_verified and switch to photographer view (dashboard).
