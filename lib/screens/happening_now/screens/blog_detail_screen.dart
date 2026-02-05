import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/models/blog.dart';
import 'package:qap/screens/happening_now/controller/blogs_controller.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

class BlogDetailScreen extends StatefulWidget {
  final int blogId;

  const BlogDetailScreen({super.key, required this.blogId});

  @override
  State<BlogDetailScreen> createState() => _BlogDetailScreenState();
}

class _BlogDetailScreenState extends State<BlogDetailScreen> {
  final BlogsController controller = Get.find<BlogsController>();
  Blog? blog;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadBlog();
  }

  Future<void> _loadBlog() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final blogData = await controller.getBlogDetails(widget.blogId);
      if (blogData != null) {
        setState(() {
          blog = blogData;
          isLoading = false;
        });
      } else {
        setState(() {
          error = 'Failed to load blog';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Error loading blog: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  Future<void> _shareBlog() async {
    if (blog == null) return;

    try {
      final baseUrl = kIsWeb ? Uri.base.origin : 'https://qpcdoha.com';
      final blogUrl = '$baseUrl/blogs/${blog!.id}';

      final box = context.findRenderObject() as RenderBox?;

      final result = await Share.shareUri(
        Uri.parse(blogUrl),
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );

      if (result.status == ShareResultStatus.success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Blog link shared successfully'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share blog: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'Blog',
          style: AppStyles.headingSemiBold(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        actions: [
          if (blog != null)
            IconButton(
              icon: const Icon(Icons.share, color: Colors.white),
              onPressed: _shareBlog,
            ),
        ],
      ),
      body: isLoading
          ? _buildLoadingState()
          : error != null
              ? _buildErrorState()
              : blog == null
                  ? _buildEmptyState()
                  : _buildBlogContent(),
    );
  }

  Widget _buildBlogContent() {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final imageUrl = blog!.featuredImage?.file;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Featured image
          if (imageUrl != null && imageUrl.isNotEmpty)
            CachedNetworkImage(
              imageUrl: imageUrl,
              width: double.infinity,
              height: 250.h,
              fit: BoxFit.cover,
              placeholder: (context, url) => Shimmer.fromColors(
                baseColor: Colors.grey[800]!,
                highlightColor: Colors.grey[700]!,
                child: Container(
                  width: double.infinity,
                  height: 250.h,
                  color: Colors.grey[800],
                ),
              ),
              errorWidget: (context, url, error) => Container(
                width: double.infinity,
                height: 250.h,
                color: Colors.grey[800],
                child:
                    Icon(Icons.article, color: Colors.grey[600], size: 48.sp),
              ),
            ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  blog!.title,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 12.h),
                // Date
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        color: Colors.grey[500], size: 16.sp),
                    SizedBox(width: 6.w),
                    Text(
                      dateFormat.format(blog!.createdAt),
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                // Main description with markdown
                MarkdownBody(
                  data: blog!.description,
                  styleSheet: MarkdownStyleSheet(
                    p: TextStyle(
                        color: Colors.white, fontSize: 15.sp, height: 1.6),
                    h1: TextStyle(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold),
                    h2: TextStyle(
                        color: Colors.white,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold),
                    h3: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold),
                    strong: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                    em: TextStyle(
                        color: Colors.white, fontStyle: FontStyle.italic),
                    // listBullet: TextStyle(color: Colors.white),
                    a: TextStyle(color: ColorConsts.blueColor),
                    listBullet: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp, // 👈 increase this
                      fontWeight: FontWeight.bold,
                    ),

                    listIndent: 24,
                    listBulletPadding: EdgeInsets.only(right: 8),
                  ),
                ),
                // Sections
                if (blog!.sections.isNotEmpty) ...[
                  SizedBox(height: 32.h),
                  ...blog!.sections.map((section) => _buildSection(section)),
                ],
                SizedBox(height: 24.h),
                // Footer
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: Colors.grey[500], size: 16.sp),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          'Published: ${dateFormat.format(blog!.createdAt)}',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BlogSection section) {
    return Padding(
      padding: EdgeInsets.only(bottom: 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title
          Text(
            section.title,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16.h),
          // Section image
          if (section.image != null && section.image!.file.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: CachedNetworkImage(
                imageUrl: section.image!.file,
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
                      Icon(Icons.image, color: Colors.grey[600], size: 32.sp),
                ),
              ),
            ),
          if (section.image != null && section.image!.file.isNotEmpty)
            SizedBox(height: 16.h),
          // Section description with markdown
          MarkdownBody(
            data: section.description,
            styleSheet: MarkdownStyleSheet(
              p: TextStyle(color: Colors.white70, fontSize: 15.sp, height: 1.6),
              h1: TextStyle(
                  color: Colors.white,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold),
              h2: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold),
              h3: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold),
              strong:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              em: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
              listBullet: TextStyle(color: Colors.white70),
              a: TextStyle(color: ColorConsts.blueColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: ColorConsts.blueColor),
          SizedBox(height: 16.h),
          Text(
            'Loading blog...',
            style: AppStyles.body(color: Colors.grey[400]!),
          ),
        ],
      ),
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
              'Error Loading Blog',
              style: AppStyles.headingSemiBold(color: Colors.white),
            ),
            SizedBox(height: 8.h),
            Text(
              error ?? 'Unknown error',
              style: AppStyles.body(color: Colors.grey[400]!),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: _loadBlog,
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
              'Blog Not Found',
              style: AppStyles.headingSemiBold(color: Colors.white),
            ),
            SizedBox(height: 8.h),
            Text(
              'The blog you\'re looking for doesn\'t exist',
              style: AppStyles.body(color: Colors.grey[400]!),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
