import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/screens/messages/messages-web.dart';
import 'package:nyoko/notifications/screens/messages/messaging-app.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/notifications/widgets/lazy_loading_chat.dart';
import 'package:nyoko/notifications/widgets/chattile.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:nyoko/splash/auth_controller.dart';

class InboxScreenWeb extends StatefulWidget {
  @override
  State<InboxScreenWeb> createState() => _InboxScreenWebState();
}

class _InboxScreenWebState extends State<InboxScreenWeb> {
  static const _pageSize = 5;
  RxInt isSelected = (-1).obs;

  PagingController<int, ChatModel> pagingController =
      PagingController(firstPageKey: 0);

  final ChatControllerGetx chatControllerGetx = Get.put(ChatControllerGetx());

  Future<void> getPaginatedChats(int pageKey) async {
    try {
      List<ChatModel> newItems =
          await ChatController.getChats(pageKey, _pageSize);

      if (pageKey == 0) {
        isSelected.value = 0;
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
        pagingController.appendLastPage(filteredNewItems);
      } else {
        final nextPageKey = pageKey + filteredNewItems.length;
        pagingController.appendPage(filteredNewItems, nextPageKey);
      }
    } catch (error) {
      pagingController.error = error;
    }
  }

  @override
  void initState() {
    pagingController.addPageRequestListener((pageKey) {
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
    bool? isPhotographer = AuthController().isVerifiedPhotographer;
    return Scaffold(
      appBar: MyAppBar(),
      body: Padding(
          padding: EdgeInsets.symmetric(horizontal: paddingHorizontal),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                  width: width1,
                  height: screenHeight * 0.9,
                  child: PagedListView<int, ChatModel>(
                      pagingController: pagingController,
                      padding: const EdgeInsets.only(top: 0),
                      builderDelegate: PagedChildBuilderDelegate<ChatModel>(
                          noItemsFoundIndicatorBuilder: (context) {
                        return Container(
                          width: screenWidth * 0.8,
                          alignment: Alignment.topCenter,
                          padding: const EdgeInsets.only(top: 20, bottom: 140),
                          child: nothingFound(
                              'You don\'t have any new messages yet, but when you do, you\'ll see them here',
                              true,
                              context),
                        );
                      }, firstPageProgressIndicatorBuilder: (context) {
                        return chatLazyLoading();
                      }, firstPageErrorIndicatorBuilder: (context) {
                        return chatLazyLoading();
                      }, itemBuilder: (context, chats, index) {
                        return Obx(() {
                          bool isSeen = isPhotographer
                              ? (chats.message?.seen == false &&
                                      chats.message?.userId!.id !=
                                          chats.chat?.photographerId!.id)
                                  ? false
                                  : true
                              : (chats.message?.seen == false &&
                                      chats.message?.userId!.id !=
                                          chats.chat?.userId!.id)
                                  ? false
                                  : true;
                          return GestureDetector(
                              onTap: () {
                                MessagingController messagingController =
                                    Get.put(MessagingController());

                                if (messagingController.currentChatId.value !=
                                    chats.chat!.id) {
                                  chats.message!.seen = true;
                                  messagingController.currentChatId.value =
                                      chats.chat!.id;
                                  isSelected.value = index;
                                  messagingController.disconnectFromChat();
                                }
                              },
                              child: Container(
                                  margin: const EdgeInsets.only(
                                      bottom: 10, top: 10, right: 20),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 15),
                                  decoration: BoxDecoration(
                                    color: isSelected.value == index
                                        ? ColorConsts.kCardsColor
                                        : isSeen == false
                                            ? ColorConsts.kCardsColor
                                                .withOpacity(0.5)
                                            : ColorConsts.kBackgroundColor
                                                .withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(7),
                                    border: Border.all(
                                      color: ColorConsts.kBodyTextColor,
                                      width: 0.1,
                                    ),
                                  ),
                                  child: ChatTile().web(
                                      selectedChat: isSelected.value,
                                      index: index,
                                      isSelected: isSelected.value == index
                                          ? true
                                          : false,
                                      image: isPhotographer
                                          ? chats.chat?.userId?.profilePhoto
                                          : chats.chat?.photographerId
                                              ?.profilePhoto,
                                      title: isPhotographer
                                          ? '${chats.chat?.userId?.firstName} ${chats.chat?.userId?.lastName}'
                                          : '${chats.chat?.photographerId?.firstName} ${chats.chat?.photographerId?.lastName}',
                                      time: timeAgo(chats.message?.created),
                                      context: context,
                                      subtitle: chats.message!.type == 'text'
                                          ? chats.message?.message
                                          : messageTypeBookings
                                                  .contains(chats.message!.type)
                                              ? chats.message!.bookingModel!
                                                      .about ??
                                                  ""
                                              : messageImageTypes.contains(
                                                      chats.message!.type)
                                                  ? "Photo"
                                                  : messageDocTypes.contains(
                                                          chats.message!.type)
                                                      ? "File"
                                                      : "Location",
                                      isSeen: isSeen,
                                      onTap: () {})));
                        });
                      }))),
              if (pagingController.itemList != null)
                if (pagingController.itemList!.isNotEmpty)
                  Container(
                    width: 0.7,
                    height: MediaQuery.of(context).size.height * 0.9,
                    color: ColorConsts.kCardsColor,
                  ),
              Obx(() {
                if (isSelected.value == -1) {
                  return const SizedBox();
                } else if (pagingController.value.itemList!.isEmpty) {
                  return SizedBox();
                } else {
                  final selectedItem =
                      pagingController.value.itemList?[isSelected.value].chat!;
                  if (selectedItem == null) {
                    return SizedBox();
                  } else {
                    final isVerifiedPhotographer =
                        AuthController().isVerifiedPhotographer;
                    final id = isVerifiedPhotographer
                        ? selectedItem.userId!.id
                        : selectedItem.photographerId!.id;
                    final name = isVerifiedPhotographer
                        ? '${selectedItem?.userId!.firstName} ${selectedItem?.id}'
                        : '${selectedItem?.photographerId?.firstName} ${selectedItem?.photographerId?.lastName}';
                    final avatar = isVerifiedPhotographer
                        ? selectedItem?.userId!.profilePhoto
                        : selectedItem?.photographerId?.profilePhoto;

                    return SizedBox(
                      width: width2,
                      height: screenHeight * 0.9,
                      child: MessagingWebWidget(
                          onPressed: () {
                            pagingController.refresh();
                            print("cfgvhjiko");
                          },
                          inInbox: true,
                          id: id,
                          chatId: selectedItem!.id,
                          name: name,
                          avatar: avatar),
                    );
                  }
                }
              }),
            ],
          )),
    );
  }
}
