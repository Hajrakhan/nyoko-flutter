import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../Utils/consts/color_consts.dart';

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
            color: ColorConsts.kBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: ColorConsts.kBackgroundColor.withOpacity(0.8),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onSwitch,
                child: Container(
                  height: 40,
                  width: 130,
                  decoration: BoxDecoration(
                    color: ColorConsts.kBackgroundColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ColorConsts.kTextColor.withOpacity(0.15),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: ColorConsts.kBackgroundColor.withOpacity(0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isMap ? Icons.location_on_outlined : CupertinoIcons.map,
                        size: 22,
                        color: ColorConsts.kTextColor,
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Text(
                        isMap ? "Locations" : "Map",
                        style: const TextStyle(
                          color: ColorConsts.kTextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      )
                    ],
                  ),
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
