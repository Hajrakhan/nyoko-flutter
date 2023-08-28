import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/common.dart';
import 'package:badges/badges.dart' as badges;

class NotificationTile extends StatefulWidget {
  final NotificationModel notification;
  const NotificationTile({super.key, required this.notification});

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> {
  bool readMore = false;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: widget.notification.read == true ? Colors.black : kAccentColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color:
                  widget.notification.read == true ? Colors.white : Colors.red,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: widget.notification.read == false
                  ? const Icon(
                      Icons.notifications,
                      color: Colors.white,
                    )
                  : const Icon(
                      Icons.notifications,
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
                  maxLines: readMore ? 10 : 3,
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
                    //         color: Colors.white,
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
    );
  }
}
