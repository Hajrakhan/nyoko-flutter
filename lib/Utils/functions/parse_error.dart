import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';

String parseError(dynamic e) {
  if (e is Exception) {
    String message = e.toString();

    // Remove "Exception: " prefix
    if (message.startsWith("Exception: ")) {
      message = message.replaceFirst("Exception: ", "").trim();
    }

    // Check if the message is in a list format: [error1, error2, ...]
    if (message.startsWith("[") && message.endsWith("]")) {
      // Extract the content inside the brackets and split by ", "
      List<String> errorList =
          message.substring(1, message.length - 1).split(", ");

      return errorList.first.trim(); // Return only the first error message
    }

    return message;
  }

  return "An unknown error occurred. Please try again.";
}


// String getFirstError(String jsonString) {
//   try {
//     Map<String, dynamic> decoded = jsonS.decode(jsonString);
//     if (decoded.isNotEmpty) {
//       for (var key in decoded.keys) {
//         if (decoded[key] is List && decoded[key].isNotEmpty) {
//           return decoded[key][0]; // Return the first error message
//         }
//       }
//     }
//   } catch (e) {
//     return 'Invalid JSON';
//   }
//   return 'No errors found';
// }
