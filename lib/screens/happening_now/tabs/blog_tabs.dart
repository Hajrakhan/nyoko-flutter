import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/models/blog.dart';
import 'package:qap/screens/happening_now/controller/blogs_controller.dart';
import 'package:qap/screens/happening_now/screens/blog_detail_screen.dart';
import 'package:shimmer/shimmer.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class BlogTabs extends StatefulWidget {
  const BlogTabs({super.key});

  @override
  State<BlogTabs> createState() => _BlogTabsState();
}

class _BlogTabsState extends State<BlogTabs> {
  final BlogsController controller = Get.put(BlogsController());
  final TextEditingController _searchController = TextEditingController();
  final RefreshController _refreshController = RefreshController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _scrollController.addListener(_onScroll);
  }

  void _onSearchChanged() {
    // Debounce search
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_searchController.text == controller.searchQuery) {
        controller.setSearchQuery(_searchController.text);
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      controller.loadMore();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _refreshController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // _buildSearchBar(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.blogs.isEmpty) {
                return _buildLoadingState();
              }

              if (controller.error.value.isNotEmpty &&
                  controller.blogs.isEmpty) {
                return _buildErrorState();
              }

              if (controller.blogs.isEmpty) {
                return _buildEmptyState();
              }

              return SmartRefresher(
                controller: _refreshController,
                onRefresh: () async {
                  await controller.fetchBlogs(refresh: true);
                  _refreshController.refreshCompleted();
                },
                enablePullDown: true,
                enablePullUp: controller.hasMore.value,
                onLoading: () async {
                  await controller.loadMore();
                  _refreshController.loadComplete();
                },
                child: ListView.builder(
                  controller: _scrollController,
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  itemCount: controller.blogs.length,
                  itemBuilder: (context, index) {
                    return _buildBlogCard(controller.blogs[index]);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      color: Colors.black,
      child: TextField(
        controller: _searchController,
        style: TextStyle(color: Colors.white, fontSize: 14.sp),
        decoration: InputDecoration(
          hintText: 'Search blogs...',
          hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14.sp),
          prefixIcon: Icon(Icons.search, color: Colors.grey[600], size: 20.sp),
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
    );
  }

  Widget _buildBlogCard(Blog blog) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final imageUrl = blog.featuredImage?.file;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BlogDetailScreen(blogId: blog.id),
          ),
        );
      },
      child: Container(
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
            // Featured image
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
                    child: Icon(Icons.article,
                        color: Colors.grey[600], size: 48.sp),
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
                    blog.title,
                    style: AppStyles.bodyBold(color: Colors.white),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8.h),
                  // Description preview
                  Text(
                    blog.description.replaceAll(RegExp(r'[#*\[\]]'), '').trim(),
                    style: AppStyles.body(color: Colors.grey[400]!),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 12.h),
                  // Date
                  Row(
                    children: [
                      Icon(Icons.calendar_today,
                          color: Colors.grey[500], size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        dateFormat.format(blog.createdAt),
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12.sp,
                        ),
                      ),
                      if (blog.sections.isNotEmpty) ...[
                        SizedBox(width: 16.w),
                        Icon(Icons.article,
                            color: Colors.grey[500], size: 14.sp),
                        SizedBox(width: 4.w),
                        Text(
                          '${blog.sections.length} section${blog.sections.length > 1 ? 's' : ''}',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12.sp,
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
              'Error Loading Blogs',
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
              onPressed: () => controller.fetchBlogs(refresh: true),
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
            Icon(Icons.article_outlined, color: Colors.grey[600], size: 64.sp),
            SizedBox(height: 16.h),
            Text(
              'No Blogs Found',
              style: AppStyles.headingSemiBold(color: Colors.white),
            ),
            SizedBox(height: 8.h),
            Text(
              'Try adjusting your search query',
              style: AppStyles.body(color: Colors.grey[400]!),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
