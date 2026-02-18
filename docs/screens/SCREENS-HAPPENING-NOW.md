# Happening now module (`lib/screens/happening_now/`)

Events and blogs: list events (with filters and near me), list blogs with pagination, and blog detail screen.

---

## Folder structure

```
lib/screens/happening_now/
├── controller/
│   ├── events_controller.dart
│   └── blogs_controller.dart
├── happening_now.dart
├── tabs/
│   ├── events_tab.dart
│   └── blog_tabs.dart
└── screens/
    └── blog_detail_screen.dart
```

---

## EventsController

**State:** events (RxList), isLoading, error, totalCount; selectedLocationId, searchQuery, upcomingOnly, useNearMe; _userPosition.

**Methods:** fetchEvents() – getEvents or getEventsNearMe from EventsService; setFilters; getUserLocation (Geolocator); loadMore if supported.

**Dependencies:** backend/events (EventsService), models/event, geolocator.

---

## BlogsController

**State:** blogs (RxList), isLoading, error, totalCount, hasMore; currentPage, pageSize 20, searchQuery.

**Methods:** fetchBlogs({refresh}); loadMore(); setSearchQuery. Uses _blogsService.getBlogs(page, pageSize, search).

**Dependencies:** backend/blogs (BlogsService), models/blog.

---

## Screens

- happening_now.dart – Tabs: Events (events_tab), Blogs (blog_tabs).
- events_tab.dart – Events list and filters.
- blog_tabs.dart – Blogs list, loadMore; tap to blog_detail_screen.
- blog_detail_screen.dart – Single blog post.

**Backend:** events.dart (getEvents, getEventsNearMe), blogs.dart (getBlogs).

**Routes:** Under home/feed; blog detail :id or :slug.
