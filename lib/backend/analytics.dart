import 'dart:convert';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:uuid/uuid.dart';

class Analytics {
  static final LocalStorage storage = LocalStorage('nyoko');
  static String? _deviceId;
  static String? _userId;
  static List<Map<String, dynamic>> _activityQueue = [];
  static bool _isInitialized = false;
  static bool _isSending = false;

  // Initialize analytics service - call this when app starts
  static Future<void> initialize() async {
    print('DEBUG: Analytics.initialize() called');
    if (_isInitialized) {
      print('DEBUG: Analytics already initialized, skipping');
      return;
    }

    try {
      print('DEBUG: Resetting analytics state');
      // Reset analytics state for new app session
      _resetAnalyticsState();

      print('DEBUG: Creating device session');
      // Always create a new device session on app start
      await _createDeviceSession();

      print('DEBUG: Checking and linking user');
      // Check if user is already logged in and link them
      await _checkAndLinkUser();

      _isInitialized = true;
      print('Analytics initialized successfully with new device session');

      print('DEBUG: Tracking app startup event');
      // Track app startup
      trackSystemEvent('app_startup', 'lifecycle', metadata: {
        'device_id': _deviceId,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error initializing analytics: $e');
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

    // Clear stored analytics data
    storage.deleteItem('analytics_device_id');
    storage.deleteItem('analytics_user_id');
    storage.deleteItem('analytics_user_linked');

    print('Analytics state reset for new app session');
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
      print('DEBUG: Creating device session with UUID');
      // Generate UUID for device session
      final uuid = const Uuid().v4();
      print('DEBUG: Generated UUID: $uuid');

      final requestBody = {
        'user_agent': 'Flutter App',
        'ip_address': '0.0.0.0', // You might want to get actual IP
        'country': 'US', // You might want to get actual location
        'city': 'Unknown',
        'device_uuid': uuid,
      };
      print('DEBUG: Sending device session request: $requestBody');

      final response = await ApiWrapper.post(
        '/analytics/device-sessions/create_session/',
        body: requestBody,
      );

      print('DEBUG: Device session response status: ${response.statusCode}');
      print('DEBUG: Device session response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        _deviceId = data['device_id'];
        _saveDeviceId(_deviceId!);
        print('Analytics: Device session created with ID: $_deviceId');
      } else {
        print(
            'ERROR: Device session creation failed with status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error creating device session: $e');
    }
  }

  // Check if user is logged in and link them to device session
  static Future<void> _checkAndLinkUser() async {
    try {
      // Check if user is already linked to avoid repeated calls
      final isUserLinked = storage.getItem('analytics_user_linked');
      if (isUserLinked == true) {
        _userId = storage.getItem('analytics_user_id');
        return;
      }

      // Check if user is logged in by looking for user_id in storage
      final userId = storage.getItem('user_id');
      if (userId != null && _deviceId != null) {
        await _linkUserToDevice(int.parse(userId));
      }
    } catch (e) {
      print('Error checking and linking user: $e');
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
        print('Analytics: User $userId linked to device session');

        // Track user linking as system event
        trackSystemEvent('user_linked', 'authentication', metadata: {
          'user_id': userId,
          'device_id': _deviceId,
          'timestamp': DateTime.now().toIso8601String(),
        });
      } else {
        print('Error linking user: ${response.body}');
      }
    } catch (e) {
      print('Error linking user: $e');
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
      print('Invalid event type: $eventType. Using user_action instead.');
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
      print('Invalid action category: $actionCategory. Using other instead.');
      actionCategory = 'other';
    }

    try {
      final activityData = {
        'device_id': _deviceId,
        'action_name': actionName,
        'event_type': eventType,
        'action_category': actionCategory,
        if (pageUrl != null) 'page_url': pageUrl,
        if (pageTitle != null) 'page_title': pageTitle,
        if (duration != null) 'duration': duration,
        if (screenResolution != null) 'screen_resolution': screenResolution,
        if (browser != null) 'browser': browser,
        if (os != null) 'os': os,
        if (metadata != null) 'metadata': metadata,
      };

      final response = await ApiWrapper.post(
        '/analytics/activity-logs/',
        body: activityData,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        print('Error logging activity: ${response.body}');
      }
    } catch (e) {
      print('Error logging activity: $e');
    }
  }

  // Phase 2B: Queue Activity for Bulk Logging
  static void queueActivity({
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
  }) {
    // Validate event type
    const validEventTypes = [
      'page_view',
      'user_action',
      'system_event',
      'error',
      'performance'
    ];
    if (!validEventTypes.contains(eventType)) {
      print('Invalid event type: $eventType. Using user_action instead.');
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
      print('Invalid action category: $actionCategory. Using other instead.');
      actionCategory = 'other';
    }

    final activity = {
      'action_name': actionName,
      'event_type': eventType,
      'action_category': actionCategory,
      if (pageUrl != null) 'page_url': pageUrl,
      if (pageTitle != null) 'page_title': pageTitle,
      if (duration != null) 'duration': duration,
      if (screenResolution != null) 'screen_resolution': screenResolution,
      if (browser != null) 'browser': browser,
      if (os != null) 'os': os,
      if (metadata != null) 'metadata': metadata,
    };

    // Add to queue and send immediately
    _activityQueue.add(activity);
    print('DEBUG: Activity queued. Queue size: ${_activityQueue.length}');

    // Send immediately if not already sending
    if (!_isSending) {
      _sendActivities();
    }
  }

  // Send activities immediately (prevents concurrent requests)
  static Future<void> _sendActivities() async {
    if (_isSending) {
      print('DEBUG: Already sending activities, skipping');
      return;
    }

    if (_activityQueue.isEmpty) {
      print('DEBUG: Activity queue is empty, nothing to send');
      return;
    }

    if (_deviceId == null) {
      print('DEBUG: Device ID is null, cannot send activities');
      return;
    }

    _isSending = true;

    try {
      print(
          'DEBUG: Sending activities immediately: ${_activityQueue.length} activities');
      for (int i = 0; i < _activityQueue.length; i++) {
        print(
            'DEBUG: Log $i: eventType=${_activityQueue[i]['event_type']}, actionName=${_activityQueue[i]['action_name']}');
      }

      final response = await ApiWrapper.post(
        '/analytics/activity-logs/bulk_log/',
        body: {
          'device_id': _deviceId,
          'logs': _activityQueue,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('DEBUG: Activities sent successfully');
        _activityQueue.clear();
      } else {
        print('Error in bulk logging: ${response.body}');
      }
    } catch (e) {
      print('Error in bulk logging: $e');
    } finally {
      _isSending = false;
    }
  }

  // Phase 2B: Bulk Activity Logging (for manual flush)
  static Future<void> flushActivities() async {
    print('DEBUG: flushActivities() called');
    await _sendActivities();
  }

  // Phase 3: Link Device to User (public method for manual linking)
  static Future<void> linkUser(int userId) async {
    if (_deviceId == null) {
      await initialize();
    }

    // Check if already linked to avoid repeated calls
    final isUserLinked = storage.getItem('analytics_user_linked');
    if (isUserLinked == true) {
      print('Analytics: User already linked');
      return;
    }

    await _linkUserToDevice(userId);
  }

  // Unlink user (for logout)
  static void unlinkUser() {
    _userId = null;
    storage.deleteItem('analytics_user_id');
    storage.deleteItem('analytics_user_linked');
    print('Analytics: User unlinked');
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
    print('Analytics: Complete reset performed');
  }

  // Force flush any remaining activities (call before app closes)
  static Future<void> forceFlush() async {
    print('DEBUG: Force flushing remaining activities');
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
        print('Error creating user journey: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error creating user journey: $e');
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
        print('Error adding journey step: ${response.body}');
      }
    } catch (e) {
      print('Error adding journey step: $e');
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
      print('Error tracking page view: $e');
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
      print('Error tracking button click: $e');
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
      print('Error tracking form submit: $e');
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
      print('Error tracking custom event: $e');
    }
  }

  // Get current device ID
  static String? get deviceId => _deviceId;

  // Get current user ID
  static String? get userId => _userId;

  // The method 'forceFlush' causes a name conflict with another declaration.
  // Rename this method to resolve the duplicate definition error.
  // For example, we can use 'forceFlushActivities' as the function name:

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
      print('Error tracking system event: $e');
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
      print('Error tracking performance: $e');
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
      print('Error tracking error event: $e');
    }
  }
}
