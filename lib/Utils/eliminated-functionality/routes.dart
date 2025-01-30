// uploadPhotosScreen(_shellNavigatorKey) => GoRoute(
//         parentNavigatorKey: _shellNavigatorKey,
//         path: '${AppRoutes.uploadPhotosScreen}/:bookingId/:bookingStatus',
//         redirect: (context, state) => redirect(context),
//         builder: (_, __) {
//           Map map = __.pathParameters as Map;
//           return UploadManagerScreen(
//               bookingStatus: decodeBookingId(map['bookingStatus']),
//               bookingId: int.parse(decodeBookingId(map['bookingId'])));
//         },
//       );


//  viewPhotosScreen(_shellNavigatorKey) => GoRoute(
//       path: '${AppRoutes.viewPhotosScreen}/:id',
//       redirect: (context, state) => redirect(context),
//       builder: (_, __) {
//         int bookingId = int.parse(decodeBookingId(__.pathParameters['id']!));
//         return ViewPhotosScreen(
//           bookingId: bookingId,
//         );
//       });