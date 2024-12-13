import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/notifications/widgets/chattile.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../screens/messages/messaging-app.dart';

class ChatWidgetWeb extends StatefulWidget {
  ChatWidgetWeb({
    super.key,
  });
  @override
  State<ChatWidgetWeb> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatWidgetWeb> {
  final RefreshController chatRefreshController = RefreshController();
  ChatControllerGetx chatControllerGetx = Get.find();
  PagingController<int, ChatModel> pagingController =
      PagingController(firstPageKey: 0);
  static const _pageSize = 5;

  @override
  void initState() {
    pagingController.addPageRequestListener((pageKey) {
      getPaginatedChats(
        pageKey,
      );
    });

    super.initState();
  }

  Future<void> getPaginatedChats(int pageKey) async {
    try {
      List<ChatModel> newItems =
          await ChatController.getChats(pageKey, _pageSize);

      List<ChatModel> filteredNewItems = newItems;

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
  Widget build(BuildContext context) {
    bool? isPhotographer = AuthController().isVerifiedPhotographer;
    return SmartRefresher(
        controller: chatRefreshController,
        onRefresh: () async {
          pagingController.refresh();
          chatRefreshController.refreshCompleted();
        },
        child: PagedListView<int, ChatModel>(
            pagingController: pagingController,
            padding: const EdgeInsets.only(top: 0),
            builderDelegate: PagedChildBuilderDelegate<ChatModel>(
                noItemsFoundIndicatorBuilder: (context) {
              return Container(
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
              return ChatTile().web(
                index: index,
                isSelected:
                    chatControllerGetx.isSelected.value == index ? true : false,
                image: isPhotographer
                    ? chats.chat?.userId?.profilePhoto
                    : chats.chat?.photographerId?.profilePhoto,
                title: isPhotographer
                    ? '${chats.chat?.userId?.firstName} ${chats.chat?.userId?.lastName}'
                    : '${chats.chat?.photographerId?.firstName} ${chats.chat?.photographerId?.lastName}',
                time: timeAgo(chats.message?.created),
                context: context,
                subtitle: chats.message!.type == 'text'
                    ? chats.message?.message
                    : messageTypeBookings.contains(chats.message!.type)
                        ? chats.message!.bookingModel!.about ?? ""
                        : messageImageTypes.contains(chats.message!.type)
                            ? "Photo"
                            : messageDocTypes.contains(chats.message!.type)
                                ? "File"
                                : "Location",
                isSeen: isPhotographer
                    ? (chats.message?.seen == false &&
                            chats.message?.userId!.id !=
                                chats.chat?.photographerId!.id)
                        ? false
                        : true
                    : (chats.message?.seen == false &&
                            chats.message?.userId!.id != chats.chat?.userId!.id)
                        ? false
                        : true,
                onTap: () {
                  MessagingController messagingController =
                      Get.put(MessagingController());

                  if (messagingController.currentChatId.value !=
                      chats.chat!.id) {
                    chats.message!.seen = true;
                    messagingController.currentChatId.value = chats.chat!.id;
                    chatControllerGetx.isSelected.value = index;
                    messagingController.disconnectFromChat();
                  }
                },
              );
            })));
  }
}

Widget chatLazyLoading() {
  return Column(
    children: [
      Container(
        margin: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ColorConsts.kInputFieldColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: ColorConsts.kHeadingsAndLogosColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      Container(
        margin: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ColorConsts.kInputFieldColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: ColorConsts.kHeadingsAndLogosColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      Container(
        margin: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ColorConsts.kInputFieldColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: ColorConsts.kHeadingsAndLogosColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
