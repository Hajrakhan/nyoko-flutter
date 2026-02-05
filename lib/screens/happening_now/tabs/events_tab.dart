import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/models/event.dart';
import 'package:qap/screens/happening_now/controller/events_controller.dart';
import 'package:shimmer/shimmer.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _HappeningNowState();
}

class _HappeningNowState extends State<EventsScreen> {
  final EventsController controller = Get.put(EventsController());
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    // Debounce search
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_searchController.text == controller.searchQuery.value) {
        controller.setSearchQuery(_searchController.text);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'Happening Now',
          style: AppStyles.headingSemiBold(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: Column(
        children: [
          // _buildSearchAndFilters(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.events.isEmpty) {
                return _buildLoadingState();
              }

              if (controller.error.value.isNotEmpty &&
                  controller.events.isEmpty) {
                return _buildErrorState();
              }

              if (controller.events.isEmpty) {
                return _buildEmptyState();
              }

              return RefreshIndicator(
                onRefresh: () => controller.fetchEvents(),
                color: Colors.white,
                backgroundColor: Colors.grey[900],
                child: ListView.builder(
                  controller: _scrollController,
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  itemCount: controller.events.length,
                  itemBuilder: (context, index) {
                    return _buildEventCard(controller.events[index]);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      color: Colors.black,
      child: Column(
        children: [
          // Search bar
          TextField(
            controller: _searchController,
            style: TextStyle(color: Colors.white, fontSize: 14.sp),
            decoration: InputDecoration(
              hintText: 'Search events...',
              hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14.sp),
              prefixIcon:
                  Icon(Icons.search, color: Colors.grey[600], size: 20.sp),
              filled: true,
              fillColor: Colors.grey[900],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            ),
          ),
          SizedBox(height: 12.h),
          // Filter chips
          // Obx(() => SingleChildScrollView(
          //       scrollDirection: Axis.horizontal,
          //       child: Row(
          //         children: [
          //           _buildFilterChip(
          //             label: 'Upcoming Only',
          //             isSelected: controller.upcomingOnly.value,
          //             onTap: () => controller.toggleUpcomingOnly(),
          //           ),
          //           SizedBox(width: 8.w),
          //           _buildFilterChip(
          //             label: 'Near Me',
          //             isSelected: controller.useNearMe.value,
          //             onTap: () => controller.toggleNearMe(),
          //           ),
          //           if (controller.selectedLocationId.value.isNotEmpty ||
          //               controller.searchQuery.value.isNotEmpty)
          //             SizedBox(width: 8.w),
          //           if (controller.selectedLocationId.value.isNotEmpty ||
          //               controller.searchQuery.value.isNotEmpty)
          //             _buildFilterChip(
          //               label: 'Clear Filters',
          //               isSelected: false,
          //               onTap: () => controller.clearFilters(),
          //               icon: Icons.clear,
          //             ),
          //         ],
          //       ),
          //     )),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? ColorConsts.blueColor : Colors.grey[900],
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? ColorConsts.blueColor : Colors.grey[700]!,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 16.sp),
              SizedBox(width: 4.w),
            ],
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(Event event) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('h:mm a');
    final imageUrl = event.coverImage?.file ?? event.image?.url;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event image
          if (imageUrl != null && imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                width: double.infinity,
                height: 200.h,
                fit: BoxFit.cover,
                placeholder: (context, url) => Shimmer.fromColors(
                  baseColor: Colors.grey[800]!,
                  highlightColor: Colors.grey[700]!,
                  child: Container(
                    width: double.infinity,
                    height: 200.h,
                    color: Colors.grey[800],
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  width: double.infinity,
                  height: 200.h,
                  color: Colors.grey[800],
                  child:
                      Icon(Icons.event, color: Colors.grey[600], size: 48.sp),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  event.title,
                  style: AppStyles.bodyBold(color: Colors.white),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8.h),
                // Location
                if (event.location != null)
                  Row(
                    children: [
                      Icon(Icons.location_on,
                          color: Colors.grey[400], size: 16.sp),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          event.location!.name,
                          style: AppStyles.body(color: Colors.grey[400]!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                SizedBox(height: 8.h),
                // Date and time
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        color: Colors.grey[400], size: 16.sp),
                    SizedBox(width: 4.w),
                    Text(
                      '${dateFormat.format(event.startDate)} • ${timeFormat.format(event.startDate)}',
                      style: AppStyles.body(color: Colors.grey[400]!),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                // Ticket info
                Row(
                  children: [
                    if (event.ticketPrice != null) ...[
                      Icon(Icons.local_offer,
                          color: Colors.grey[400], size: 16.sp),
                      SizedBox(width: 4.w),
                      Text(
                        '\$${event.ticketPrice}',
                        style: AppStyles.body(color: Colors.grey[400]!),
                      ),
                      SizedBox(width: 16.w),
                    ],
                    if (event.ticketsAvailable != null) ...[
                      Icon(Icons.people, color: Colors.grey[400], size: 16.sp),
                      SizedBox(width: 4.w),
                      Text(
                        '${event.ticketsAvailable} available',
                        style: AppStyles.body(color: Colors.grey[400]!),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 12.h),
                // Status badges
                Row(
                  children: [
                    if (event.isSoldOut)
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          'Sold Out',
                          style: TextStyle(
                            color: Colors.red[300],
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (event.isSoldOut) SizedBox(width: 8.w),
                    if (event.isUpcoming)
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          'Upcoming',
                          style: TextStyle(
                            color: Colors.green[300],
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (event.distanceKm != null) ...[
                      if (event.isUpcoming || event.isSoldOut)
                        SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          '${event.distanceKm!.toStringAsFixed(1)} km away',
                          style: TextStyle(
                            color: Colors.blue[300],
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[800]!,
          highlightColor: Colors.grey[700]!,
          child: Container(
            margin: EdgeInsets.only(bottom: 16.h),
            height: 300.h,
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 64.sp),
            SizedBox(height: 16.h),
            Text(
              'Error Loading Events',
              style: AppStyles.headingSemiBold(color: Colors.white),
            ),
            SizedBox(height: 8.h),
            Text(
              controller.error.value,
              style: AppStyles.body(color: Colors.grey[400]!),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () => controller.fetchEvents(),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConsts.blueColor,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              ),
              child: Text(
                'Retry',
                style: AppStyles.bodyBold(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, color: Colors.grey[600], size: 64.sp),
            SizedBox(height: 16.h),
            Text(
              'No Events Found',
              style: AppStyles.headingSemiBold(color: Colors.white),
            ),
            SizedBox(height: 8.h),
            Text(
              'Try adjusting your filters or search query',
              style: AppStyles.body(color: Colors.grey[400]!),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () => controller.clearFilters(),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConsts.blueColor,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              ),
              child: Text(
                'Clear Filters',
                style: AppStyles.bodyBold(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
