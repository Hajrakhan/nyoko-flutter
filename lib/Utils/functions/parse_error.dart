String parseError(dynamic e) {
  if (e is Exception) {
    String message = e.toString();
    if (message.contains("Exception: ")) {
      return message.replaceFirst("Exception: ", "");
    }
    return message;
  }
  return "An unknown error occurred. Please try again.";
}
