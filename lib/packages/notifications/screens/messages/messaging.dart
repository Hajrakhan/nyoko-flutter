import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/Utils/functions/autocompletetextfieldplaces.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/prediction.dart';
import 'package:nyoko/packages/notifications/controller/chat_controller.dart';
import 'package:nyoko/packages/notifications/screens/messages/Widgets/show_messages.dart';
import 'package:nyoko/packages/notifications/screens/messages/messages-web.dart';
import 'package:nyoko/packages/notifications/screens/messages/messaging-app.dart';
import 'package:nyoko/packages/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';

import 'package:photo_view/photo_view.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class MessagingScreen extends StatelessWidget {
  MessagingScreen(
      {super.key,
      required this.chatId,
      this.name,
      this.avatar,
      this.id,
      this.inInbox});
  final int chatId;
  String? name;
  final int? id;
  String? avatar;
  bool? inInbox;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return MessagingScreenWeb(
          chatId: chatId,
          name: name,
          id: id,
          inInbox: inInbox,
          avatar: avatar,
        );
      } else {
        return MessagingScreenApp(
          chatId: chatId,
          name: name,
          id: id,
          avatar: avatar,
        );
      }
    });
  }
}
