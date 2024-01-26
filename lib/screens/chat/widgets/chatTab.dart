import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/screens/chat/widgets/chattile.dart';
import 'package:nyoko/screens/chat/widgets/reusedWidgets.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shimmer/shimmer.dart';

class ChatShow extends StatelessWidget {
  ChatShow(
      {super.key,
      required this.chatRefreshController,
      required this.isPhotographer});
  static const _pageSize = 20;

  // final PagingController<int, BeerSummary> _pagingController =
  //     PagingController(firstPageKey: 0);
  final RefreshController chatRefreshController;
  bool isPhotographer;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.topCenter,
      child: Consumer<ChatProvider>(
        // ignore: curly_braces_in_flow_control_structures
        builder: (context, ChatProvider chat, child) {
          if (chat.chatIsLoading) {
            return Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: ListView.builder(
                itemCount: 5,
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(
                        vertical: AlignmentConstants.spaceBetweenCards),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ColorConsts.kInputFieldColor,
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: ColorConsts.kHeadingsAndLogosColor,
                            borderRadius: BorderRadius.circular(
                                AlignmentConstants.borderRadius),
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
                  );
                },
              ),
            );
          }

          if (chat.chats.isEmpty) {
            return nothingFound('No Messages yet');
          }
          if (chat.chats.isNotEmpty) {
            return SmartRefresher(
              controller: chatRefreshController,
              onRefresh: () async {
                await Provider.of<ChatProvider>(context, listen: false)
                    .getChats();
                chatRefreshController.refreshCompleted();
              },
              child: ListView.builder(
                itemCount: chat.chats.length,
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  return chatTile(
                    image: isPhotographer
                        ? '${chat.chats[index].chat?.userId?.profilePhoto}'
                        : '${chat.chats[index].chat?.photographerId?.profilePhoto}',
                    title: isPhotographer
                        ? '${chat.chats[index].chat?.userId?.firstName} ${chat.chats[index].chat?.userId?.lastName}'
                        : '${chat.chats[index].chat?.photographerId?.firstName} ${chat.chats[index].chat?.photographerId?.lastName}',
                    time: timeAgo(chat.chats[index].message?.created),
                    subtitle: chat.chats[index].message?.message ?? '',
                    isSeen: isPhotographer
                        ? (chat.chats[index].message?.seen == false &&
                                chat.chats[index].message?.userId!.id !=
                                    chat.chats[index].chat?.photographerId!.id)
                            ? false
                            : true
                        : (chat.chats[index].message?.seen == false &&
                                chat.chats[index].message?.userId!.id !=
                                    chat.chats[index].chat?.userId!.id)
                            ? false
                            : true,
                    onTap: () {
                      GoRouter.of(context).push(
                          '/Messages-screen/${isPhotographer ? chat.chats[index].chat!.userId!.id : chat.chats[index].chat!.photographerId!.id}/${chat.chats[index].chat!.id}',
                          extra: {
                            "name": isPhotographer
                                ? '${chat.chats[index].chat!.userId!.firstName} ${chat.chats[index].chat!.userId!.lastName}'
                                : '${chat.chats[index].chat!.photographerId!.firstName} ${chat.chats[index].chat!.photographerId!.lastName}',
                            "avatar": isPhotographer
                                ? '${chat.chats[index].chat!.userId!.profilePhoto}'
                                : '${chat.chats[index].chat!.photographerId!.profilePhoto}',
                          });
                    },
                  );
                },
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
