import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/screens/messages/messages-web.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/notifications/tabs/chat-widget-web.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class InboxScreenWeb extends StatefulWidget {
  @override
  State<InboxScreenWeb> createState() => _InboxScreenWebState();
}

class _InboxScreenWebState extends State<InboxScreenWeb> {
  static const _pageSize = 5;

  Rx<PagingController<int, ChatModel>> pagingController =
      Rx(PagingController(firstPageKey: 0));
  final NotificationController notificationController = Get.find();

  final ChatControllerGetx chatControllerGetx = Get.put(ChatControllerGetx());

  final ProfileController profileController = Get.put(ProfileController());

  Future<void> getPaginatedChats(int pageKey) async {
    try {
      List<ChatModel> newItems =
          await ChatController.getChats(pageKey, _pageSize);

      if (pageKey == 0) {
        chatControllerGetx.isSelected.value = 0;
        if (newItems.isNotEmpty) {
          chatControllerGetx.chat.value = newItems[0];
        }
      }
      List<ChatModel> filteredNewItems = newItems;
      if (pagingController.value.itemList != null) {
        filteredNewItems = newItems.where((newItem) {
          return !pagingController.value.itemList!
              .any((currentItem) => currentItem.chat!.id == newItem.chat!.id);
        }).toList();
      } else {
        filteredNewItems = newItems;
      }

      final isLastPage = filteredNewItems.length < _pageSize;
      if (isLastPage) {
        pagingController.value.appendLastPage(filteredNewItems);
      } else {
        chatControllerGetx.getChats();
        final nextPageKey = pageKey + filteredNewItems.length;
        pagingController.value.appendPage(filteredNewItems, nextPageKey);
      }
    } catch (error) {
      pagingController.value.error = error;
    }
  }

  @override
  void initState() {
    pagingController.value.addPageRequestListener((pageKey) {
      getPaginatedChats(
        pageKey,
      );
    });
  }

  @override
  void dispose() {
    MessagingController messagingController = Get.find();

    messagingController.disconnectFromChat();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final paddingHorizontal =
        AlignmentConstants.getHorizontalPaddingWeb(context);
    double width1 = screenWidth * 0.3;
    double width2 = screenWidth * 0.53;

    return Scaffold(
      appBar: MyAppBar(),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: paddingHorizontal),
        child: Obx(() => chatControllerGetx.isLoading.value == true
            ? Container(
                width: width1,
                height: screenHeight * 0.9,
                child: chatLazyLoading())
            : chatControllerGetx.chats.isEmpty
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.5,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.only(top: 20, bottom: 140),
                        child: nothingFound(
                            'You don\'t have any new messages yet, but when you do, you\'ll see them here',
                            false,
                            context),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: width1,
                        height: screenHeight * 0.9,
                        child: ChatWidgetWeb(),
                      ),
                      Container(
                        width: 0.7,
                        height: MediaQuery.of(context).size.height * 0.9,
                        color: ColorConsts.kCardsColor,
                      ),
                      Container(
                        width: width2,
                        height: screenHeight * 0.9,
                        child: Obx(() {
                          if (chatControllerGetx.isSelected.value == -1) {
                            return const SizedBox();
                          } else {
                            final selectedItem = pagingController
                                .value
                                .itemList![chatControllerGetx.isSelected.value]
                                .chat!;
                            final isVerifiedPhotographer =
                                AuthController().isVerifiedPhotographer;
                            final id = isVerifiedPhotographer
                                ? selectedItem.userId!.id
                                : selectedItem.photographerId!.id;
                            final name1 = isVerifiedPhotographer
                                ? '${selectedItem.userId!.firstName} ${selectedItem.userId!.lastName}'
                                : '${selectedItem.photographerId?.firstName} ${selectedItem.photographerId?.lastName}';
                            final name = isVerifiedPhotographer
                                ? '${selectedItem.userId!.firstName} ${selectedItem.id}'
                                : '${selectedItem.photographerId?.firstName} ${selectedItem.photographerId?.lastName}';
                            final avatar = isVerifiedPhotographer
                                ? selectedItem.userId!.profilePhoto
                                : selectedItem.photographerId?.profilePhoto;

                            return MessagingWebWidget(
                                inInbox: true,
                                id: id,
                                chatId: selectedItem.id,
                                name: name,
                                avatar: avatar);
                          }
                        }),
                      ),
                    ],
                  )),
      ),
    );
  }
}
