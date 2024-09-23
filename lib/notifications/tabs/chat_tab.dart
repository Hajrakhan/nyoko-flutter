import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/messages/messaging.dart';
import 'package:nyoko/notifications/widgets/chattile.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import 'package:pull_to_refresh/pull_to_refresh.dart';

class ChatTab extends StatefulWidget {
  ChatTab({super.key, this.isWeb = false});
  bool? isWeb;
  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  final RefreshController chatRefreshController = RefreshController();
  ChatControllerGetx chatControllerGetx = Get.find();

  @override
  Widget build(BuildContext context) {
    bool? isPhotographer = ProfileController().isVerifiedPhotographer;

    return SmartRefresher(
        controller: chatRefreshController,
        onRefresh: () async {
          chatControllerGetx.pagingController.refresh();
          chatRefreshController.refreshCompleted();
        },
        child: Obx(() => Container(
            decoration: widget.isWeb!
                ? const BoxDecoration(
                    border: Border(
                    right: BorderSide(
                        color: ColorConsts.kBodyTextColor, width: 0.1),
                  ))
                : null,
            child: PagedListView<int, ChatModel>(
                pagingController: chatControllerGetx.pagingController.value,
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
                  return widget.isWeb!
                      ? ChatTile().web(
                          isSelected:
                              index == chatControllerGetx.isSelected.value
                                  ? true
                                  : false,
                          image: isPhotographer
                              ? chats.chat?.userId?.profilePhoto
                              : chats.chat?.photographerId?.profilePhoto,
                          title: isPhotographer
                              ? '${chats.chat?.userId?.firstName} ${chats.chat?.userId?.lastName}'
                              : '${chats.chat?.photographerId?.firstName} ${chats.chat?.photographerId?.lastName}',
                          time: timeAgo(chats.message?.created),
                          context: context,
                          subtitle:
                              // chats.message!.type,
                              chats.message!.type == 'text'
                                  ? chats.message?.message
                                  : messageTypeBookings
                                          .contains(chats.message!.type)
                                      ? chats.message!.bookingModel!.about!
                                      : messageImageTypes
                                              .contains(chats.message!.type)
                                          ? "Photo"
                                          : messageDocTypes
                                                  .contains(chats.message!.type)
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
                            PersistentNavBarNavigator.pushNewScreen(context,
                                // withNavBar: false,
                                screen: MessagingScreen(
                                  id: isPhotographer
                                      ? chats.chat!.userId!.id!
                                      : chats.chat!.photographerId!.id!,
                                  chatId: chats.chat!.id,
                                  name: isPhotographer
                                      ? '${chats.chat?.userId?.firstName} ${chats.chat?.userId?.lastName}'
                                      : '${chats.chat?.photographerId?.firstName} ${chats.chat?.photographerId?.lastName}',
                                  avatar: isPhotographer
                                      ? chats.chat?.userId?.profilePhoto
                                      : chats
                                          .chat?.photographerId?.profilePhoto,
                                ));
                          })
                      : ChatTile().app(
                          image: isPhotographer
                              ? chats.chat?.userId?.profilePhoto
                              : chats.chat?.photographerId?.profilePhoto,
                          title: isPhotographer
                              ? '${chats.chat?.userId?.firstName} ${chats.chat?.userId?.lastName}'
                              : '${chats.chat?.photographerId?.firstName} ${chats.chat?.photographerId?.lastName}',
                          time: timeAgo(chats.message?.created),
                          context: context,
                          subtitle:
                              // chats.message!.type,
                              chats.message!.type == 'text'
                                  ? chats.message?.message
                                  : messageTypeBookings
                                          .contains(chats.message!.type)
                                      ? chats.message!.bookingModel!.about!
                                      : messageImageTypes
                                              .contains(chats.message!.type)
                                          ? "Photo"
                                          : messageDocTypes
                                                  .contains(chats.message!.type)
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
                            PersistentNavBarNavigator.pushNewScreen(context,
                                // withNavBar: false,
                                screen: MessagingScreen(
                                  id: isPhotographer
                                      ? chats.chat!.userId!.id!
                                      : chats.chat!.photographerId!.id!,
                                  chatId: chats.chat!.id,
                                  name: isPhotographer
                                      ? '${chats.chat?.userId?.firstName} ${chats.chat?.userId?.lastName}'
                                      : '${chats.chat?.photographerId?.firstName} ${chats.chat?.photographerId?.lastName}',
                                  avatar: isPhotographer
                                      ? chats.chat?.userId?.profilePhoto
                                      : chats
                                          .chat?.photographerId?.profilePhoto,
                                ));
                          });
                })))));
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
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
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
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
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
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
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
}
