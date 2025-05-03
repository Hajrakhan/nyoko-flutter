import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/screens/messages/messages-web.dart';
import 'package:nyoko/notifications/screens/messages/messaging-app.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/notifications/screens/notifications/reuse-widgets.dart';
import 'package:nyoko/notifications/tabs/chat-widget.dart';
import 'package:nyoko/notifications/tabs/inbox-messages-tab-web.dart';
import 'package:nyoko/notifications/widgets/lazy_loading_chat.dart';
import 'package:nyoko/notifications/widgets/chattile.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:nyoko/splash/auth_controller.dart';

class InboxScreenWeb extends StatefulWidget {
  String role;
  InboxScreenWeb({super.key, required this.role});
  @override
  State<InboxScreenWeb> createState() => _InboxScreenWebState();
}

class _InboxScreenWebState extends State<InboxScreenWeb> {
  ChatControllerGetx controllerGetx = Get.find();
  @override
  Widget build(BuildContext context) {
    final paddingHorizontal =
        AlignmentConstants.getHorizontalPaddingWeb(context);
    return Scaffold(
        appBar: MyAppBar(),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: paddingHorizontal),
          child: AuthController().isDataVerified
              ? ContainedTabBarView(
                  onChange: (v) {
                    controllerGetx.tabNumber.value = v;
                    print(v);
                  },
                  tabs: _buildTabs(context),
                  tabBarProperties:
                      TabBarPropertiesGet.app(isScrollable: false),
                  tabBarViewProperties: const TabBarViewProperties(
                    physics: NeverScrollableScrollPhysics(),
                  ),
                  views: _buildViews(),
                )
              : InboxMessageTabWeb(role: "user"),
        ));
  }

  List<Widget> _buildTabs(context) {
    final authController = Get.find<AuthController>();
    final isVerified = authController.isVerifiedPhotographer;
    final isDataVerified = authController.isDataVerified;

    return [
      if (isVerified) ...[
        NotificationResuedWidgets().getTab(
          "Photographer",
          controllerGetx.newMessagesCountPhotographer > 0 ? true : false,
          controllerGetx.newMessagesCountPhotographer.toString(),
        ),
        NotificationResuedWidgets().getTab(
            "Client",
            controllerGetx.newMessagesCountUser > 0 ? true : false,
            controllerGetx.newMessagesCountUser.toString()),
      ] else ...[
        NotificationResuedWidgets().getTab(
          "Client",
          controllerGetx.newMessagesCountUser > 0 ? true : false,
          controllerGetx.newMessagesCountUser.toString(),
        ),
        if (isDataVerified)
          NotificationResuedWidgets().getTab(
            "Photographer",
            controllerGetx.newMessagesCountPhotographer > 0 ? true : false,
            controllerGetx.newMessagesCountPhotographer.toString(),
          ),
      ],
    ];
  }

  List<Widget> _buildViews() {
    String role1 =
        AuthController().isVerifiedPhotographer ? "photographer" : "user";
    String role2 =
        AuthController().isVerifiedPhotographer ? "user" : "photographer";

    final authController = Get.find<AuthController>();
    final isDataVerified = authController.isDataVerified;

    return [
      InboxMessageTabWeb(role: role1),
      if (isDataVerified) InboxMessageTabWeb(role: role2),
    ];
  }
}
