# Post now module (`lib/screens/post-now/`)

Contact us screen under a separate “post-now” path. Shares purpose with add/screens/contact-us.dart.

---

## Folder structure

```
lib/screens/post-now/
└── screens/
    └── contact-us.dart   # Contact us form (alternate path)
```

---

## Screen

- **contact-us.dart** – Contact form (likely same as or similar to add/screens/contact-us.dart): name/email/phone/message. May use backend/common (CommonFunctinalities.contactUs(ContactUsModel)) or AddServices.getInTouch. Submit and show success/error.

---

## Backend used

- **backend/common.dart** – contactUs(ContactUsModel) if this screen uses the generic contact form.
- **backend/add-services.dart** – getInTouch if this screen uses the same “get in touch” API as add module.

---

## Routes

Path may be under post-now (e.g. /post-now or /contact-us). Check app_routes_list for exact path. Often reached from a “Contact us” or “Post now” link in the app.
