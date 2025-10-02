import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/backend/feed-service.dart';
import 'package:nyoko/screens/location/screen/location.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/screens/common-widgets/appbar-with-notification.dart';
// import 'package:nyoko/Utils/functions/api_manager.dart';
// import 'package:nyoko/Utils/functions/auth_service.dart';
import 'package:nyoko/Utils/consts/env_file.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<HomeScreen> {
  final RefreshController _refreshController = RefreshController();
  final ScrollController _scrollController = ScrollController();

  List<FeedItem> feedItems = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  String? error;

  // Pagination
  int currentPage = 1;
  bool hasNext = false;
  int totalCount = 0;
  static const int pageSize = 20;

  @override
  void initState() {
    super.initState();
    _fetchFeed();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _fetchFeed({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        currentPage = 1;
        feedItems.clear();
        error = null;
      });
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await FeedService().getFeed(
        page: currentPage,
        pageSize: pageSize,
      );

      setState(() {
        if (refresh) {
          feedItems = response!.results;
        } else {
          feedItems.addAll(response!.results);
        }

        currentPage = response.currentPage;
        hasNext = response.hasNext;
        totalCount = response.totalCount;
        error = null;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
      _refreshController.refreshCompleted();
    }
  }

  Future<void> _loadMore() async {
    if (isLoadingMore || !hasNext) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final response = await FeedService().getFeed(
        page: currentPage + 1,
        pageSize: pageSize,
      );

      setState(() {
        feedItems.addAll(response!.results);
        currentPage = response.currentPage;
        hasNext = response.hasNext;
        totalCount = response.totalCount;
      });
    } catch (e) {
      // Handle error silently for load more
    } finally {
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  void _onRefresh() {
    _fetchFeed(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConsts.kBackgroundColor,
      appBar: appBarWithNotification(context),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading && feedItems.isEmpty) {
      return _buildLoadingState();
    }

    if (error != null && feedItems.isEmpty) {
      return _buildErrorState();
    }

    return SmartRefresher(
      controller: _refreshController,
      onRefresh: _onRefresh,
      enablePullDown: true,
      enablePullUp: false, // We handle infinite scroll manually
      header: const WaterDropHeader(
        // backgroundColor: ColorConsts.kCardsColor,
        waterDropColor: ColorConsts.blueColor,
      ),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: _buildFeedGrid(),
          ),
          if (isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: CircularProgressIndicator(
                    color: ColorConsts.blueColor,
                  ),
                ),
              ),
            ),
          if (!hasNext && feedItems.isNotEmpty)
            SliverToBoxAdapter(
              child: _buildEndOfFeed(),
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
          const CircularProgressIndicator(
            color: ColorConsts.blueColor,
          ),
          const SizedBox(height: 16),
          Text(
            "Loading feed...",
            style: AppStyles.body(color: ColorConsts.kBodyTextColor),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: ColorConsts.kCancelButtonColor,
            ),
            const SizedBox(height: 16),
            Text(
              error ?? "Failed to load feed",
              style: AppStyles.body(color: ColorConsts.kCancelButtonColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _fetchFeed(refresh: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConsts.blueColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Retry",
                style: AppStyles.bodyBold(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedGrid() {
    if (feedItems.isEmpty && !isLoading) {
      return SliverToBoxAdapter(
        child: _buildEmptyState(),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: FeedItemWidget(item: feedItems[index]));
        },
        childCount: feedItems.length,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(
                Icons.photo_library_outlined,
                size: 40,
                color: ColorConsts.kBodyTextColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "No photos yet",
              style: AppStyles.h20Bold(),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                "Be the first to share amazing photos! Check back later for new content from our community.",
                style: AppStyles.body(color: ColorConsts.kBodyTextColor),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _onRefresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConsts.blueColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Refresh Feed",
                style: AppStyles.bodyBold(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEndOfFeed() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            "You've reached the end of the feed",
            style: AppStyles.body(color: ColorConsts.kBodyTextColor),
          ),
          const SizedBox(height: 4),
          Text(
            "Showing $totalCount photos",
            style: AppStyles.h10(
                color: ColorConsts.kBodyTextColor.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }
}

class FeedItemWidget extends StatefulWidget {
  final FeedItem item;

  const FeedItemWidget({super.key, required this.item});

  @override
  State<FeedItemWidget> createState() => _FeedItemWidgetState();
}

class _FeedItemWidgetState extends State<FeedItemWidget> {
  late bool isBookmarked;

  @override
  void initState() {
    super.initState();
    isBookmarked = widget.item.isBookmarked ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ColorConsts.kCardsColor.withOpacity(0.2),
        ),
      ),
      child: InkWell(
          onTap: () {
            GoRouter.of(context)
                .push("/home/location/${widget.item.location?.slug}");
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image with bookmark
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: _buildImage(),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 8),
                    _buildFooter(),
                  ],
                ),
              ),
            ],
          )),
    );
  }

  Widget _buildImage() {
    return Stack(
      children: [
        CachedNetworkImage(
          imageUrl: widget.item.image?.file ?? "",
          width: double.infinity,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            height: 200,
            color: ColorConsts.kCardsColor,
            child: const Center(
              child: CircularProgressIndicator(
                color: ColorConsts.blueColor,
                strokeWidth: 2,
              ),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            height: 200,
            color: ColorConsts.kCardsColor,
            child: const Center(
              child: Icon(
                Icons.error_outline,
                color: ColorConsts.kCancelButtonColor,
              ),
            ),
          ),
        ),
        // Container(
        //   height: 200,
        //   color: ColorConsts.kCardsColor,
        //   child: const Center(
        //     child: Icon(
        //       Icons.error_outline,
        //       color: ColorConsts.kCancelButtonColor,
        //     ),
        //   ),
        // ),
        // Bookmark Icon
        if (Get.find<AuthController>().isLoggedIn.value == true)
          Positioned(
              top: 8,
              right: 8,
              child: InkWell(
                onTap: () async {
                  setState(() {
                    isBookmarked = !isBookmarked;
                  });
                  int status = await FeedService()
                      .bookmarkFeedItem(widget.item.id, widget.item.type.name);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isBookmarked ? Icons.favorite : Icons.favorite_border,
                    color: isBookmarked ? Colors.red : Colors.white,
                    size: 20,
                  ),
                ),
              )),
      ],
    );
  }

  Widget _buildHeader() {
    // keep your same code here...
    return Row(
      children: [
        if (widget.item.user != null) ...[
          CircleAvatar(
            radius: 12,
            backgroundColor: ColorConsts.kCardsColor,
            backgroundImage: widget.item.user!.profilePhoto.isNotEmpty
                ? CachedNetworkImageProvider(widget.item.user!.profilePhoto)
                : null,
            child: widget.item.user!.profilePhoto.isEmpty
                ? Icon(Icons.person,
                    size: 16, color: ColorConsts.kBodyTextColor)
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "${widget.item.user!.firstName} ${widget.item.user!.lastName}",
              style:
                  AppStyles.h10Bold(color: ColorConsts.kHeadingsAndLogosColor),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ] else if (widget.item.location != null) ...[
          const Icon(Icons.location_on,
              size: 16, color: ColorConsts.kBodyTextColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.item.location!.name,
              style:
                  AppStyles.h10Bold(color: ColorConsts.kHeadingsAndLogosColor),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        Icon(
          _getFooterIcon(),
          size: 12,
          color: ColorConsts.kBodyTextColor,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            _getFooterText(),
            style: AppStyles.h10(
              color: ColorConsts.kBodyTextColor.withOpacity(0.7),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  IconData _getFooterIcon() {
    switch (widget.item.type) {
      case FeedItemType.new_image:
      case FeedItemType.featured_image:
        return Icons.update;
      case FeedItemType.approved_submission:
        return Icons.location_on;
      case FeedItemType.new_location:
        return Icons.add_location;
      default:
        return Icons.info_outline;
    }
  }

  String _getFooterText() {
    switch (widget.item.type) {
      case FeedItemType.new_image:
      case FeedItemType.featured_image:
        return widget.item.title;
      case FeedItemType.approved_submission:
        return widget.item.location?.name ?? "Location";
      case FeedItemType.new_location:
        return "New Location Added";
      default:
        return widget.item.description;
    }
  }
}

// Models
class FeedImage {
  final int id;
  final String file;
  final String thumbnail;
  final String type;
  final bool featured;
  final List<String> tags;
  final String dateCreated;

  FeedImage({
    required this.id,
    required this.file,
    required this.thumbnail,
    required this.type,
    required this.featured,
    required this.tags,
    required this.dateCreated,
  });

  factory FeedImage.fromJson(Map<String, dynamic> json) {
    return FeedImage(
      id: json['id'] ?? 0,
      file: json['file'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      type: json['type'] ?? '',
      featured: json['featured'] ?? false,
      tags: List<String>.from(json['tags'] ?? []),
      dateCreated: json['date_created'] ?? '',
    );
  }
}

class FeedUser {
  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String profilePhoto;

  FeedUser({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.profilePhoto,
  });

  factory FeedUser.fromJson(Map<String, dynamic> json) {
    return FeedUser(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      profilePhoto: json['profile_photo'] ?? '',
    );
  }
}

class FeedLocation {
  final int id;
  final String name;
  final String slug;

  final String address;
  final String description;
  final String latitude;
  final String longitude;
  final bool liked;

  FeedLocation(
      {required this.slug,
      required this.id,
      required this.name,
      required this.address,
      required this.description,
      required this.latitude,
      required this.longitude,
      required this.liked});

  factory FeedLocation.fromJson(Map<String, dynamic> json) {
    return FeedLocation(
      slug: json['slug'] ?? '',
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      description: json['description'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      liked: json['liked'] ?? false,
    );
  }
}

class FeedSubmission {
  final int id;
  final String status;

  FeedSubmission({
    required this.id,
    required this.status,
  });

  factory FeedSubmission.fromJson(Map<String, dynamic> json) {
    return FeedSubmission(
      id: json['id'] ?? 0,
      status: json['status'] ?? '',
    );
  }
}

enum FeedItemType {
  new_image,
  approved_submission,
  new_location,
  featured_image
}

class FeedItem {
  final String id;
  final FeedItemType type;
  final String title;
  final String description;
  final FeedImage? image;
  final FeedUser? user;
  final String dateCreated;
  final Map<String, dynamic> metadata;
  final FeedLocation? location;
  final FeedSubmission? submission;
  bool? isBookmarked;

  FeedItem(
      {required this.id,
      required this.type,
      required this.title,
      required this.description,
      this.image,
      this.user,
      required this.dateCreated,
      required this.metadata,
      this.location,
      this.submission,
      this.isBookmarked});

  factory FeedItem.fromJson(Map<String, dynamic> json) {
    return FeedItem(
      id: json['id']?.toString() ?? '',
      isBookmarked: json['is_bookmarked'] ?? false,
      type: _parseFeedItemType(json['type']),
      title: json['title'] ?? '',

      description: json['description'] ?? '',
      image: json['image'] != null ? FeedImage.fromJson(json['image']) : null,
      user: json['user'] != null ? FeedUser.fromJson(json['user']) : null,
      dateCreated: json['date_created'] ?? '',
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
      location: json['location'] != null
          ? FeedLocation.fromJson(json['location'])
          : null,
      // submission: json['submission'] != null
      //     ? FeedSubmission.fromJson(json['submission'])
      //     : null,
    );
  }

  static FeedItemType _parseFeedItemType(String? type) {
    switch (type) {
      case 'new_image':
        return FeedItemType.new_image;
      case 'approved_submission':
        return FeedItemType.approved_submission;
      case 'new_location':
        return FeedItemType.new_location;
      case 'featured_image':
        return FeedItemType.featured_image;
      default:
        return FeedItemType.new_image;
    }
  }
}

class FeedResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<FeedItem> results;
  final Map<String, dynamic>? statistics;
  final Map<String, dynamic>? feedSummary;

  FeedResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
    this.statistics,
    this.feedSummary,
  });

  factory FeedResponse.fromJson(Map<String, dynamic> json) {
    return FeedResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List<dynamic>?)
              ?.map((item) => FeedItem.fromJson(item))
              .toList() ??
          [],
      statistics: json['statistics'] != null
          ? Map<String, dynamic>.from(json['statistics'])
          : null,
      // feedSummary: json['feed_summary'] != null
      //     ? Map<String, dynamic>.from(json['feed_summary'])
      //     : null,
    );
  }

  int get currentPage {
    if (previous == null) return 1;
    final uri = Uri.parse(previous!);
    final pageParam = uri.queryParameters['page'];
    return pageParam != null ? int.parse(pageParam) + 1 : 1;
  }

  bool get hasNext => next != null;
  int get totalCount => count;
}

// Service
