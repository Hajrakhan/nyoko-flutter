import 'dart:convert';
import 'dart:io';
import 'package:localstorage/localstorage.dart';
import 'package:qap/Utils/functions/api.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart'; // For debugPrint and kIsWeb

class Analytics {
  static final LocalStorage storage = LocalStorage('nyoko');
  static String? _deviceId;
  static String? _userId;
  static List<Map<String, dynamic>> _activityQueue = [];
  static bool _isInitialized = false;
  static bool _isSending = false;

  // Initialize analytics service - call this when app starts
  static Future<void> initialize() async {
    debugPrint('Analytics: initialize() called');
    if (_isInitialized) {
      debugPrint('Analytics already initialized, skipping');
      return;
    }

    try {
      _resetAnalyticsState();
      await _createDeviceSession();
      await _checkAndLinkUser();

      _isInitialized = true;

      // Track app startup
      trackSystemEvent('app_startup', 'lifecycle', metadata: {
        'device_id': _deviceId,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error initializing analytics: $e');
      // Don't block app startup if analytics fails
      _isInitialized = true;
    }
  }

  // Reset analytics state for new app session
  static void _resetAnalyticsState() {
    _deviceId = null;
    _userId = null;
    _activityQueue.clear();
    _isInitialized = false;

    storage.deleteItem('analytics_device_id');
    storage.deleteItem('analytics_user_id');
    storage.deleteItem('analytics_user_linked');
  }

  // Load device ID from local storage
  static Future<void> _loadDeviceId() async {
    _deviceId = storage.getItem('analytics_device_id');
  }

  // Save device ID to local storage
  static Future<void> _saveDeviceId(String deviceId) async {
    storage.setItem('analytics_device_id', deviceId);
  }

  // Phase 1: Create Device Session with UUID
  static Future<void> _createDeviceSession() async {
    try {
      final uuid = const Uuid().v4();

      final requestBody = {
        'user_agent': Platform.isAndroid ? 'Android' : 'iOS',
        'ip_address': '0.0.0.0',
        'country': 'US',
        'city': 'Unknown',
        'device_uuid': uuid,
      };

      final response = await ApiWrapper.post(
        '/analytics/device-sessions/create_session/',
        body: requestBody,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        _deviceId = data['device_id'];
        _saveDeviceId(_deviceId!);
        debugPrint('Analytics: Device session created with ID: $_deviceId');
      } else {
        debugPrint(
            'Device session creation failed, status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error creating device session: $e');
    }
  }

  // Check if user is logged in and link them to device session
  static Future<void> _checkAndLinkUser() async {
    try {
      final isUserLinked = storage.getItem('analytics_user_linked');
      if (isUserLinked == true) {
        _userId = storage.getItem('analytics_user_id');
        return;
      }

      final userId = storage.getItem('user_id');
      if (userId != null && _deviceId != null) {
        await _linkUserToDevice(int.parse(userId));
      }
    } catch (e) {
      debugPrint('Error checking and linking user: $e');
    }
  }

  // Link user to device session (internal method)
  static Future<void> _linkUserToDevice(int userId) async {
    try {
      final response = await ApiWrapper.post(
        '/analytics/device-sessions/$_deviceId/link_user/',
        body: {'user_id': userId},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _userId = userId.toString();
        storage.setItem('analytics_user_id', _userId!);
        storage.setItem('analytics_user_linked', true);

        trackSystemEvent('user_linked', 'authentication', metadata: {
          'user_id': userId,
          'device_id': _deviceId,
          'timestamp': DateTime.now().toIso8601String(),
        });
      } else {
        debugPrint('Error linking user: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error linking user: $e');
    }
  }

  // Helper function to validate and format URL (must be valid URL format)
  static String? _validateUrl(String? url) {
    if (url == null || url.isEmpty) return null;

    final trimmedUrl = url.trim();
    if (trimmedUrl.isEmpty) return null;

    // Only accept valid URLs (must start with http:// or https://)
    if (trimmedUrl.startsWith('http://') || trimmedUrl.startsWith('https://')) {
      return trimmedUrl;
    }

    // For mobile route paths like "/home", omit pageUrl to avoid validation errors
    return null;
  }

  // Comprehensive validation and sanitization of a single activity
  // Returns null if activity is invalid and should be skipped
  static Map<String, dynamic>? _validateAndFormatActivity({
    required String actionName,
    required String eventType,
    required String actionCategory,
    String? pageUrl,
    String? pageTitle,
    String? actionDescription,
    double? duration,
    String? screenResolution,
    String? browser,
    String? os,
    Map<String, dynamic>? metadata,
  }) {
    try {
      // Validate and format event_type (required)
      const validEventTypes = [
        'page_view',
        'user_action',
        'system_event',
        'error',
        'performance'
      ];
      final validatedEventType =
          validEventTypes.contains(eventType) ? eventType : 'user_action';

      // Validate and format action_category (optional, defaults to "other")
      const validActionCategories = [
        'navigation',
        'authentication',
        'booking',
        'payment',
        'profile',
        'search',
        'chat',
        'review',
        'file_upload',
        'other'
      ];
      final validatedActionCategory =
          validActionCategories.contains(actionCategory)
              ? actionCategory
              : 'other';

      // Validate and format action_name (required, max 255 chars)
      String validatedActionName = (actionName.trim());
      if (validatedActionName.isEmpty) {
        debugPrint('Analytics: action_name is empty, skipping activity');
        return null;
      }
      if (validatedActionName.length > 255) {
        validatedActionName = validatedActionName.substring(0, 255);
        debugPrint('Analytics: action_name truncated to 255 characters');
      }

      // Validate and format page_url (optional, must be valid URL or null)
      final validatedPageUrl = _validateUrl(pageUrl);

      // Validate and format page_title (optional, max 255 chars)
      String? validatedPageTitle;
      if (pageTitle != null && pageTitle.trim().isNotEmpty) {
        validatedPageTitle = pageTitle.trim();
        if (validatedPageTitle.length > 255) {
          validatedPageTitle = validatedPageTitle.substring(0, 255);
          debugPrint('Analytics: page_title truncated to 255 characters');
        }
      }

      // Validate and format action_description (optional)
      String? validatedActionDescription;
      if (actionDescription != null && actionDescription.trim().isNotEmpty) {
        validatedActionDescription = actionDescription.trim();
      }

      // Validate duration (optional, must be non-negative)
      double? validatedDuration;
      if (duration != null && duration >= 0) {
        validatedDuration = duration;
      } else if (duration != null && duration < 0) {
        debugPrint('Analytics: duration is negative, omitting');
      }

      // Validate and format screen_resolution (optional, max 50 chars)
      String? validatedScreenResolution;
      if (screenResolution != null && screenResolution.trim().isNotEmpty) {
        validatedScreenResolution = screenResolution.trim();
        if (validatedScreenResolution.length > 50) {
          validatedScreenResolution =
              validatedScreenResolution.substring(0, 50);
          debugPrint('Analytics: screen_resolution truncated to 50 characters');
        }
      }

      // Validate and format browser (optional, max 100 chars)
      String? validatedBrowser;
      if (browser != null && browser.trim().isNotEmpty) {
        validatedBrowser = browser.trim();
        if (validatedBrowser.length > 100) {
          validatedBrowser = validatedBrowser.substring(0, 100);
          debugPrint('Analytics: browser truncated to 100 characters');
        }
      }

      // Validate and format os (optional, max 100 chars)
      String? validatedOs;
      if (os != null && os.trim().isNotEmpty) {
        validatedOs = os.trim();
        if (validatedOs.length > 100) {
          validatedOs = validatedOs.substring(0, 100);
          debugPrint('Analytics: os truncated to 100 characters');
        }
      }

      // Validate metadata (optional, must be JSON-serializable)
      Map<String, dynamic>? validatedMetadata;
      if (metadata != null) {
        try {
          // Test if metadata is JSON-serializable
          jsonEncode(metadata);
          validatedMetadata = metadata;
        } catch (e) {
          debugPrint(
              'Analytics: metadata is not JSON-serializable, omitting: $e');
          validatedMetadata = null;
        }
      }

      // Build the validated activity object
      final activity = <String, dynamic>{
        'action_name': validatedActionName,
        'event_type': validatedEventType,
        'action_category': validatedActionCategory,
      };

      // Add optional fields only if they have values
      if (validatedPageUrl != null) {
        activity['page_url'] = validatedPageUrl;
      }
      if (validatedPageTitle != null) {
        activity['page_title'] = validatedPageTitle;
      }
      if (validatedActionDescription != null) {
        activity['action_description'] = validatedActionDescription;
      }
      if (validatedDuration != null) {
        activity['duration'] = validatedDuration;
      }
      if (validatedScreenResolution != null) {
        activity['screen_resolution'] = validatedScreenResolution;
      }
      if (validatedBrowser != null) {
        activity['browser'] = validatedBrowser;
      }
      if (validatedOs != null) {
        activity['os'] = validatedOs;
      }
      if (validatedMetadata != null && validatedMetadata.isNotEmpty) {
        activity['metadata'] = validatedMetadata;
      }

      return activity;
    } catch (e) {
      debugPrint('Analytics: Error validating activity: $e');
      return null; // Skip invalid activity
    }
  }

  // Phase 2A: Single Activity Logging
  static Future<void> logActivity({
    required String actionName,
    required String eventType,
    required String actionCategory,
    String? pageUrl,
    String? pageTitle,
    double? duration,
    String? screenResolution,
    String? browser,
    String? os,
    Map<String, dynamic>? metadata,
  }) async {
    if (_deviceId == null) {
      await initialize();
    }

    // Validate event type
    const validEventTypes = [
      'page_view',
      'user_action',
      'system_event',
      'error',
      'performance'
    ];
    if (!validEventTypes.contains(eventType)) {
      debugPrint('Invalid event type: $eventType. Using user_action instead.');
      eventType = 'user_action';
    }

    // Validate action category
    const validActionCategories = [
      'navigation',
      'authentication',
      'booking',
      'payment',
      'profile',
      'search',
      'chat',
      'review',
      'file_upload',
      'other'
    ];
    if (!validActionCategories.contains(actionCategory)) {
      debugPrint(
          'Invalid action category: $actionCategory. Using other instead.');
      actionCategory = 'other';
    }

    try {
      // Validate and format the activity
      final validatedActivity = _validateAndFormatActivity(
        actionName: actionName,
        eventType: eventType,
        actionCategory: actionCategory,
        pageUrl: pageUrl,
        pageTitle: pageTitle,
        duration: duration,
        screenResolution: screenResolution,
        browser: browser,
        os: os,
        metadata: metadata,
      );

      if (validatedActivity == null) {
        debugPrint('Analytics: Activity validation failed, skipping');
        return;
      }

      final activityData = {
        'device_id': _deviceId,
        ...validatedActivity,
      };

      final response = await ApiWrapper.post(
        '/analytics/activity-logs/',
        body: activityData,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        debugPrint('Analytics: Error logging activity: ${response.body}');
      }
    } catch (e) {
      debugPrint('Analytics: Error logging activity: $e');
    }
  }

  // Phase 2B: Queue Activity for Bulk Logging
  static void queueActivity({
    required String actionName,
    required String eventType,
    required String actionCategory,
    String? pageUrl,
    String? pageTitle,
    String? actionDescription,
    double? duration,
    String? screenResolution,
    String? browser,
    String? os,
    Map<String, dynamic>? metadata,
  }) {
    // Initialize if deviceId is null (fire and forget, but still queue the activity)
    if (_deviceId == null && !_isInitialized) {
      initialize();
    }

    // Validate and format the activity before queuing
    final validatedActivity = _validateAndFormatActivity(
      actionName: actionName,
      eventType: eventType,
      actionCategory: actionCategory,
      pageUrl: pageUrl,
      pageTitle: pageTitle,
      actionDescription: actionDescription,
      duration: duration,
      screenResolution: screenResolution,
      browser: browser,
      os: os,
      metadata: metadata,
    );

    // Skip invalid activities (fail-safe: don't queue invalid data)
    if (validatedActivity == null) {
      debugPrint('Analytics: Activity validation failed, not queuing');
      return;
    }

    // Add validated activity to queue
    _activityQueue.add(validatedActivity);
    debugPrint(
        'Analytics: Activity queued. Queue size: ${_activityQueue.length}');

    // Send immediately if queue reaches 2 items
    if (_activityQueue.length >= 2 && !_isSending) {
      _sendActivities();
    }
  }

  // Send activities immediately (prevents concurrent requests)
  // Fail-safe: validates each activity and filters invalid ones before sending
  static Future<void> _sendActivities() async {
    if (_isSending) {
      debugPrint('Analytics: Already sending activities, skipping');
      return;
    }

    if (_activityQueue.isEmpty) {
      debugPrint('Analytics: Activity queue is empty, nothing to send');
      return;
    }

    if (_deviceId == null) {
      debugPrint('Analytics: Device ID is null, cannot send activities');
      // Try to initialize if device ID is missing
      await initialize();
      if (_deviceId == null) {
        debugPrint('Analytics: Still no device ID after initialization');
        return;
      }
    }

    _isSending = true;

    try {
      // Take up to 2 activities from the queue
      final activitiesFromQueue = _activityQueue.take(2).toList();
      _activityQueue.removeRange(0, activitiesFromQueue.length);

      // Fail-safe: Re-validate each activity before sending (double-check)
      final validActivities = <Map<String, dynamic>>[];
      final invalidIndices = <int>[];

      for (int i = 0; i < activitiesFromQueue.length; i++) {
        final activity = activitiesFromQueue[i];
        try {
          // Validate required fields
          if (activity['action_name'] == null ||
              activity['action_name'].toString().trim().isEmpty) {
            debugPrint('Analytics: Activity $i missing action_name, skipping');
            invalidIndices.add(i);
            continue;
          }

          if (activity['event_type'] == null) {
            debugPrint('Analytics: Activity $i missing event_type, skipping');
            invalidIndices.add(i);
            continue;
          }

          if (activity['action_category'] == null) {
            debugPrint(
                'Analytics: Activity $i missing action_category, skipping');
            invalidIndices.add(i);
            continue;
          }

          // Validate JSON serializability
          jsonEncode(activity);

          // Activity is valid
          validActivities.add(activity);
        } catch (e) {
          debugPrint('Analytics: Activity $i validation failed: $e, skipping');
          invalidIndices.add(i);
        }
      }

      if (validActivities.isEmpty) {
        debugPrint('Analytics: No valid activities to send after validation');
        _isSending = false;
        // If there are more activities in queue, try sending them
        if (_activityQueue.isNotEmpty) {
          _sendActivities();
        }
        return;
      }

      debugPrint(
          'Analytics: Sending ${validActivities.length} valid activities (${invalidIndices.length} invalid skipped, queue remaining: ${_activityQueue.length})');

      try {
        final response = await ApiWrapper.post(
          '/analytics/activity-logs/bulk_log/',
          body: {
            'device_id': _deviceId,
            'logs': validActivities,
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          debugPrint(
              'Analytics: ${validActivities.length} activities sent successfully');

          // If there are more activities in queue, send them
          if (_activityQueue.isNotEmpty) {
            _isSending = false;
            _sendActivities(); // Recursively send remaining activities
          }
        } else {
          debugPrint('Analytics: Error in bulk logging: ${response.body}');
          // Fail-safe: Only put back valid activities (invalid ones are lost)
          _activityQueue.insertAll(0, validActivities);
        }
      } catch (apiError) {
        debugPrint('Analytics: API error in bulk logging: $apiError');
        // Fail-safe: Only put back valid activities
        _activityQueue.insertAll(0, validActivities);
      }
    } catch (e) {
      debugPrint('Analytics: Error in bulk logging: $e');
    } finally {
      _isSending = false;
    }
  }

  // Phase 2B: Bulk Activity Logging (for manual flush)
  static Future<void> flushActivities() async {
    await _sendActivities();
  }

  // Phase 3: Link Device to User (public method for manual linking)
  static Future<void> linkUser(int userId) async {
    if (_deviceId == null) {
      await initialize();
    }

    final isUserLinked = storage.getItem('analytics_user_linked');
    if (isUserLinked == true) {
      debugPrint('Analytics: User already linked');
      return;
    }

    await _linkUserToDevice(userId);
  }

  // Unlink user (for logout)
  static void unlinkUser() {
    _userId = null;
    storage.deleteItem('analytics_user_id');
    storage.deleteItem('analytics_user_linked');
  }

  // Reset analytics completely (for app restart or manual reset)
  static void resetAnalytics() {
    // Track logout as system event before reset
    if (_userId != null) {
      trackSystemEvent('user_logout', 'authentication', metadata: {
        'user_id': _userId,
        'device_id': _deviceId,
        'timestamp': DateTime.now().toIso8601String(),
      });
    }

    _resetAnalyticsState();
  }

  // Force flush any remaining activities (call before app closes)
  static Future<void> forceFlush() async {
    if (_activityQueue.isNotEmpty) {
      await _sendActivities();
    }
  }

  // Phase 4A: Create User Journey
  static Future<String?> createUserJourney({
    required String journeyName,
    required String journeyType,
  }) async {
    if (_deviceId == null) {
      await initialize();
    }

    try {
      final response = await ApiWrapper.post(
        '/analytics/user-journeys/',
        body: {
          'device_session': _deviceId,
          'journey_name': journeyName,
          'journey_type': journeyType,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['journey_id'];
      } else {
        debugPrint('Error creating user journey: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Error creating user journey: $e');
      return null;
    }
  }

  // Phase 4B: Add Journey Step
  static Future<void> addJourneyStep({
    required String journeyId,
    required String stepName,
    required DateTime timestamp,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await ApiWrapper.post(
        '/analytics/user-journeys/$journeyId/add_step/',
        body: {
          'step': {
            'step_name': stepName,
            'timestamp': timestamp.toIso8601String(),
            if (data != null) 'data': data,
          }
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        debugPrint('Error adding journey step: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error adding journey step: $e');
    }
  }

  // Convenience methods for common tracking scenarios
  static void trackPageView(String pageUrl, String pageTitle) {
    try {
      queueActivity(
        actionName: 'page_view',
        eventType: 'page_view',
        actionCategory: 'navigation',
        pageUrl: pageUrl,
        pageTitle: pageTitle,
      );
    } catch (e) {
      debugPrint('Error tracking page view: $e');
    }
  }

  static void trackButtonClick(String buttonName, String category,
      {Map<String, dynamic>? metadata}) {
    try {
      queueActivity(
        actionName: 'button_click',
        eventType: 'user_action',
        actionCategory: category,
        metadata: {
          'button_name': buttonName,
          ...?metadata,
        },
      );
    } catch (e) {
      debugPrint('Error tracking button click: $e');
    }
  }

  static void trackFormSubmit(String formName, String category,
      {Map<String, dynamic>? metadata}) {
    try {
      queueActivity(
        actionName: 'form_submit',
        eventType: 'user_action',
        actionCategory: category,
        metadata: {
          'form_name': formName,
          ...?metadata,
        },
      );
    } catch (e) {
      debugPrint('Error tracking form submit: $e');
    }
  }

  static void trackCustomEvent(String eventName, String category,
      {Map<String, dynamic>? metadata}) {
    try {
      queueActivity(
        actionName: eventName,
        eventType: 'user_action',
        actionCategory: category,
        metadata: metadata,
      );
    } catch (e) {
      debugPrint('Error tracking custom event: $e');
    }
  }

  // Get current device ID
  static String? get deviceId => _deviceId;

  // Get current user ID
  static String? get userId => _userId;

  // Force flush activities (useful for app lifecycle events)
  static Future<void> forceFlushActivities() async {
    await flushActivities();
  }

  // Track system events (for app lifecycle, performance, etc.)
  static void trackSystemEvent(String eventName, String category,
      {Map<String, dynamic>? metadata}) {
    try {
      queueActivity(
        actionName: eventName,
        eventType: 'system_event',
        actionCategory: category,
        metadata: metadata,
      );
    } catch (e) {
      debugPrint('Error tracking system event: $e');
    }
  }

  // Track performance events
  static void trackPerformance(String eventName, String category,
      {Map<String, dynamic>? metadata}) {
    try {
      queueActivity(
        actionName: eventName,
        eventType: 'performance',
        actionCategory: category,
        metadata: metadata,
      );
    } catch (e) {
      debugPrint('Error tracking performance: $e');
    }
  }

  // Track error events
  static void trackError(String eventName, String category,
      {Map<String, dynamic>? metadata}) {
    try {
      queueActivity(
        actionName: eventName,
        eventType: 'error',
        actionCategory: category,
        metadata: metadata,
      );
    } catch (e) {
      debugPrint('Error tracking error event: $e');
    }
  }
}
