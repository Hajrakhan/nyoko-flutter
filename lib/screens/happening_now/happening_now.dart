import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/screens/common-widgets/appbar-with-notification.dart';
import 'package:qap/screens/happening_now/tabs/blog_tabs.dart';
import 'package:qap/screens/happening_now/tabs/events_tab.dart';

class HappeningNowScreen extends StatefulWidget {
  const HappeningNowScreen({super.key});

  @override
  State<HappeningNowScreen> createState() => _HappeningNowScreenState();
}

class _HappeningNowScreenState extends State<HappeningNowScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.index = 0;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWithNotification(context),
      backgroundColor: ColorConsts.kBackgroundColor,
      body: Column(
        children: [
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white54,
              tabs: [
                Tab(
                  height: 44.h,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.article_rounded,
                        size: 18.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text('Blogs'),
                    ],
                  ),
                ),
                Tab(
                  height: 44.h,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.event,
                        size: 18.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text('Events'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 0: Blogs
                const BlogTabs(),
                // Tab 1: Events
                const EventsScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
