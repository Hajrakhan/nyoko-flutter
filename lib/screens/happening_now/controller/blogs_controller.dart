import 'package:get/get.dart';
import 'package:qap/backend/blogs.dart';
import 'package:qap/models/blog.dart';

class BlogsController extends GetxController {
  final BlogsService _blogsService = BlogsService();

  final RxList<Blog> blogs = <Blog>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxInt totalCount = 0.obs;
  final RxBool hasMore = true.obs;

  // Pagination
  int currentPage = 1;
  static const int pageSize = 20;
  String? searchQuery;

  @override
  void onInit() {
    super.onInit();
    fetchBlogs();
  }

  Future<void> fetchBlogs({bool refresh = false}) async {
    try {
      if (refresh) {
        currentPage = 1;
        blogs.clear();
        hasMore.value = true;
      }

      isLoading.value = true;
      error.value = '';

      final response = await _blogsService.getBlogs(
        page: currentPage,
        pageSize: pageSize,
        search: searchQuery,
      );

      if (refresh) {
        blogs.value = response.blogs;
      } else {
        blogs.addAll(response.blogs);
      }

      totalCount.value = response.count;
      hasMore.value = response.next != null && response.next!.isNotEmpty;
    } catch (e) {
      error.value = 'Failed to load blogs: ${e.toString()}';
      if (refresh) {
        blogs.clear();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!isLoading.value && hasMore.value) {
      currentPage++;
      await fetchBlogs();
    }
  }

  void setSearchQuery(String query) {
    searchQuery = query.isEmpty ? null : query;
    fetchBlogs(refresh: true);
  }

  Future<Blog?> getBlogDetails(int blogId) async {
    try {
      return await _blogsService.getBlogById(blogId);
    } catch (e) {
      error.value = 'Failed to load blog details: ${e.toString()}';
      return null;
    }
  }
}
