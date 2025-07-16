import 'package:flutter/material.dart';
import '../../Utils/consts/color_consts.dart';

class ExploreAppBar extends StatelessWidget {
  final int selectedSegment; // 0: Map, 1: List
  final VoidCallback onSwitch;
  final int totalLocations;
  final String city;

  const ExploreAppBar({
    Key? key,
    required this.selectedSegment,
    required this.onSwitch,
    required this.totalLocations,
    required this.city,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isMap = selectedSegment == 0;
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(51),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 56,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: ColorConsts.kBackgroundColor.withOpacity(0.8),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 8),
              IconButton.outlined(
                style: TextButton.styleFrom(
                  foregroundColor: ColorConsts.kTextColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onSwitch,
                icon: Icon(
                  isMap ? Icons.list : Icons.map_rounded,
                  size: 22,
                  color: ColorConsts.kTextColor,
                ),
              ),
              const Spacer(),
              Text(
                city,
                style: const TextStyle(
                  color: ColorConsts.kTextColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Text(
                  '$totalLocations locations',
                  style: const TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
