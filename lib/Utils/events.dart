import 'package:device_calendar/device_calendar.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> addEventToCalendar(
  String title,
  String description,
  DateTime startTime,
  DateTime endTime,
) async {
  final DeviceCalendarPlugin deviceCalendarPlugin = DeviceCalendarPlugin();
  bool isPermissionGranted = await Permission.calendar.isGranted;
  if (!isPermissionGranted) {
    var permissionStatus = await Permission.calendar.request();
    if (!permissionStatus.isGranted && !permissionStatus.isRestricted) {
      return;
    }
  }
  // Retrieve the list of available calendars on the device
  final calendars = await deviceCalendarPlugin.retrieveCalendars();
  //if there is no permission to access calendar then ask for permission
  if (calendars.data?.first.id == null) {
    await deviceCalendarPlugin.requestPermissions();
  }
  // Assume we are using the first calendar in the list
  final calendar = calendars.data?.first ?? Calendar();
  //convert to local time
  TZDateTime localStartTime = TZDateTime(local, startTime.year, startTime.month,
      startTime.day, startTime.hour, startTime.minute, startTime.second);
  TZDateTime localendTime = TZDateTime(local, endTime.year, endTime.month,
      endTime.day, endTime.hour, endTime.minute, endTime.second);
  endTime = endTime.toLocal();
  // Create a new event
  final newEvent = Event(
    calendar.id,
    title: title,
    description: description,
    start: localStartTime,
    end: localendTime,
  );

  // Add the event to the calendar
  final result = await deviceCalendarPlugin.createOrUpdateEvent(newEvent);

  if (result!.isSuccess && result.data != null) {
    // Event added successfully
    print('Event added to calendar: ${result.data!}');
  } else {
    // Handle the error
    print('Error adding event: ${result.errors.first.errorMessage}');
  }
}
