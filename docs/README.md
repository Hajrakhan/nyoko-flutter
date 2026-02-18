# Nyoko – Flutter app docs

**What this app is:** A Flutter app (mobile + web) for booking photographers in Qatar. Users can browse locations and photographers, book shoots, and chat. Photographers manage profile, packages, calendar, and earnings.

**Start here if you’re new to the project:** [**FOR-NEXT-DEVELOPER**](FOR-NEXT-DEVELOPER.md) – onboarding, architecture, folder map, conventions, and gotchas. Then use the module docs below for deep dives.

**Docs in this folder:**

| Doc | Use it when you want to… |
|-----|---------------------------|
| [**FOR-NEXT-DEVELOPER**](FOR-NEXT-DEVELOPER.md) | Onboard: architecture, stack, where things live, conventions, gotchas |
| [**GETTING-STARTED**](GETTING-STARTED.md) | Run the app, set up env, find your way around |
| [**LIB-FOLDER-GUIDE**](LIB-FOLDER-GUIDE.md) | Know where login, bookings, API, settings, etc. live in `lib/` |

**Module-wise docs** (detailed for the next person working on the project):

| Module | Doc | What’s inside |
|--------|-----|----------------|
| Auth | [AUTH-MODULE](AUTH-MODULE.md) | Login, signup, OTP, forgot/reset, AuthController, backend auth |
| Backend | [BACKEND-MODULE](BACKEND-MODULE.md) | ApiWrapper, every backend file and domain |
| Common | [COMMON-MODULE](COMMON-MODULE.md) | common.dart, RestartWidget, backend/common (contact, feedback, invite) |
| Models | [MODELS-MODULE](MODELS-MODULE.md) | lib/models and auth/models, file list and usage |
| Screens | [SCREENS-MODULE](SCREENS-MODULE.md) | settings, notifications, map, location, itineraries, explore, etc. |

**Screens folder – separate doc per module** (under `docs/screens/`):

| Screen module | Doc |
|---------------|-----|
| Settings | [SCREENS-SETTINGS](screens/SCREENS-SETTINGS.md) |
| Notifications | [SCREENS-NOTIFICATIONS](screens/SCREENS-NOTIFICATIONS.md) |
| Saved locations | [SCREENS-SAVED-LOCATIONS](screens/SCREENS-SAVED-LOCATIONS.md) |
| Map screens | [SCREENS-MAP-SCREENS](screens/SCREENS-MAP-SCREENS.md) |
| Location | [SCREENS-LOCATION](screens/SCREENS-LOCATION.md) |
| Itinaries | [SCREENS-ITINARIES](screens/SCREENS-ITINARIES.md) |
| Happening now | [SCREENS-HAPPENING-NOW](screens/SCREENS-HAPPENING-NOW.md) |
| Explore | [SCREENS-EXPLORE](screens/SCREENS-EXPLORE.md) |
| User profile | [SCREENS-USER-PROFILE](screens/SCREENS-USER-PROFILE.md) |
| View images | [SCREENS-VIEW-IMAGES](screens/SCREENS-VIEW-IMAGES.md) |
| Add | [SCREENS-ADD](screens/SCREENS-ADD.md) |
| Post now | [SCREENS-POST-NOW](screens/SCREENS-POST-NOW.md) |
| Common widgets | [SCREENS-COMMON-WIDGETS](screens/SCREENS-COMMON-WIDGETS.md) |

**Tech:** Flutter, GetX + Provider, go_router, HTTP via `ApiWrapper`, LocalStorage key `nyoko`, Firebase (push, analytics). API base URL and version live in `lib/Utils/consts/env_file.dart`. Use ScreenUtil for layout (see `.cursor/rules`).

**Start here:** New to the project → [FOR-NEXT-DEVELOPER](FOR-NEXT-DEVELOPER.md). Then [GETTING-STARTED](GETTING-STARTED.md) to run the app and [LIB-FOLDER-GUIDE](LIB-FOLDER-GUIDE.md) to find code. Use the module docs (Auth, Backend, Common, Models, Screens) for detailed, method-level understanding.
