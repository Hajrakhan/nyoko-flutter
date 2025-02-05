import 'dart:convert';

String encodeBookingId(String bookingId) {
  var bytes = utf8.encode(bookingId);
  return base64Url.encode(bytes);
}

String decodeBookingId(String encodedBookingId) {
  var bytes = base64Url.decode(encodedBookingId);
  return utf8.decode(bytes);
}
