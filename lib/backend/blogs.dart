import 'dart:convert';
import 'package:qap/Utils/functions/api.dart';
import 'package:qap/models/blog.dart';

class BlogsService {
  /// List all blogs (public endpoint)
  /// Query Parameters: page, page_size, search
  Future<BlogsResponse> getBlogs({
    int page = 1,
    int pageSize = 20,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'page_size': pageSize.toString(),
      };
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final queryString =
          '?${queryParams.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';

      final response = await ApiWrapper.get(
        '/blogs/$queryString',
        isauthenticated: false,
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return BlogsResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch blogs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching blogs: $e');
    }
  }

  /// Get blog details by ID
  Future<Blog> getBlogById(int blogId) async {
    try {
      final response = await ApiWrapper.get(
        '/blogs/$blogId/',
        isauthenticated: false,
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return Blog.fromJson(data);
      } else {
        throw Exception('Failed to fetch blog: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching blog: $e');
    }
  }
}
