import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

class MessageTile extends StatelessWidget {
  final String message;
  final bool isMe;
  final String profileImageUrl;
  final String time;
  final bool isRead;
  const MessageTile({
    super.key,
    required this.message,
    required this.isMe,
    required this.time,
    required this.profileImageUrl,
    required this.isRead,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoContextMenu(
      enableHapticFeedback: true,
      actions: <Widget>[
        CupertinoContextMenuAction(
          child: const Text('Copy'),
          onPressed: () {
            // Implement copy functionality here
            Navigator.pop(context);
          },
        ),
        CupertinoContextMenuAction(
          onPressed: () {
            // Implement delete functionality here
            Navigator.pop(context);
          },
          isDestructiveAction: true,
          child: const Text('Delete'),
        ),
      ],
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        // ignore: sort_child_properties_last
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isMe && profileImageUrl != '')
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage(profileImageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                color: !isMe ? ColorConsts.kCardsColor : Colors.black,
                borderRadius: isMe
                    ? const BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                        bottomLeft: Radius.circular(15),
                      )
                    : const BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                        bottomRight: Radius.circular(15),
                      ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                children: [
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.6,
                    ),
                    child: Text(
                      message,
                      softWrap: true,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      !isMe
                          ? const SizedBox()
                          : Icon(
                              isRead ? Icons.done_all : Icons.done,
                              color: Colors.grey[400],
                              size: 12,
                            ),
                      const SizedBox(width: 5),
                      Text(
                        time,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (isMe && profileImageUrl != '')
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage(profileImageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: isMe
              ? const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  bottomLeft: Radius.circular(15),
                )
              : const BorderRadius.only(
                  topRight: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                ),
        ),
      ),
    );
  }
}
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 10),
//       // ignore: sort_child_properties_last
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         mainAxisAlignment:
//             isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
//         children: [
//           if (!isMe && profileImageUrl != '')
//             Container(
//               width: 20,
//               height: 20,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 image: DecorationImage(
//                   image: NetworkImage(profileImageUrl),
//                   fit: BoxFit.cover,
//                 ),
//               ),
//             ),
//           const SizedBox(width: 10),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//             decoration: BoxDecoration(
//               color:ColorConsts.!isMe ? kCardsColor : Colors.black,
//               borderRadius: isMe
//                   ? const BorderRadius.only(
//                       topLeft: Radius.circular(15),
//                       topRight: Radius.circular(15),
//                       bottomLeft: Radius.circular(15),
//                     )
//                   : const BorderRadius.only(
//                       topLeft: Radius.circular(15),
//                       topRight: Radius.circular(15),
//                       bottomRight: Radius.circular(15),
//                     ),
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               mainAxisAlignment: MainAxisAlignment.start,
//               crossAxisAlignment:
//                   isMe ? CrossAxisAlignment.start : CrossAxisAlignment.end,
//               children: [
//                 Container(
//                   constraints: BoxConstraints(
//                     maxWidth: MediaQuery.of(context).size.width * 0.6,
//                   ),
//                   child: Text(
//                     message,
//                     softWrap: true,
//                     style: const TextStyle(
//                       color:Colors.white,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Row(
//                   children: [
//                     Icon(
//                       Icons.done_all,
//                       color:Colors.grey[400],
//                       size: 12,
//                     ),
//                     const SizedBox(width: 5),
//                     Text(
//                       time,
//                       style: TextStyle(
//                         color:Colors.grey[400],
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 10),
//           if (isMe && profileImageUrl != '')
//             Container(
//               width: 20,
//               height: 20,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 image: DecorationImage(
//                   image: NetworkImage(profileImageUrl),
//                   fit: BoxFit.cover,
//                 ),
//               ),
//             ),
//         ],
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//       decoration: BoxDecoration(
//         color:Colors.transparent,
//         borderRadius: isMe
//             ? const BorderRadius.only(
//                 topLeft: Radius.circular(15),
//                 bottomLeft: Radius.circular(15),
//               )
//             : const BorderRadius.only(
//                 topRight: Radius.circular(15),
//                 bottomRight: Radius.circular(15),
//               ),
//       ),
//     );
//   }
// }
