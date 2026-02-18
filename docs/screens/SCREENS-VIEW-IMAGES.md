# View images module (`lib/screens/view-images/`)

Full-screen image viewer. Minimal module: one screen that displays a single image (e.g. by id or URL passed via route).

---

## Folder structure

```
lib/screens/view-images/
└── screen.dart   # ViewImagesScreen (or similar name)
```

---

## Screen (`screen.dart`)

**Role:** Display one image in full screen (and optionally zoom, swipe to close). Typically receives image id or URL via route (e.g. viewImageScreen/:id). May load image from API or asset/network URL.

**Dependencies:** Route args (GoRouter extra or path params), image widget (Image.network / CachedNetworkImage), gesture detector for close/zoom.

---

## Routes

Path: AppRoutes.viewImageScreen with :id (e.g. /view-images/:id). Built in app_route_list (viewImagesScreen). Used from album grid, location photos, or deliverables.
