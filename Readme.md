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



## plugins used

Below are the plugins used in the app: 

## cupertino_icons: ^1.0.2 [Cupertino icons library](https://pub.dev/packages/cupertino_icons)
This package contains the icons used in the Cupertino widgets.

## flutter_svg: ^1.1.6 [SVG library](https://pub.dev/packages/flutter_svg)
This package contains the icons used in the app.We can make custom icons using this svg and this library will use the svg to make the icons.

## flutter_dotenv: ^5.0.2 [Dotenv library](https://pub.dev/packages/flutter_dotenv)
This package is used to load the environment variables from the .env file. 

## http: ^0.13.5 [HTTP library](https://pub.dev/packages/http)
This package is used to make HTTP requests to the backend. 

## localstorage: ^4.0.0+1 [LocalStorage library] (https://pub.dev/packages/localstorage)
This package is used to store data locally on the device. It works like a key-value store.

## provider: ^6.0.4 [Provider library](https://pub.dev/packages/provider)
This package is used to manage the app state. It is used to notify the app when the data changes.

## contained_tab_bar_view: ^0.8.0 [Contained Tab Bar View library](https://pub.dev/packages/contained_tab_bar_view)
This package is used to create a tab bar view that is contained within the tab bar. It is used in the home screen.

## shimmer: ^2.0.0 [Shimmer library](https://pub.dev/packages/shimmer)
This package is used to create a shimmer effect. It is used in the home screen.

## intl: ^0.18.0 [Intl library](https://pub.dev/packages/intl)
This package is used to format the date and time. It is used in the home screen.

## image_picker: ^0.8.6 [Image Picker library](https://pub.dev/packages/image_picker)
This package is used to pick images from the device. It is used in the home screen.

Installation [#](#installation)
-------------------------------

First, add `image_picker` as a [dependency in your pubspec.yaml file](https://flutter.dev/docs/development/platform-integration/platform-channels).

### iOS [#](#ios)

This plugin requires iOS 9.0 or higher.

Starting with version **0.8.1** the iOS implementation uses PHPicker to pick (multiple) images on iOS 14 or higher. As a result of implementing PHPicker it becomes impossible to pick HEIC images on the iOS simulator in iOS 14+. This is a known issue. Please test this on a real device, or test with non-HEIC images until Apple solves this issue. [63426347 - Apple known issue](https://www.google.com/search?q=63426347+apple&sxsrf=ALeKk01YnTMid5S0PYvhL8GbgXJ40ZS[…]t=gws-wiz&ved=0ahUKEwjKh8XH_5HwAhWL_rsIHUmHDN8Q4dUDCA8&uact=5)

Add the following keys to your _Info.plist_ file, located in `<project root>/ios/Runner/Info.plist`:

*   `NSPhotoLibraryUsageDescription` - describe why your app needs permission for the photo library. This is called _Privacy - Photo Library Usage Description_ in the visual editor.
    *   This permission is not required for image picking on iOS 11+ if you pass `false` for `requestFullMetadata`.
*   `NSCameraUsageDescription` - describe why your app needs access to the camera. This is called _Privacy - Camera Usage Description_ in the visual editor.
*   `NSMicrophoneUsageDescription` - describe why your app needs access to the microphone, if you intend to record videos. This is called _Privacy - Microphone Usage Description_ in the visual editor.

### Android [#](#android)

Starting with version **0.8.1** the Android implementation support to pick (multiple) images on Android 4.3 or higher.

No configuration required - the plugin should work out of the box. It is however highly recommended to prepare for Android killing the application when low on memory. How to prepare for this is discussed in the [Handling MainActivity destruction on Android](#handling-mainactivity-destruction-on-android) section.

It is no longer required to add `android:requestLegacyExternalStorage="true"` as an attribute to the `<application>` tag in AndroidManifest.xml, as `image_picker` has been updated to make use of scoped storage.

**Note:** Images and videos picked using the camera are saved to your application's local cache, and should therefore be expected to only be around temporarily. If you require your picked image to be stored permanently, it is your responsibility to move it to a more permanent location.


## permission_handler: ^10.2.0 [Permission Handler library](https://pub.dev/packages/permission_handler)
This package is used to request permissions from the user. 

## flutter_datetime_picker: ^1.5.1 [Flutter Datetime Picker library](https://pub.dev/packages/flutter_datetime_picker)
## cached_network_image: ^3.2.3 [Cached Network Image library](https://pub.dev/packages/cached_network_image)
## flutter_google_places: ^0.3.0 [Flutter Google Places library](https://pub.dev/packages/flutter_google_places)
## devicelocale: ^0.5.5 [Device Locale library](https://pub.dev/packages/devicelocale)
## workmanager: ^0.5.1 [Workmanager library](https://pub.dev/packages/workmanager)
## flutter_local_notifications: ^12.0.4 [Flutter Local Notifications library](https://pub.dev/packages/flutter_local_notifications)
## web_socket_channel: ^2.2.0 [Web Socket Channel library](https://pub.dev/packages/web_socket_channel)
## dotted_border: ^2.0.0+3 [Dotted Border library](https://pub.dev/packages/dotted_border)
## readmore: ^2.2.0 [Readmore library](https://pub.dev/packages/readmore)
## carousel_slider: ^4.2.1 [Carousel Slider library](https://pub.dev/packages/carousel_slider)
## url_launcher: ^6.1.7 [URL Launcher library](https://pub.dev/packages/url_launcher)
## flutter_spinkit: ^5.1.0 [Flutter Spinkit library](https://pub.dev/packages/flutter_spinkit)
## google_maps_flutter: ^2.2.3 [Google Maps Flutter library](https://pub.dev/packages/google_maps_flutter)
## geolocator: ^9.0.2 [Geolocator library](https://pub.dev/packages/geolocator)
## location: ^4.4.0 [Location library](https://pub.dev/packages/location)
## flutter_google_places_sdk: ^0.3.2+2 [Flutter Google Places SDK library](https://pub.dev/packages/flutter_google_places_sdk)
## badges: ^2.0.3 [Badges library](https://pub.dev/packages/badges)