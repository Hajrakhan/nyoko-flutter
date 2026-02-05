import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/screens/common-widgets/appbar-with-notification.dart';
import 'package:qap/screens/explore/tabs/feed-screen.dart';
import 'package:qap/screens/explore/tabs/list_view_locations.dart';
import 'package:qap/screens/map-screens/controller/map_controller.dart';
import 'package:qap/screens/map-screens/map_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final MapController mapController = Get.put(MapController());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.index = 0;
    _tabController.addListener(_onTabChanged);
    if (!mapController.showMap.value) {
      mapController.showMap.value = true;
    }
    mapController.getFilteredCatagories();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      // Update map controller state based on tab
      if (_tabController.index == 1) {
        // Map tab - show map view
        mapController.showMap.value = true;
        mapController.selectedSegment = 0;
      } else if (_tabController.index == 2) {
        // List tab - show list view
        mapController.showMap.value = true;
        mapController.selectedSegment = 1;
      }
      // Tab 0 (Explore/Feed) doesn't need map controller changes
    }
    if (_tabController.index == 0 || _tabController.index == 1) {
      // mapController.mapLocations.clear();
      // mapController.searchController.value.text = "";
      // mapController.showMap.value = true;
      // mapController.mapSearchLocations.clear();
      // mapController.selectedLocation = null;
      // mapController.selectedCategoryId.value = "";
      // mapController.selectedMood.value = "";
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: appBarWithNotification(context),
      backgroundColor: ColorConsts.kBackgroundColor,
      body: Column(
        children: [
          // Custom styled tab bar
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
                        Icons.map_rounded,
                        size: 18.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text('Map'),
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
                        Icons.list,
                        size: 18.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text('List'),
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
                        Icons.grid_view_rounded,
                        size: 18.sp,
                      ),
                      Text('Explore'),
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
                MapScreen(),
                ListViewScreen(),
                const FeedScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Wrapper widget that shows HomeScreenMap with forced view mode
class _MapTabWrapper extends StatefulWidget {
  final bool forceMapView; // true for map, false for list

  const _MapTabWrapper({required this.forceMapView});

  @override
  State<_MapTabWrapper> createState() => _MapTabWrapperState();
}

class _MapTabWrapperState extends State<_MapTabWrapper> {
  final MapController mapController = Get.find<MapController>();

  @override
  void initState() {
    super.initState();
    // Force the view mode
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mapController.showMap.value = true;
      mapController.selectedSegment = widget.forceMapView ? 0 : 1;
    });
  }

  @override
  void didUpdateWidget(_MapTabWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.forceMapView != widget.forceMapView) {
      // Update view when tab changes
      mapController.selectedSegment = widget.forceMapView ? 0 : 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use HomeScreenMap but it will respect the selectedSegment
    return MapScreen();
  }
}
