# Bookings – full doc

Full booking flow: list bookings (photoshoots), view detail, create booking, revise, proposals, calendar, dispute, photovault (deliverables). Three main controllers: PhotoshootController (list), BookingDetailController (detail), CreateBookingController (create/revise). Backend in Bookings class (bookings.dart). Models in view-bookings/models/bookings.dart.

---

## Where things live

- **bookings/view-bookings/** – controller (booking_controller.dart → PhotoshootController), models (bookings.dart BookingModel), screens (bookings-screen, bookings_screen-app, bookings-screen-web, booking-history), widgets (bookings_list, request_card, request_card_web, loading_card, not_found).
- **bookings/booking-detail/** – controller (booking-detail-controller.dart), screens (booking-detail-screen ViewBookingDetailScreen, booking-detail-app, booking-detail-web), widgets (booking-detail-widgets, common-widgets, buttons, action_widgets).
- **bookings/create-booking/** – controller (create-booking-controller.dart), screens (create-booking-screen, create-booking-widgets, revise-booking), widgets (CreateReusedWidget, create-reused-web-widgets, timerangepick, select-location-screen, search_location_filed, location-view-screen).
- **bookings/proposal/** – view-proposal (ViewProposalScreen), create-proposal (CreateProposal).
- **bookings/calender/** – calander.dart (CalenderScreen).
- **bookings/dispute/** – dispute-controller (DisputeController), dispute-screen (Dispute), dispute-widgets.
- **bookings/photovault/** – screens (external-linkk-screen ExternalLinkScreen).

---

## PhotoshootController (view-bookings)

**State:** bookings (RxList BookingModel), pendingBookings, pastBookings, cancelledBookings, discardedBookings, isLoading, selectedIndex. pendingBookingStatus = [Pending, Confirmed, Delivered]. pastBookingStatus = [Accepted, Completed]. cancelledBookingStatus = [Cancelled, Expired, Rejected, Withdrawn, Refunded].

**getBookingsBe()** – Bookings().getBookings() → bookings. Then getPendingBookingsAndSet(), getCancelledBookingsAndSet(), getPastBookingsAndSet(). Each filters by status and sorts by id desc.

**getPendingBookingsAndSet / getPastBookingsAndSet / getCancelledBookingsAndSet()** – Filter bookings by status list, sort b.id compareTo a.id, refresh.

**setDiscardedBookings(bookingId)** – If bookingId not null: Bookings().getBookingById(bookingId) → model, add to discardedBookings. If model.revisedForm not null recurse setDiscardedBookings(revisedForm). Used for revision chain in UI.

Deleted on logout.

---

## BookingDetailController

**State:** selectedBooking (Rx BookingModel?), proposal (Rx ProposalModel), isLoading, ratingSelected, reviewController (TextEditingController), isError, error, yourScrollController. userActionStatuses / photographerActionStatuses (lists of status names). isLinkLoading, folderName (DeliverableModel?), linkController (deliverable link), formKey.

**setSelectedBooking(booking)** – reset(), selectedBooking = booking. If status in [Delivered, Completed, Confirmed] getDeliverables(booking.id).

**getDeliverables(id)** – isLinkLoading true. PhotovaultBackend.getFolder(bookingId) → folderName. If externalLink set linkController.text. isLinkLoading false.

**isPhotographer()** – getMyId == selectedBooking.photographer.id.

**reset()** – Clear folderName, link, review, isError, error, ratingSelected.

**bookingStatus** – getter selectedBooking.value.bookingStatus.name.

**onRatingUpdate(rating)** – ratingSelected = int from rating. **onRatingReply(reviewId)** – reply to review (Raiting backend). Accept/decline/confirm/deliver/complete/cancel: call Bookings backend (update status). Submit review: Raiting. Open dispute: navigate to DisputeScreen. Uses common.dart dateTimeConverterWhole, dateConverter; parse_error, validation_errors, loading_message, message_texts.

---

## CreateBookingController

**State:** photographer id, selected package, date, time range, location (search/select). Form validation. **bookPackage** – Bookings().bookPackage(booking). **revisePackage** – Bookings().revisePackage(booking map). Locations backend for location. Validators, parse_error. Used by CreateBookingScreen and ReviseBookingScreen.

---

## DisputeController

**State and methods** for dispute form. Bookings.startaDispute(id, reason), Bookings.getDisputeDetails(bookingId). Dispute screen shows form and list.

---

## Screens

**PhotoshootScreen** – Bookings list. Put PhotoshootController. Tabs or filter: pending, past, cancelled. bookings_list, request_card / request_card_web, loading_card, not_found (NoPhotoshoot). Navigate to ViewBookingDetailScreen(bookingId). booking-history same list for past. Route photoshoots (shell child).

**ViewBookingDetailScreen** – Stateful, takes bookingId. Put BookingDetailController, setSelectedBooking(booking). Picks BookingDetailApp or BookingDetailWeb. Shows detail, actions (accept/decline/confirm/deliver/complete/cancel), deliverable link (if status delivered/completed), review form. Route photoshoot-details/:id (id encoded). History variant: photoshoot-detail-hisory/:history-id (delete BookingDetailController then same screen).

**CreateBookingScreen** – Stateful. Takes photographer id and optional packageDetailId (from route). CreateBookingController: date, time (timerangepick), location (select-location-screen, search_location_filed, location-view-screen). Submit bookPackage or revise. Route create-booking-screen/:photographerid, optional :packageDetailId. Redirect: if own profile redirect to profile; if not logged in redirectAfterLogin and go login.

**ReviseBookingScreen** – Same form pre-filled from booking. revisePackage.

**ViewProposalScreen** – View one proposal. CreateProposal – form to create. Routes viewProposal, createProposal (standalone or under dashboard).

**CalenderScreen** – Calendar (table_calendar or similar). Photographer’s bookings by date. Nested: photoshoot detail, send message. Route calender under dashboard.

**Dispute** – Dispute form. DisputeController. **ExternalLinkScreen** – Photovault external link (deliverables). **BookingHistory** – Past bookings list.

---

## Backend (summary)

Bookings: getBookings, getBookingById, sendProposal, bookPackage, revisePackage (PUT), status update (PUT update/status/), startaDispute, getDisputeDetails, getFilteredCatagories, getMyPackages, getPackageById, booking item CRUD, getBookingAvailability, external link (POST files/external-link). PhotovaultBackend: getFolder(bookingId). Raiting: create review, reply. See BACKEND.md.

---

## Routes

photoshoots shell → PhotoshootScreen. Child: photoshoot-details/:id (ViewBookingDetailScreen), login. Detail children: photographer profile, bookings history, feedback, photoshoot-detail-hisory. bookingsHistory → BookingHistory. create-booking-screen/:photographerid under photographer profile. Revise from detail. viewProposal, createProposal. calenderScreen under dashboard. All use decodeBookingId for id in path.
