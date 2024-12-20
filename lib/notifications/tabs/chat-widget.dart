import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/app_routes_list.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/screens/messages/messaging-app.dart';
import 'package:nyoko/notifications/screens/messages/messaging.dart';
import 'package:nyoko/notifications/widgets/lazy_loading_chat.dart';
import 'package:nyoko/notifications/widgets/chattile.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ChatAppWidget extends StatefulWidget {
  const ChatAppWidget({super.key});

  @override
  State<ChatAppWidget> createState() => _ChatAppWidgetState();
}

class _ChatAppWidgetState extends State<ChatAppWidget> {
  static const _pageSize = 5;

  Rx<PagingController<int, ChatModel>> pagingController =
      Rx(PagingController(firstPageKey: 0));
  ChatControllerGetx chatControllerGetx = Get.find();
  final RefreshController chatRefreshController = RefreshController();

  @override
  void initState() {
    chatControllerGetx.getUnreadMessagesCount();
    pagingController.value.addPageRequestListener((pageKey) {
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
        pagingController.value.appendLastPage(filteredNewItems);
      } else {
        final nextPageKey = pageKey + filteredNewItems.length;
        pagingController.value.appendPage(filteredNewItems, nextPageKey);
      }
    } catch (error) {
      pagingController.value.error = error;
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
        child: Obx(() => PagedListView<int, ChatModel>(
            pagingController: pagingController.value,
            padding: const EdgeInsets.only(top: 0),
            builderDelegate: PagedChildBuilderDelegate<ChatModel>(
                noItemsFoundIndicatorBuilder: (context) {
              return Container(
                alignment: Alignment.topCenter,
                padding: const EdgeInsets.only(top: 20, bottom: 140),
                child: nothingFound(
                    'You don\'t have any new messages yet, but when you do, you\'ll see them here',
                    false,
                    context),
              );
            }, firstPageProgressIndicatorBuilder: (context) {
              return chatLazyLoading();
            }, firstPageErrorIndicatorBuilder: (context) {
              return chatLazyLoading();
            }, itemBuilder: (context, chats, index) {
              return ChatTile().app(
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
                          ? chats.message!.bookingModel!.about!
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
                              chats.message?.userId!.id !=
                                  chats.chat?.userId!.id)
                          ? false
                          : true,
                  onTap: () {
                    int? id = 0;
                    if (isPhotographer) {
                      id = chats.chat!.userId!.id;
                    } else {
                      id = chats.chat!.photographerId!.id;
                    }
                    setState(() {
                      chats.message!.seen = true;
                    });
                    int userId = isPhotographer
                        ? chats.chat!.userId!.id!
                        : chats.chat!.photographerId!.id!;

                    GoRouter.of(context).go(
                        '${GoRouter.of(context).routerDelegate.currentConfiguration.fullPath}/${AppRoutes.messageDetailScreen}/${encodeBookingId(userId.toString())}/${encodeBookingId(chats.chat!.id.toString())}',
                        extra: {
                          "name": isPhotographer
                              ? '${chats.chat?.userId?.firstName} ${chats.chat?.userId?.lastName}'
                              : '${chats.chat?.photographerId?.firstName} ${chats.chat?.photographerId?.lastName}',
                          "avatar": isPhotographer
                              ? chats.chat?.userId?.profilePhoto
                              : chats.chat?.photographerId?.profilePhoto,
                        });

                    // Navigator.of(context).push(MaterialPageRoute(
                    //     builder: (context) => MessagingScreen(
                    //           id: isPhotographer
                    //               ? chats.chat!.userId!.id!
                    //               : chats.chat!.photographerId!.id!,
                    //           chatId: chats.chat!.id,
                    //           name: isPhotographer
                    //               ? '${chats.chat?.userId?.firstName} ${chats.chat?.userId?.lastName}'
                    //               : '${chats.chat?.photographerId?.firstName} ${chats.chat?.photographerId?.lastName}',
                    //           avatar: isPhotographer
                    //               ? chats.chat?.userId?.profilePhoto
                    //               : chats.chat?.photographerId?.profilePhoto,
                    //         )));
                  });
            }))));
  }
}
