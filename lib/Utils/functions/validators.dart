import 'package:nyoko/Utils/text_consts/message_texts.dart';

class Validators {
  static String? validateEmail(String? value) {
    if (value!.isEmpty || value == '') {
      return MessageText.emptyEmailField;
    }
    // Check if the entered email is valid using a regular expression
    if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$').hasMatch(value)) {
      return MessageText.invalidEmail;
    }

    return null;
  }

  static String? validateFirstName(String? value) {
    if (value!.isEmpty || value == '') {
      return 'Please add your first name.';
    }
    return null;
  }

  static String? validateLastName(String? value) {
    if (value!.isEmpty) {
      return 'Please add your last name';
    }
    return null;
  }

  static String? passwordValidation(String? value) {
    if (value!.isEmpty || value == '') {
      return 'Please add your password';
    }
    if (value.length < 8) {
      return 'Invalid password';
    }
    return null;
  }

  static String? fullNameValidation(String? value) {
    // Remove leading and trailing spaces and print the value
    String trimmedValue = value!.trim();

    // Check if the input is empty
    if (trimmedValue.isEmpty) {
      return 'Please add your name';
    }
    //30 char limit
    if (trimmedValue.length > 40) {
      return 'Name is too long';
    }
    // Check if the input has at least two words
    if (trimmedValue.split(' ').length < 2) {
      return 'Please add your full name';
    }

    return null;
  }

  static String? usernameValidation(String? value) {
    value = value!.trim();
    RegExp usernameRegex = RegExp(r'^[a-zA-Z0-9_\,.]{8,20}$');
    if (!usernameRegex.hasMatch(value)) {
      return 'Invalid username';
    }
    return null;
  }

  static String? questionValidation(value) {
    if (value.trim().isEmpty) {
      return 'Please add your question';
    }
    return null;
  }

  static String? titleValidation(value) {
    if (value.trim().isEmpty) {
      return 'Please add a title';
    }
    return null;
  }

  static String? descriptionValidation(value) {
    if (value.trim().isEmpty) {
      return 'Please add a description';
    }
    return null;
  }

  static String? priceValidation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please add a price';
    }
    final priceRegex = RegExp(r'^[0-9]+(\.[0-9]{1,2})?$');
    if (!priceRegex.hasMatch(value)) {
      return 'Please enter a valid price (numbers only, with up to 2 decimal places)';
    }
    return null;
  }

  static String? locationValidation(value) {
    if (value.isEmpty) {
      return 'Please add a location';
    }
    return null;
  }

  static String? genderValidation(value) {
    if (value.isEmpty) {
      return 'Please add your gender';
    }
    return null;
  }

  static String? addressValidation(String value) {
    if (value.trim().isEmpty) {
      return 'Please add your home address';
    }
    return null;
  }

  static String? dobValidation(value) {
    // if (value.isEmpty) {
    //   return 'Please add your date of Birth';
    // }
    return null;
  }

  static String? phoneValidation(value) {
    if (double.tryParse(value) == null) {
      return null;
    } else if (double.tryParse(value)! <= 0) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  static String? languageValidation(value) => null;

  static String? bioValidation(value) {
    if (value.trim().isEmpty) {
      return 'Please add your bio';
    }
    return null;
  }

  static String? cameraValidation(value) {
    // if (value.isEmpty) {
    //   return 'Please Add your camera';
    // }
    return null;
  }

  static String? detailValidation(value) {
    if (value.isEmpty) {
      return 'Please add your details';
    }
    return null;
  }

  static String? attachALinkValidation(value) {
    if (value.isEmpty) {
      return 'Please attach a link to photos';
    } else if (!Uri.parse(value).isAbsolute) {
      return 'Please attach a valid link';
    }

    return null;
  }

  static String? messageValidation(value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please add a message';
    }
    return null;
  }

  static String? reviewValidation(value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please add your review';
    }
    return null;
  }
}
