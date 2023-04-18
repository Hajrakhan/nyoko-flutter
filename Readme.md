# Installation , Configuration and Customization of Project

## Requirements

* [Flutter](https://flutter.dev/docs/get-started/install)
* [Android Studio](https://developer.android.com/studio)
* [Xcode](https://developer.apple.com/xcode/)
* [VS Code](https://code.visualstudio.com/download)
* [Git](https://git-scm.com/downloads)

## Installation

* Clone the repo
* Run `flutter pub get` in terminal
* Run `flutter run` to run the app

## Configuration

   The credentials and endpoints are configured in the `.env` file. If the `.env` file is not included in the repo. You can create your own `.env` file and add the following variables:
   
   ```bash
    # .env
    APP_NAME = "Nyoko"
    APP_VERSION = "0.1"
    BASE_URL = "http://127.0.0.1:8000/api/"
    API_VERSION = "v1"
    GOOGLE_MAP_API_KEY= "AIzaSyBPeksKlYPwV5r7Xp84EifVReCnqvG6VAE"

```
## Customization

### Colors

The colors used in the app are defined in `lib/consts.dart`. You can change the colors to suit your needs.

### Icons Paths

The icons used in the app are defined in `lib/consts.dart`. You can change the icons to suit your needs.

### Project Structure

    Below is the project structure of the app:

    ├── android (Android related files)
    ├── assets (Assets used in the app)
    ├── build (Build files)
    ├── ios (iOS related files)
    ├── lib (Main folder)
    │   ├── backend (Backend related files used for API calls)
    │   ├── Common (Common files used in the app)
    │   ├── Models (Models used in the app)
    │   ├── providers (Providers used in the app)
    │   ├── screens (Screens used in the app)
    │   ├── utils (Utilities used in the app)
    │   ├── widgets (Widgets used in the app)
    │   ├── main.dart
    │   ├── consts.dart
    │   ├── common.dart (Common functions used in the app ie. convert date to string)
    ├── linux (Linux related files)
    ├── macos (MacOS related files)
    ├── test (Test files)
    ├── web (Web related files)
    ├── windows (Windows related files)
    ├── .gitignore (Git ignore file)
    ├── .metadata (Metadata file)
    ├── .packages (Packages file)
    ├── .flutter-plugins (Flutter plugins file)
    ├── .flutter-plugins-dependencies (Flutter plugins dependencies file)
    ├── .env (Environment file)
    ├── .env.example (Environment example file)

## Data Flow

Data model is defined in `lib/models` folder. The data is fetched from the backend and stored in the `lib/providers` folder. The data is then displayed in the `lib/screens` folder.

## Backend
    
The backend is built using [Django](https://www.djangoproject.com/). The backend repo can be found [here](github.com/nyoko-qa/nyoko-django).

Backed folder contains the following files:

1. All the API cals are defined in `lib/backend/`

## Common

Common folder contains the following files:

1. `lib/common.dart` contains common functions used in the app ie. convert date to string

## Models

Models folder contains the following files:

1. `lib/models/` contains the data models used in the app
2. All the data related files are defined in `lib/models/`

## Providers

Providers folder contains the following files:

1. `lib/providers/` contains the data providers used in the app
2. All data distruted from this folder is used in the app
3. App state is managed in this folder

## Screens

Screens folder contains the following files:

1. `lib/screens/` contains the screens used in the app
2. Screen specific widgets are defined in `lib/screens/widgets/`

## Utils

Utils folder contains the following files:

1. `api.dart` contain the wrapper for the API calls
2. It con tains class for the API calls 
3. GET, POST, PUT, DELETE methods are defined in the class
4. Websocket is defined in the class

## Widgets

Widgets folder contains the following files:

1. all the global widgets are defined in `lib/widgets/`

## Dependencies

- [flutter](https://flutter.dev/): Flutter SDK for building mobile applications
- [cupertino_icons](https://pub.dev/packages/cupertino_icons): Cupertino style icons for Flutter
- [flutter_svg](https://pub.dev/packages/flutter_svg): SVG parsing, rendering, and widget library for Flutter
- [flutter_dotenv](https://pub.dev/packages/flutter_dotenv): Loads variables from `.env` files in Flutter
- [http](https://pub.dev/packages/http): A composable, Future-based library for making HTTP requests in Flutter
- [localstorage](https://pub.dev/packages/localstorage): A simple key-value store for flutter web and flutter
- [provider](https://pub.dev/packages/provider): A wrapper around InheritedWidget to make them easier to use and more reusable
- [contained_tab_bar_view](https://pub.dev/packages/contained_tab_bar_view): A Flutter widget with a tab bar and a stack of cards
- [shimmer](https://pub.dev/packages/shimmer): Shimmer effect for Flutter
- [intl](https://pub.dev/packages/intl): Flutter package for internationalizing Flutter applications
- [image_picker](https://pub.dev/packages/image_picker): A Flutter plugin for selecting images from the Android and iOS image library, and taking new pictures with the camera
- [permission_handler](https://pub.dev/packages/permission_handler): A permissions plugin for Flutter. This plugin provides a cross-platform (iOS, Android) API to request and check permissions
- [flutter_datetime_picker](https://pub.dev/packages/flutter_datetime_picker): A Flutter date time picker
- [cached_network_image](https://pub.dev/packages/cached_network_image): A Flutter library to show images from the internet and keep them in the cache directory
- [flutter_google_places](https://pub.dev/packages/flutter_google_places): A Flutter implementation of the Google Places Autocomplete API
- [devicelocale](https://pub.dev/packages/devicelocale): Flutter plugin for getting the locale of the device in iOS and Android
- [workmanager](https://pub.dev/packages/workmanager): Flutter plugin for executing background tasks on Android and iOS
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications): A cross-platform plugin for displaying local notifications in Flutter applications
- [web_socket_channel](https://pub.dev/packages/web_socket_channel): A composable, low-level library for handling WebSockets in Flutter
- [dotted_border](https://pub.dev/packages/dotted_border): A Flutter package to provide a dotted border
- [readmore](https://pub.dev/packages/readmore): A Flutter package that provides a read more widget
- [carousel_slider](https://pub.dev/packages/carousel_slider): A carousel slider widget in Flutter
- [url_launcher](https://pub.dev/packages/url_launcher): A Flutter plugin for launching URLs
- [flutter_spinkit](https://pub.dev/packages/flutter_spinkit): A collection of loading indicators animated with flutter
- [google_maps_flutter](https://pub.dev/packages/google_maps_flutter): A Flutter plugin for integrating Google Maps in iOS and Android applications
- [geolocator](https://pub.dev/packages/geolocator): A Flutter geolocation plugin which provides easy access to the platform specific location services
- [location](https://pub.dev/packages/location): A Flutter geolocation plugin for Android, iOS and Web which provides easy access to the platform specific location services
- [flutter_google_places_sdk](https://pub.dev/packages/flutter_google_places_sdk): A Flutter plugin for integrating Google Places API SDK for Android and iOS
- [badges](https://pub.dev/packages/badges): A Flutter package to display badges on any widget

