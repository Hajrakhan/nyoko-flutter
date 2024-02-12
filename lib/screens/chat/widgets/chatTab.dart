import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/chat.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/screens/chat/widgets/chattile.dart';
import 'package:nyoko/screens/chat/widgets/reusedWidgets.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shimmer/shimmer.dart';

class ChatShow extends StatefulWidget {
  ChatShow(
      {super.key,
      required this.chatRefreshController,
      required this.isPhotographer});
  final RefreshController chatRefreshController;
  bool isPhotographer;
  @override
  _BeerListViewState createState() => _BeerListViewState();
}

class _BeerListViewState extends State<ChatShow> {
  static const _pageSize = 5;

  final PagingController<int, ChatModel> _pagingController =
      PagingController(firstPageKey: 0);
  bool? isLoading;

  @override
  void initState() {
    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });
    super.initState();
  }

  Future<void> _fetchPage(int pageKey) async {
    try {
      isLoading = true;
      List<ChatModel> newItems =
          await Provider.of<ChatProvider>(context, listen: false)
              .getPaginatedChats(pageKey: pageKey, pageSize: _pageSize);
      isLoading = false;
      final isLastPage = newItems.length < _pageSize;
      if (isLastPage) {
        _pagingController.appendLastPage(newItems);
      } else {
        final nextPageKey = pageKey + newItems.length;
        _pagingController.appendPage(newItems, nextPageKey);
      }
    } catch (error) {
      print(error);
      _pagingController.error = error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SmartRefresher(
        controller: widget.chatRefreshController,
        onRefresh: () async {
          _pagingController.refresh();
          widget.chatRefreshController.refreshCompleted();
        },
        child: PagedListView<int, ChatModel>(
            pagingController: _pagingController,
            builderDelegate: PagedChildBuilderDelegate<ChatModel>(
                noItemsFoundIndicatorBuilder: (context) {
              return Container(
                alignment: Alignment.topCenter,
                padding: EdgeInsets.only(top: 20, bottom: 140),
                child: nothingFound(
                  'You don\'t have any new messages yet, but when you do, you\'ll see them here.',
                ),
              );
            }, firstPageProgressIndicatorBuilder: (context) {
              return chatLazyLoading();
            }, firstPageErrorIndicatorBuilder: (context) {
              return chatLazyLoading();
            }, itemBuilder: (context, chats, index) {
              String? profilePhoto = widget.isPhotographer
                  ? chats.chat?.userId?.profilePhoto
                  : chats.chat?.photographerId?.profilePhoto;
              String title = widget.isPhotographer
                  ? '${chats.chat?.userId?.firstName} ${chats.chat?.userId?.lastName}'
                  : '${chats.chat?.photographerId?.firstName} ${chats.chat?.photographerId?.lastName}';
              return chatTile(
                  image: profilePhoto,
                  title: title,
                  time: timeAgo(chats.message?.created),
                  subtitle: chats.message?.message ?? '',
                  isSeen: widget.isPhotographer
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
                  onTap: () async {
                    await GoRouter.of(context).push(
                        '/Messages-screen/${widget.isPhotographer ? chats.chat!.userId!.id : chats.chat!.photographerId!.id}/${chats.chat!.id}',
                        extra: {"name": title, "avatar": profilePhoto});
                    _pagingController.refresh();
                  });
            })));
  }

  @override
  void dispose() {
    // _pagingController.dispose();
    super.dispose();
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
