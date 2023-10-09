class CommonFunctions {
  static String formatTime(int? hour, int? minute) {
    // Pad the hour and minute with leading zeros if necessary
    // String formattedHour = hour! < 10 ? '0$hour' : hour.toString();
    String formattedMinute = minute! < 10 ? '0$minute' : minute.toString();

    // Combine the formatted hour and minute into a time string
    String formattedTime = '$hour:$formattedMinute';

    return formattedTime;
  }
}
