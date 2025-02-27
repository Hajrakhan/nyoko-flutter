@JS()
library facebook_pixel;

import 'dart:js_interop';

@JS('window')
external JSObject get window;

@JS('fbq')
external void fbq(String type, String eventName, [JSObject? parameters]);

/// Converts a Dart Map to JSObject for Facebook Pixel parameters
JSObject? _convertToJSObject(Map<String, dynamic>? params) {
  if (params == null) return null;
  return params.jsify() as JSObject;
}

//page view
void pageView([Map<String, dynamic>? parameters]) {
  fbq('track', 'PageView', _convertToJSObject(parameters));
}

//signup
void completeRegistrationEventFacebookPixel(
    [Map<String, dynamic>? parameters]) {
  fbq('track', 'CompleteRegistration', _convertToJSObject(parameters));
}

//add to cart
void addToCart([Map<String, dynamic>? parameters]) {
  fbq('track', 'AddToCart', _convertToJSObject(parameters));
}

//purchase
void purchase([Map<String, dynamic>? parameters]) {
  fbq('track', 'Purchase', _convertToJSObject(parameters));
}

//lead
void lead([Map<String, dynamic>? parameters]) {
  fbq('track', 'Lead', _convertToJSObject(parameters));
}
