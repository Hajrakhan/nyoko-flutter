import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

Widget shimmerMessages(isWeb) => ListView.builder(
      itemCount: 7,
      itemBuilder: (context, index) {
        return MessageTileShimmer(
          isMe: index.isEven,
          isWeb: isWeb,
        );
      },
    );

class MessageTileShimmer extends StatelessWidget {
  final bool isMe;
  final bool isWeb;

  const MessageTileShimmer({Key? key, required this.isMe, required this.isWeb})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.white.withOpacity(0.2),
      highlightColor: Colors.white.withOpacity(0.4),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isMe) _buildShimmerCircle(),
            const SizedBox(width: 10),
            Container(
              width: isWeb
                  ? MediaQuery.of(context).size.width * 0.2
                  : MediaQuery.of(context).size.width * 0.6,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            const SizedBox(width: 10),
            if (isMe) _buildShimmerCircle(),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerCircle() {
    return Container(
      width: 20,
      height: 20,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }
}

// ... existing code ...