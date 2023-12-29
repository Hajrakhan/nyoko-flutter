import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:provider/provider.dart';

class NotificationTile extends StatefulWidget {
  final NotificationModel notification;
  const NotificationTile({super.key, required this.notification});

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> {
  bool readMore = false;
  List bookingScreenType = [
    'booking_request_sent',
    'new_booking_request',
    'booking_accepted_by_photographer',
    'booking_cancelled_by_photographer',
    'booking_completed',
    'booking_expired',
    'approval_request_approved'
  ];
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return InkWell(
      onTap: () async {
        if (widget.notification.read == false) {
          Provider.of<NotificationProvider>(context, listen: false)
              .markNotificationAsRead(widget.notification.id);
        }
        setState(() {
          widget.notification.read = true;
        });

        String url =
            widget.notification.url!.replaceFirst('https://api.nyoko.com', "");
        if (url.isNotEmpty) {
          String role = isPhotographer ? 'photographer' : 'user';
          if (widget.notification.forRole != role) {
            await Provider.of<ProfileP>(context, listen: false)
                .switchProfile(context);
            GoRouter.of(context).push(url, extra: {"source": 'app'});
          } else {
            context.push(url, extra: {"source": 'app'});
          }
        }
        if (widget.notification.type == 'approval_request_approved') {
          //refresh users
          LocalStorage storage = LocalStorage('nyoko');
          storage.deleteItem('data_verified');
          storage.setItem('data_verified', true);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: widget.notification.read == true
              ? Colors.black
              : ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: widget.notification.read == true
                    ? Colors.white
                    : Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: widget.notification.read == false
                    ? const Icon(
                        Icons.notifications,
                        size: 15,
                        color: Colors.white,
                      )
                    : const Icon(
                        Icons.notifications,
                        size: 15,
                        color: Colors.black,
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  badges.Badge(
                    showBadge: widget.notification.read == false,
                    child: Text(
                      '${widget.notification.title}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.notification.description ?? '',
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        timeAgo(widget.notification.created),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      //   GestureDetector(
                      //     onTap: () {
                      //       setState(() {
                      //         readMore = !readMore;
                      //       });
                      //     },
                      //     child: Text(
                      //       readMore ? 'Read less' : 'Read more',
                      //       style: const TextStyle(
                      //         color:Colors.white,
                      //         fontSize: 12,
                      //       ),
                      //     ),
                      //   ),
                      // ],
                    ],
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
