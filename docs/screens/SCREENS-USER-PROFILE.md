# User profile module (`lib/screens/user-profile/`)

Current user’s profile screen: profile info, albums, map uploads, settings drawer, and links to view images and video. Uses ProfileController and UserProfileController from settings/profile.

---

## Folder structure

```
lib/screens/user-profile/
├── user-profile.dart           # Main UserProfileScreen
├── new-user-profile.dart/
│   └── screen.dart            # Alternate profile screen
├── video-player-screen.dart   # Video playback
├── settings-drawer.dart       # Drawer (links to settings, etc.)
└── widgets/
    ├── full-view-image.dart   # Full-screen image view
    ├── album_grid.dart        # Grid of album thumbnails
```

---

## UserProfileScreen (`user-profile.dart`)

**Role:** Show current user profile: avatar, name, bio, albums grid, “map uploads” (from UserProfileController), and a drawer for settings/visited locations.

**State (in State class):**
- `profileController` – ProfileController() (instantiated, not Get.find; consider Get.put if shared).
- `userProfileController` – Get.put(UserProfileController())

**Lifecycle:**
- **initState()** – profileController.getProfile(); userProfileController.getMapUploads().

**UI:**
- AppBar with menu (opens settings-drawer).
- Profile header (photo, name, bio from profileController.profile).
- **Album** grid – Album model (id, title, date, image, photographer); AlbumGrid widget. Data may come from profile or a separate albums API.
- Section for “map uploads” (userProfileController).
- Share (share_plus).
- Drawer: SettingsDrawer – links to visited_locations_screen, settings, etc.

**Dependencies:** ProfileController, UserProfileController (settings/profile/controller), album_grid, settings-drawer, visited_locations_screen, Utils (routes, encryption, color_consts, icons), GoRouter, share_plus.

---

## New user profile (`new-user-profile.dart/screen.dart`)

Alternate profile screen implementation (e.g. different layout or for “view other user” by id). Referenced from app_routes_list as UsersProfileScreen(id). May use UserProfileController or a dedicated controller for “other user” profile.

---

## Video player (`video-player-screen.dart`)

Full-screen video playback (e.g. from URL or file). Used when user taps a video in profile or album.

---

## Settings drawer (`settings-drawer.dart`)

Drawer content: navigation links to settings, account, visited locations, terms, privacy, feedback, invite, etc. Uses AppRoutes and GoRouter.

---

## Widgets

- **full-view-image.dart** – Full-screen image viewer (single image). Used from album or map uploads.
- **album_grid.dart** – Grid of album items (image, title, date); onTap may push full-view-image or view-images screen.

---

## Controllers (from settings)

- **ProfileController** – getProfile(), profile (ProfileModel), form fields for edit. See SCREENS-SETTINGS.md.
- **UserProfileController** – getMapUploads(), getSubmissions or similar; data for “map uploads” / “my uploads” section.

---

## Backend used

- **backend/profile.dart** – getProfile (via ProfileController).
- **backend/search.dart** or **backend/profile.dart** – getMapUploads, getMyMapUploads (via UserProfileController). See settings/profile controllers.

---

## Routes

User profile route: e.g. AppRoutes.userProfileRoute or path like user-profile. “Other user” profile: users-profile/:id (profileScreenRoute in app_routes_list). View image: viewImageScreen/:id. Video: video-player-screen if defined.
