import 'dart:io';

class CommonFunctions {
  static String formatTime(int? hour, int? minute) {
    // Pad the hour and minute with leading zeros if necessary
    // String formattedHour = hour! < 10 ? '0$hour' : hour.toString();
    String formattedMinute = minute! < 10 ? '0$minute' : minute.toString();
    String formattedHour = hour! < 10 ? '0$hour' : hour.toString();

    // Combine the formatted hour and minute into a time string
    String formattedTime = '$formattedHour:$formattedMinute';

    return formattedTime;
  }

  static String formatPrice(String input) {
    final match = RegExp(r'([A-Za-z]+)([\d.]+)').firstMatch(input);

    if (match != null) {
      final currency = match.group(1);
      final amount = (match.group(2));
      return '$currency $amount';
    }

    return input; // Return the original string if no match is found
  }

  void main() {
    print(formatPrice('INR9.98')); // Output: INR 9.98
  }

  static bool compareDateOnly(DateTime start, DateTime end) {
    return start.year == end.year &&
        start.month == end.month &&
        start.day == end.day;
  }
}

Future<bool> isFilePath(String path) async {
  final file = File(path);
  return await file.exists();
}

bool isAppLink(String url) {
  return url.startsWith('https://api.nyoko.com');
}
