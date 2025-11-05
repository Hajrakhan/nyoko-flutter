import 'package:nyoko/backend/analytics.dart';

class AnalyticsHelper {
  // Track common user actions
  static void trackButtonClick(String buttonName,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackButtonClick(buttonName, 'user_action', metadata: metadata);
  }

  static void trackFormSubmit(String formName,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackFormSubmit(formName, 'form_submission', metadata: metadata);
  }

  // Track authentication events
  static void trackLogin(String method, {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('user_login', 'authentication', metadata: {
      'login_method': method,
      ...?metadata,
    });
  }

  static void trackLogout() {
    Analytics.trackCustomEvent('user_logout', 'authentication');
  }

  static void trackSignup(String method, {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('user_signup', 'authentication', metadata: {
      'signup_method': method,
      ...?metadata,
    });
  }

  // Track booking/photographer related events
  static void trackPhotographerView(int photographerId,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('photographer_view', 'booking', metadata: {
      'photographer_id': photographerId,
      ...?metadata,
    });
  }

  static void trackBookingStart(int photographerId,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('booking_start', 'booking', metadata: {
      'photographer_id': photographerId,
      ...?metadata,
    });
  }

  static void trackBookingComplete(int bookingId,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('booking_complete', 'booking', metadata: {
      'booking_id': bookingId,
      ...?metadata,
    });
  }

  // Track photo/media related events
  static void trackPhotoUpload(String source,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('photo_upload', 'file_upload', metadata: {
      'upload_source': source,
      ...?metadata,
    });
  }

  static void trackPhotoView(int photoId, {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('photo_view', 'other', metadata: {
      'photo_id': photoId,
      ...?metadata,
    });
  }

  static void trackPhotoLike(int photoId, {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('photo_like', 'other', metadata: {
      'photo_id': photoId,
      ...?metadata,
    });
  }

  // Track search events
  static void trackSearch(String query, String category,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('search', 'search', metadata: {
      'search_query': query,
      'search_category': category,
      ...?metadata,
    });
  }

  // Track filter events
  static void trackFilter(String filterType, String filterValue,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('filter_apply', 'search', metadata: {
      'filter_type': filterType,
      'filter_value': filterValue,
      ...?metadata,
    });
  }

  // Track error events
  static void trackError(String errorType, String errorMessage,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackError('error_occurred', 'error', metadata: {
      'error_type': errorType,
      'error_message': errorMessage,
      ...?metadata,
    });
  }

  // Track feature usage
  static void trackFeatureUsage(String featureName,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('feature_usage', 'other', metadata: {
      'feature_name': featureName,
      ...?metadata,
    });
  }

  // Track time spent on page
  static void trackTimeOnPage(String pageName, int secondsSpent,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('time_on_page', 'other', metadata: {
      'page_name': pageName,
      'seconds_spent': secondsSpent,
      ...?metadata,
    });
  }

  // Track user journey steps
  static void trackJourneyStep(String journeyName, String stepName,
      {Map<String, dynamic>? metadata}) {
    Analytics.trackCustomEvent('journey_step', 'other', metadata: {
      'journey_name': journeyName,
      'step_name': stepName,
      ...?metadata,
    });
  }
}
