import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/announcementp.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/chat/messaging.dart';
import 'package:nyoko/screens/chat/widgets/annoumcement_card.dart';
import 'package:nyoko/screens/chat/widgets/chattile.dart';
import 'package:nyoko/screens/chat/widgets/notification.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shimmer/shimmer.dart';

class NotificationsScreen extends StatelessWidget {
  static const routeName = 'notifications';
  NotificationsScreen({super.key});
  final RefreshController _chatRefreshController =
      RefreshController(initialRefresh: false);

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();

    bool isLogedIn = Provider.of<Authentication>(context).isAuth;
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(
            top: AlignmentConstants.topPadding,
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TopBar(title: 'Chats'),
            Expanded(
              flex: 9,
              child: ContainedTabBarView(
                tabs: [
                  Consumer<ChatProvider>(
                    builder: (context, ChatProvider notif, child) {
                      return Tab(
                        child: badges.Badge(
                          position:
                              badges.BadgePosition.topEnd(top: -10, end: -25),
                          showBadge: notif.chats.isNotEmpty
                              ? notif.chats
                                      .map((e) =>
                                          e.message?.seen == false ? 1 : 0)
                                      .reduce(
                                          (value, element) => value + element) >
                                  0
                              : false,
                          badgeContent: Text(
                            '${notif.chats.isNotEmpty ? notif.chats.map((e) => e.message?.seen == false ? 1 : 0).reduce((value, element) => value + element) : 0}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Text('Messages'),
                          ),
                        ),
                      );
                    },
                  ),
                  Consumer<NotificationProvider>(
                    builder: (context, NotificationProvider notif, child) {
                      return Tab(
                        child: badges.Badge(
                          position:
                              badges.BadgePosition.topEnd(top: -10, end: -25),
                          showBadge: notif.notifications.isNotEmpty
                              ? notif.notifications
                                      .map((e) => e.read == false ? 1 : 0)
                                      .reduce(
                                          (value, element) => value + element) >
                                  0
                              : false,
                          badgeContent: Text(
                            '${notif.notifications.isNotEmpty ? notif.notifications.map((e) => e.read == false ? 1 : 0).reduce((value, element) => value + element) : 0}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Text('Notifications'),
                          ),
                        ),
                      );
                    },
                  ),
                  const Tab(
                    text: 'New',
                  ),
                ],
                onChange: (index) {
                  if (index == 0) {
                    Provider.of<ChatProvider>(context, listen: false)
                        .getChats();
                  }
                },
                tabBarProperties: TabBarProperties(
                    height: 50,
                    margin: const EdgeInsets.only(
                        // top: AlignmentConstants.topPadding + 10,
                        bottom: AlignmentConstants.spaceBetweenCards),
                    background: Container(
                      decoration: const BoxDecoration(
                        color: ColorConsts.kInputFieldColor,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                    indicatorColor: ColorConsts.kHeadingsAndLogosColor,
                    labelColor: ColorConsts.kHeadingsAndLogosColor,
                    unselectedLabelColor: ColorConsts.kBodyTextColor,
                    labelStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    )),
                views: [
                  //a simple message screen
                  Container(
                    alignment: Alignment.centerLeft,
                    child: Consumer<ChatProvider>(
                      builder: (context, ChatProvider chat, child) {
                        if (chat.chats.isEmpty) {
                          if (chat.chats.isNotEmpty) {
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
                                          vertical: AlignmentConstants
                                              .spaceBetweenCards),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kInputFieldColor,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 50,
                                            height: 50,
                                            decoration: BoxDecoration(
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  width: double.infinity,
                                                  height: 10,
                                                  color: ColorConsts
                                                      .kHeadingsAndLogosColor,
                                                ),
                                                const SizedBox(
                                                  height: 10,
                                                ),
                                                Container(
                                                  width: double.infinity,
                                                  height: 10,
                                                  color: ColorConsts
                                                      .kHeadingsAndLogosColor,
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
                          } else {
                            return Center(
                              child: Container(
                                width: 300,
                                height: 200,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: ColorConsts.kInputFieldColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.message,
                                      size: 50,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Text(
                                      'No messages yet',
                                      style: TextStyle(
                                        color: ColorConsts.kTextColor,
                                        fontSize: 20,
                                        fontFamily: kFontFamily,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                        }
                        return SmartRefresher(
                          controller: _chatRefreshController,
                          onRefresh: () async {
                            await Provider.of<ChatProvider>(context,
                                    listen: false)
                                .getChats();
                            _chatRefreshController.refreshCompleted();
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
                                time:
                                    timeAgo(chat.chats[index].message?.created),
                                subtitle:
                                    chat.chats[index].message?.message ?? '',
                                isSeen:
                                    chat.chats[index].message?.message != null
                                        ? chat.chats[index].message?.userId
                                                        ?.username ==
                                                    chat
                                                        .chats[index]
                                                        .chat
                                                        ?.photographerId!
                                                        .username &&
                                                isPhotographer
                                            ? chat.chats[index].message?.seen ??
                                                false
                                            : true
                                        : false,
                                onTap: () {
                                  PersistentNavBarNavigator.pushNewScreen(
                                    context,
                                    screen: MessagingScreen(
                                      chatId: chat.chats[index].chat!.id,
                                      id: isPhotographer
                                          ? chat.chats[index].chat!.userId!.id
                                          : chat.chats[index].chat!
                                              .photographerId!.id,
                                      name: isPhotographer
                                          ? '${chat.chats[index].chat!.userId!.firstName} ${chat.chats[index].chat!.userId!.lastName}'
                                          : '${chat.chats[index].chat!.photographerId!.firstName} ${chat.chats[index].chat!.photographerId!.lastName}',
                                      avatar: isPhotographer
                                          ? '${chat.chats[index].chat!.userId!.profilePhoto}'
                                          : '${chat.chats[index].chat!.photographerId!.profilePhoto}',
                                    ),
                                    withNavBar: false,
                                  );
                                },
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),

                  Container(
                    alignment: Alignment.centerLeft,
                    child: Consumer<NotificationProvider>(
                      builder:
                          (context, NotificationProvider notification, child) {
                        return Column(
                          children: [
                            if (notification.notifications.isNotEmpty)
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    alignment: Alignment.centerRight,
                                    //glass effect
                                    decoration: BoxDecoration(
                                      color: ColorConsts.kAcceptButtonColor,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.green.withOpacity(0.2),
                                        ),
                                      ],
                                    ),
                                    child: GestureDetector(
                                      onTap: () {
                                        Provider.of<NotificationProvider>(
                                                context,
                                                listen: false)
                                            .markAllAsRead();
                                      },
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            size: 20,
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                          ),
                                          SizedBox(
                                            width: 5,
                                          ),
                                          Text(
                                            'Read all',
                                            style: TextStyle(
                                              color: ColorConsts.kTextColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  //delete all icon same as mark all as read
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 7, horizontal: 5),
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    alignment: Alignment.centerRight,
                                    decoration: BoxDecoration(
                                      color: ColorConsts.kCancelButtonColor,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.red.withOpacity(0.2),
                                        ),
                                      ],
                                    ),
                                    child: GestureDetector(
                                      onTap: () {
                                        Provider.of<NotificationProvider>(
                                                context,
                                                listen: false)
                                            .deleteNotifications();
                                      },
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            size: 20,
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                          ),
                                          SizedBox(
                                            width: 5,
                                          ),
                                          Text(
                                            'Delete all',
                                            style: TextStyle(
                                              color: ColorConsts.kTextColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            const SizedBox(
                              height: 10,
                            ),
                            //notification list
                            Consumer<NotificationProvider>(
                              builder: (context,
                                  NotificationProvider notification, child) {
                                if (notification.notifications.isEmpty) {
                                  return Center(
                                    child: Container(
                                      width: 300,
                                      height: 200,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kInputFieldColor,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.notifications_off,
                                            size: 50,
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                          ),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                            'No new notifications yet',
                                            style: TextStyle(
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                              fontSize: 20,
                                              fontFamily: kFontFamily,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                            'You don\'t have any new notifications yet, but when you do, you\'ll see them here.',
                                            style: TextStyle(
                                              color: ColorConsts.kBodyTextColor,
                                              fontFamily: kFontFamily,
                                              fontSize: 16,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          SizedBox(
                                            height: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                } else {
                                  return Expanded(
                                    flex: 1,
                                    child: ListView.builder(
                                      itemCount:
                                          notification.notifications.length,
                                      itemBuilder: (context, index) {
                                        return NotificationTile(
                                            notification: notification
                                                .notifications[index]);
                                      },
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  //announcements
                  Container(
                    alignment: Alignment.topCenter,
                    child: ChangeNotifierProvider(
                      create: (context) => AnoouncementP(),
                      child: Consumer<AnoouncementP>(
                        builder: (context, AnoouncementP announcement, chisld) {
                          if (announcement.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                  top: 20, left: 22, right: 22),
                              child: Container(
                                // padding: EdgeInsets.symmetric(horizontal: 22),
                                // width: 300,
                                height: 200,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: ColorConsts.kCardsColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'You don\'t have any new announcements yet, but when you do, you\'ll see them here.',
                                      style: TextStyle(
                                        color: ColorConsts.kBodyTextColor,
                                        fontFamily: kFontFamily,
                                        fontSize: 16,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          if (announcement.loading) {
                            return const Center(
                                child: SpinKitCircle(
                              color: ColorConsts.kHeadingsAndLogosColor,
                            ));
                          }
                          return ListView.builder(
                            itemCount: announcement.announcements.length,
                            itemBuilder: (context, index) {
                              return announcementCard(
                                  time: timeAgo(announcement
                                      .announcements[index].created),
                                  date:
                                      '${announcement.announcements[index].created!.day}/${announcement.announcements[index].created!.month}/${announcement.announcements[index].created!.year}',
                                  title:
                                      '${announcement.announcements[index].title}',
                                  description:
                                      '${announcement.announcements[index].description}',
                                  id: '${announcement.announcements[index].id}',
                                  image:
                                      '${announcement.announcements[index].featuredImage}',
                                  url: announcement.announcements[index].url,
                                  location: 'Doha, Qatar',
                                  category: 'Announcement',
                                  context: context);
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
