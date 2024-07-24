import 'dart:developer'; //here is for to get token

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FireBaseApi {
  late final FirebaseMessaging msg;
  // ignore: non_constant_identifier_names
  void SettingNotrification() async {
    await msg.requestPermission(
      alert: true,
      sound: true,
      badge: true,
    );
  }

  // ignore: non_constant_identifier_names
  void ConnectNotrifc() async {
    await Firebase.initializeApp();
    msg = FirebaseMessaging.instance; //making initialize
    msg.setForegroundNotificationPresentationOptions(
      alert: true,
      sound: true,
      badge: true,
    );
    SettingNotrification();
    FirebaseMessaging.onBackgroundMessage(onBackgroundMsg);
    // listen msg coming from firebase- event turning msh
    FirebaseMessaging.onMessage.listen((RemoteMessage event) {
      //print("ne çıktı falımda kız : ${event.notification?.title}"); here is control for notrification from firebasewebsite with token
      log("Notification: ${event.notification?.title}");
    });
  }

  static Future<void> onBackgroundMsg(RemoteMessage event) async {
    await Firebase.initializeApp();
    log("Notification: ${event.notification?.title}");
  }
}
