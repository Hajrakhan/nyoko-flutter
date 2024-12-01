import 'dart:convert';

// Function to encode the bookingId to Base64
String encodeBookingId(String bookingId) {
  var bytes = utf8.encode(bookingId); // Convert to bytes
  return base64Url.encode(bytes); // Base64 encoding (URL-safe)
}

// Function to decode the Base64 encoded bookingId
String decodeBookingId(String encodedBookingId) {
  var bytes = base64Url.decode(encodedBookingId);
  return utf8.decode(bytes); // Decode bytes back to string
}
