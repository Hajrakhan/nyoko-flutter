import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qap/backend/analytics.dart';
import 'package:qap/backend/feed-service.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import 'package:localstorage/localstorage.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/screens/common-widgets/appbar-with-notification.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final RefreshController _refreshController = RefreshController();
  final ScrollController _scrollController = ScrollController();
  final LocalStorage _storage = LocalStorage('feedCache');

  List<FeedItem> feedItems = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  String? error;

  // View mode state
  bool isGridView = true;
  int selectedItemIndex = 0;

  // Pagination
  int currentPage = 1;
  bool hasNext = false;
  int totalCount = 0;
  static const int pageSize = 20;
  int? _loadingPage; // Track which page is currently being loaded

  // Cache configuration
  static const String _cacheKey = 'feed_data';
  static const String _cacheTimestampKey = 'feed_timestamp';
  static const Duration _cacheValidDuration =
      Duration(minutes: 10); // Cache for 5 minutes

  @override
  void initState() {
    super.initState();
    _loadFeedFromCacheOrFetch();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _loadFeedFromCacheOrFetch() async {
    // Try to load from cache first
    final cachedResponse = await _getCachedFeedResponse();
    if (cachedResponse != null && _isCacheValid()) {
      setState(() {
        feedItems = cachedResponse.results;
        currentPage = 1; // Always start from page 1 when loading from cache
        // Only allow next page if cached page has full 20 items
        hasNext = cachedResponse.results.length == pageSize;
        totalCount = cachedResponse.totalCount;
        isLoading = false;
        _loadingPage = null;
        isLoadingMore = false;
      });

      // Fetch fresh data in background if cache is getting old
      // Only refresh page 1, don't interfere with pagination
      if (_isCacheStale()) {
        _refreshPageOneInBackground();
      }
    } else {
      // No valid cache, fetch from API
      _fetchFeed(refresh: false, useCache: false);
    }
  }

  Future<void> _refreshPageOneInBackground() async {
    // Silently refresh page 1 in background without affecting pagination state
    // Wait a bit to avoid interfering with initial load
    await Future.delayed(const Duration(seconds: 1));

    try {
      // Only refresh if still on page 1 and not loading more
      if (!mounted ||
          isLoadingMore ||
          currentPage != 1 ||
          feedItems.length > pageSize) {
        return;
      }

      final response = await FeedService().getFeed(
        page: 1,
        pageSize: pageSize,
      );

      // Double-check we're still on page 1 before updating
      if (!mounted ||
          isLoadingMore ||
          currentPage != 1 ||
          feedItems.length > pageSize) {
        return;
      }

      setState(() {
        feedItems = response!.results;
        // Only allow next page if current page has full 20 items
        hasNext = response.results.length == pageSize;
        totalCount = response.totalCount;
      });
      await _saveFeedToCache(response!);
    } catch (e) {
      // Silently fail background refresh
    }
  }

  FeedResponse? _getCachedFeedResponse() {
    try {
      final cachedJson = _storage.getItem(_cacheKey);
      if (cachedJson != null && cachedJson is Map<String, dynamic>) {
        return FeedResponse.fromJson(cachedJson);
      }
    } catch (e) {
      print('Error loading cached feed: $e');
    }
    return null;
  }

  bool _isCacheValid() {
    try {
      final timestamp = _storage.getItem(_cacheTimestampKey) as int?;
      if (timestamp == null) return false;

      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final now = DateTime.now();
      return now.difference(cacheTime) < _cacheValidDuration;
    } catch (e) {
      return false;
    }
  }

  bool _isCacheStale() {
    try {
      final timestamp = _storage.getItem(_cacheTimestampKey) as int?;
      if (timestamp == null) return true;

      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final now = DateTime.now();
      // Consider cache stale if older than 3 minutes (refresh in background)
      return now.difference(cacheTime) > const Duration(minutes: 3);
    } catch (e) {
      return true;
    }
  }

  Future<void> _saveFeedToCache(FeedResponse response) async {
    try {
      final jsonMap = {
        'count': response.count,
        'next': response.next,
        'previous': response.previous,
        'results': response.results.map((item) {
          final itemMap = <String, dynamic>{
            'id': item.id,
            'type': item.type.name,
            'title': item.title,
            'description': item.description,
            'date_created': item.dateCreated,
            'metadata': item.metadata,
            'is_bookmarked': item.isBookmarked,
          };

          if (item.image != null) {
            itemMap['image'] = {
              'id': item.image!.id,
              'file': item.image!.file,
              'thumbnail': item.image!.thumbnail,
              'type': item.image!.type,
              'featured': item.image!.featured,
              'tags': item.image!.tags,
              'date_created': item.image!.dateCreated,
            };
          }

          if (item.user != null) {
            itemMap['user'] = {
              'id': item.user!.id,
              'username': item.user!.username,
              'first_name': item.user!.firstName,
              'last_name': item.user!.lastName,
              'email': item.user!.email,
              'profile_photo': item.user!.profilePhoto,
            };
          }

          if (item.location != null) {
            itemMap['location'] = {
              'id': item.location!.id,
              'name': item.location!.name,
              'slug': item.location!.slug,
              'address': item.location!.address,
              'description': item.location!.description,
              'latitude': item.location!.latitude,
              'longitude': item.location!.longitude,
              'liked': item.location!.liked,
            };
          }

          if (item.video != null) {
            itemMap['video'] = {
              'id': item.video!.id,
              'title': item.video!.title,
              'description': item.video!.description,
              'duration': item.video!.duration,
              'file_size': item.video!.fileSize,
              'metadata': item.video!.metadata,
              'views_count': item.video!.viewsCount,
              'location': item.video!.location,
              'location_id': item.video!.locationId,
              'location_name': item.video!.locationName,
              'is_active': item.video!.isActive,
              'date_created': item.video!.dateCreated,
              'video_url': item.video!.videoUrl,
              'video_file': item.video!.videoFile,
              'thumbnail': item.video!.thumbnail,
              'thumbnail_url': item.video!.thumbnailUrl,
            };
          }

          return itemMap;
        }).toList(),
      };

      await _storage.setItem(_cacheKey, jsonMap);
      await _storage.setItem(
          _cacheTimestampKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      print('Error saving feed to cache: $e');
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Prevent multiple simultaneous calls
    if (isLoadingMore || !hasNext || _loadingPage != null) return;

    // Only trigger if we're near the bottom
    if (!_scrollController.hasClients) return;

    // Don't load more if we don't have enough items yet
    if (feedItems.length < pageSize) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    // Only trigger if we're within 200px of the bottom
    if (maxScroll > 0 && currentScroll >= maxScroll - 200) {
      _loadMore();
    }
  }

  Future<void> _fetchFeed({bool refresh = false, bool useCache = true}) async {
    if (refresh) {
      setState(() {
        currentPage = 1;
        feedItems.clear();
        error = null;
        hasNext = false;
        _loadingPage = null;
        isLoadingMore = false;
      });
    }

    // Only show loading if we don't have cached data to show
    if (feedItems.isEmpty || !useCache) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final pageToFetch = refresh ? 1 : currentPage;
      final response = await FeedService().getFeed(
        page: pageToFetch,
        pageSize: pageSize,
      );

      setState(() {
        if (refresh) {
          feedItems = response!.results;
          currentPage = 1;
          _loadingPage = null;
          isLoadingMore = false;
        } else {
          feedItems.addAll(response!.results);
          currentPage = pageToFetch;
        }

        // Only allow next page if current page has full 20 items
        hasNext = response!.results.length == pageSize;
        totalCount = response.totalCount;
        error = null;
      });

      // Save to cache (only for first page to avoid cache bloat)
      if (pageToFetch == 1 || refresh) {
        await _saveFeedToCache(response!);
      }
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
    // Triple-check guard to prevent race conditions
    if (isLoadingMore || !hasNext || _loadingPage != null) {
      return;
    }

    final nextPage = currentPage + 1;

    // Prevent loading the same page twice
    if (_loadingPage == nextPage) {
      return;
    }

    // Set flags synchronously BEFORE async operation to prevent multiple calls
    isLoadingMore = true;
    _loadingPage = nextPage;

    // Update UI immediately to show loading state
    if (mounted) {
      setState(() {});
    }

    try {
      print(
          '🔄 Loading page $nextPage (current: $currentPage, items: ${feedItems.length})');

      final response = await FeedService().getFeed(
        page: nextPage,
        pageSize: pageSize,
      );

      if (!mounted) {
        isLoadingMore = false;
        _loadingPage = null;
        return;
      }

      final resultsCount = response!.results.length;
      final shouldAllowNext = resultsCount == pageSize;

      setState(() {
        feedItems.addAll(response.results);
        currentPage = nextPage;
        // Only allow next page if current page has full 20 items
        hasNext = shouldAllowNext;
        totalCount = response.totalCount;
        isLoadingMore = false;
        _loadingPage = null;
      });

      print(
          '✅ Loaded page $nextPage: $resultsCount items. hasNext: $shouldAllowNext, total items: ${feedItems.length}');
    } catch (e) {
      print('❌ Error loading page $nextPage: $e');
      // Handle error silently for load more
      if (mounted) {
        setState(() {
          isLoadingMore = false;
          _loadingPage = null;
        });
      } else {
        isLoadingMore = false;
        _loadingPage = null;
      }
    }
  }

  void _onRefresh() {
    _fetchFeed(refresh: true);
    Analytics.trackCustomEvent('feed_refresh', 'other', metadata: {
      'feed_items': feedItems.length,
      'total_count': totalCount,
      'current_page': currentPage,
      'has_next': hasNext,
    });
  }

  @override
  Widget build(BuildContext context) {
    PreferredSizeWidget? appBar;
    if (isGridView) {
      appBar = appBarWithNotification(context);
    } else {
      appBar = _buildFeedViewAppBar();
    }

    return Scaffold(
      backgroundColor: ColorConsts.kBackgroundColor,
      appBar: appBar,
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

    if (isGridView) {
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
              padding: const EdgeInsets.symmetric(vertical: 16),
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
    } else {
      return _buildFeedView();
    }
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

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 1.0,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return _buildGridItem(feedItems[index], index);
        },
        childCount: feedItems.length,
      ),
    );
  }

  Widget _buildGridItem(FeedItem item, int index) {
    final isVideo = item.type == FeedItemType.new_video;

    return GestureDetector(
      onTap: () {
        _openFullScreenViewer(index);
        Analytics.trackCustomEvent('feed_item_view', 'other', metadata: {
          'feed_item_id': item.id,
          'feed_item_type': item.type,
          'feed_item_image': item.image?.file,
          'feed_item_video': item.video?.thumbnailUrl,
          'feed_item_title': item.title,
          'feed_item_location': item.location?.name,
        });
      },
      child: Container(
        color: ColorConsts.kCardsColor,
        child: isVideo
            ? _buildVideoThumbnail(item)
            : CachedNetworkImage(
                imageUrl: item.image?.file ?? "",
                fit: BoxFit.cover,
                cacheKey: item.image?.file ?? "",
                maxWidthDiskCache: 1000,
                maxHeightDiskCache: 1000,
                memCacheWidth: 400,
                memCacheHeight: 400,
                fadeInDuration: const Duration(milliseconds: 150),
                placeholder: (context, url) => Container(
                  color: ColorConsts.kCardsColor,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: ColorConsts.blueColor,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: ColorConsts.kCardsColor,
                  child: const Center(
                    child: Icon(
                      Icons.error_outline,
                      color: ColorConsts.kCancelButtonColor,
                      size: 24,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  void _openFullScreenViewer(int initialIndex) {
    if (feedItems.isEmpty) return;
    final safeIndex =
        initialIndex.clamp(0, feedItems.length - 1).toInt(); // ensure bounds
    setState(() {
      isGridView = false;
      selectedItemIndex = safeIndex;
    });
  }

  void _backToGrid() {
    setState(() {
      isGridView = true;
    });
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

  PreferredSizeWidget _buildFeedViewAppBar() {
    return AppBar(
      backgroundColor: ColorConsts.kBackgroundColor,
      elevation: 0,
      leading: Container(
        child: InkWell(
          onTap: _backToGrid,
          child: const Icon(Icons.arrow_back_ios,
              size: 15, color: ColorConsts.kHeadingsAndLogosColor),
        ),
      ),
      titleSpacing: 0,
      title: Text(
        'Back to Grid',
        style: AppStyles.mediumSemiBoldBody(
            color: ColorConsts.kHeadingsAndLogosColor),
      ),
      centerTitle: false,
    );
  }

  Widget _buildFeedView() {
    if (feedItems.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        child: _buildEmptyState(),
      );
    }

    final targetIndex =
        selectedItemIndex.clamp(0, feedItems.length - 1).toInt();

    return ScrollablePositionedList.builder(
      initialScrollIndex: targetIndex,
      padding: const EdgeInsets.symmetric(vertical: 10),
      itemCount: feedItems.length,
      itemBuilder: (context, index) {
        final item = feedItems[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          child: FeedItemWidget(item: item),
        );
      },
    );
  }
}

Widget _buildVideoThumbnail(FeedItem item) {
  return Stack(
    fit: StackFit.expand,
    children: [
      // Thumbnail or placeholder
      item.image?.thumbnail.isNotEmpty == true
          ? CachedNetworkImage(
              imageUrl: item.image!.thumbnail,
              fit: BoxFit.cover,
              cacheKey: item.image!.thumbnail,
              maxWidthDiskCache: 800,
              maxHeightDiskCache: 800,
              memCacheWidth: 400,
              memCacheHeight: 400,
              fadeInDuration: const Duration(milliseconds: 150),
              errorWidget: (context, url, error) {
                return Container(
                  color: ColorConsts.kCardsColor,
                  child: const Icon(Icons.videocam,
                      color: Colors.white70, size: 40),
                );
              },
            )
          : item.video?.thumbnailUrl?.isNotEmpty == true
              ? CachedNetworkImage(
                  imageUrl: item.video!.thumbnailUrl ?? "",
                  fit: BoxFit.cover,
                  cacheKey: item.video!.thumbnailUrl,
                  maxWidthDiskCache: 800,
                  maxHeightDiskCache: 800,
                  memCacheWidth: 400,
                  memCacheHeight: 400,
                  fadeInDuration: const Duration(milliseconds: 150),
                  errorWidget: (context, url, error) {
                    return Container(
                      color: ColorConsts.kCardsColor,
                      child: const Icon(Icons.videocam,
                          color: Colors.white70, size: 40),
                    );
                  },
                )
              : Container(
                  color: ColorConsts.kCardsColor,
                  child: const Icon(Icons.videocam,
                      color: Colors.white70, size: 40),
                ),
      // Play button overlay
      Container(
        color: Colors.black26,
        child: const Center(
          child: Icon(
            Icons.play_circle_filled,
            color: Colors.white,
            size: 40,
          ),
        ),
      ),
      // Video indicator badge
      Positioned(
        top: 4,
        left: 4,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.videocam, color: Colors.white, size: 10),
              SizedBox(width: 4),
              Text(
                "VIDEO",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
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
            GoRouter.of(context).push(
                "/feed/location/${widget.item.location?.slug}?${widget.item.location?.address}");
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
    final isVideo = widget.item.type == FeedItemType.new_video;
    final video = widget.item.video;
    final videoUrl = video?.videoUrl;

    if (isVideo && video != null && videoUrl != null && videoUrl.isNotEmpty) {
      return GestureDetector(
          onTap: () {
            _showVideoPlayer(context, videoUrl,
                video.title.isNotEmpty ? video.title : widget.item.title);
          },
          child:
              Container(height: 220, child: _buildVideoThumbnail(widget.item)));
    }

    return Stack(
      children: [
        CachedNetworkImage(
          imageUrl: widget.item.image?.file ?? "",
          width: double.infinity,
          fit: BoxFit.cover,
          cacheKey: widget.item.image?.file ?? "",
          maxWidthDiskCache: 1200,
          maxHeightDiskCache: 1200,
          memCacheWidth: 600,
          memCacheHeight: 600,
          fadeInDuration: const Duration(milliseconds: 150),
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
                  await FeedService()
                      .bookmarkFeedItem(widget.item.id, widget.item.type.name);
                  Analytics.trackCustomEvent('feed_item_bookmark', 'other',
                      metadata: {
                        'feed_item_id': widget.item.id,
                        'feed_item_type': widget.item.type.name,
                        'is_bookmarked': isBookmarked,
                      });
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

  void _showVideoPlayer(BuildContext context, String videoUrl, String title) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _VideoPlayerScreen(
          videoUrl: videoUrl,
          title: title,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final user = widget.item.user;
    final location = widget.item.location;
    final primaryText = user != null
        ? "${user.firstName} ${user.lastName}"
        : (location?.name.isNotEmpty == true
            ? location!.name
            : widget.item.title);
    final subtitleText = location?.address.isNotEmpty == true
        ? location!.address
        : location?.name ?? widget.item.title;
    final dateLabel = _formatDateLabel(widget.item.dateCreated);

    return widget.item.type == FeedItemType.new_location
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: ColorConsts.kBodyTextColor.withOpacity(0.08),
                  ),
                ),
                child: Icon(
                  Icons.location_on,
                  size: 12.sp,
                  color: ColorConsts.kBodyTextColor,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.user == null
                          ? "New Location Added By Admin"
                          : "${widget.item.user?.firstName ?? ""} ${widget.item.user?.lastName ?? ""}",
                      style: AppStyles.h10Bold(
                        color: ColorConsts.kHeadingsAndLogosColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    if (subtitleText.isNotEmpty || dateLabel.isNotEmpty)
                      Row(
                        children: [
                          if (subtitleText.isNotEmpty)
                            Flexible(
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    size: 12.sp,
                                    color: ColorConsts.kBodyTextColor
                                        .withOpacity(0.7),
                                  ),
                                  SizedBox(width: 4.w),
                                  Expanded(
                                    child: Text(
                                      subtitleText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppStyles.h10(
                                        color: ColorConsts.kBodyTextColor
                                            .withOpacity(0.7),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              _buildTypeBadge(),
            ],
          )
        : InkWell(
            onTap: () {
              if (user != null) {
                GoRouter.of(context).push("/feed/users-profile/${user.id}");
              } else if (location?.slug.isNotEmpty == true) {
                GoRouter.of(context).push("/feed/location/${location!.slug}");
              }
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18.r,
                  backgroundColor: ColorConsts.kCardsColor,
                  backgroundImage: user?.profilePhoto.isNotEmpty == true
                      ? CachedNetworkImageProvider(user!.profilePhoto)
                      : null,
                  child: user == null || user.profilePhoto.isEmpty
                      ? Icon(
                          Icons.person,
                          size: 18.sp,
                          color: ColorConsts.kBodyTextColor,
                        )
                      : null,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        primaryText,
                        style: AppStyles.h10Bold(
                          color: ColorConsts.kHeadingsAndLogosColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      if (subtitleText.isNotEmpty || dateLabel.isNotEmpty)
                        Row(
                          children: [
                            if (subtitleText.isNotEmpty)
                              Flexible(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 12.sp,
                                      color: ColorConsts.kBodyTextColor
                                          .withOpacity(0.7),
                                    ),
                                    SizedBox(width: 4.w),
                                    Expanded(
                                      child: Text(
                                        subtitleText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppStyles.h10(
                                          color: ColorConsts.kBodyTextColor
                                              .withOpacity(0.7),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                _buildTypeBadge(),
              ],
            ),
          );
  }

  Widget _buildFooter() {
    final description = widget.item.description.trim();
    final locationName = widget.item.location?.name ?? '';
    final dateLabel = _formatDateLabel(widget.item.dateCreated);
    final chips = <Widget>[
      if (locationName.isNotEmpty)
        _buildMetaChip(
          icon: Icons.place_outlined,
          label: locationName,
        ),
      if (dateLabel.isNotEmpty)
        _buildMetaChip(
          icon: Icons.access_time,
          label: dateLabel,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (description.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Text(
              description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.h10(
                color: ColorConsts.kBodyTextColor.withOpacity(0.9),
              ),
            ),
          ),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: chips,
        ),
      ],
    );
  }

  Widget _buildTypeBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: _feedTypeColor().withOpacity(0.15),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        _getFeedTypeLabel(),
        style: AppStyles.h10Bold(color: _feedTypeColor()),
      ),
    );
  }

  Widget _buildMetaChip({required IconData icon, required String label}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: ColorConsts.kBodyTextColor.withOpacity(0.08),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12.sp,
            color: ColorConsts.kBodyTextColor.withOpacity(0.8),
          ),
          SizedBox(width: 4.w),
          Text(
            label.length > 40 ? label.substring(0, 40) + "..." : label,
            style: AppStyles.h10(
              color: ColorConsts.kHeadingsAndLogosColor,
            ),
          ),
        ],
      ),
    );
  }

  String _getFeedTypeLabel() {
    switch (widget.item.type) {
      case FeedItemType.new_image:
        return "New Image";
      case FeedItemType.featured_image:
        return "Featured";
      case FeedItemType.approved_submission:
        return "Approved";
      case FeedItemType.new_video:
        return "New Video";
      case FeedItemType.new_location:
        return "New Location";
    }
  }

  Color _feedTypeColor() {
    switch (widget.item.type) {
      case FeedItemType.new_image:
        return ColorConsts.blueColor;
      case FeedItemType.featured_image:
        return const Color(0xFFFFAA00);
      case FeedItemType.approved_submission:
        return const Color(0xFF4CAF50);
      case FeedItemType.new_video:
        return const Color(0xFF4CAF50);
      case FeedItemType.new_location:
        return const Color(0xFFEC407A);
    }
  }

  String _formatDateLabel(String rawDate) {
    if (rawDate.isEmpty) return '';
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return '';

    final now = DateTime.now();
    final difference = now.difference(parsed);

    if (difference.inDays >= 7) {
      return DateFormat('MMM d, yyyy').format(parsed);
    } else if (difference.inDays >= 1) {
      return "${difference.inDays}d ago";
    } else if (difference.inHours >= 1) {
      return "${difference.inHours}h ago";
    } else if (difference.inMinutes >= 1) {
      return "${difference.inMinutes}m ago";
    }
    return "Just now";
  }
}

// Video Player Screen
class _VideoPlayerScreen extends StatefulWidget {
  final String videoUrl;
  final String title;

  const _VideoPlayerScreen({
    required this.videoUrl,
    required this.title,
  });

  @override
  State<_VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<_VideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      // For S3 signed URLs, we don't need Authorization headers
      // The signature is already in the URL query parameters
      // Check if it's an S3 URL or a stream endpoint
      final isS3Url = widget.videoUrl.contains('s3.') ||
          widget.videoUrl.contains('amazonaws.com');

      Map<String, String> headers = {};

      // Only add Authorization header if it's NOT an S3 signed URL
      if (!isS3Url) {
        final LocalStorage storage = LocalStorage('nyoko');
        final token = storage.getItem('token');
        if (token != null) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      print("Initializing video with URL: ${widget.videoUrl}");
      print("Is S3 URL: $isS3Url");

      // Create controller with or without headers
      if (headers.isNotEmpty) {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoUrl),
          httpHeaders: headers,
        );
      } else {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoUrl),
        );
      }

      await _controller!.initialize();

      print("Video initialized successfully");

      setState(() {
        _isInitialized = true;
        _isLoading = false;
        _isPlaying = _controller!.value.isPlaying;
      });

      _controller!.addListener(() {
        if (mounted) {
          setState(() {
            _isPlaying = _controller!.value.isPlaying;
          });
        }
      });
    } catch (e, stackTrace) {
      print("Video initialization error: $e");
      print("Stack trace: $stackTrace");
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load video: ${e.toString()}';
      });
    }
  }

  void _togglePlayPause() {
    if (_controller == null || !_isInitialized) return;

    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _errorMessage = null;
                          });
                          _initializeVideo();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _isInitialized && _controller != null
                  ? Center(
                      child: AspectRatio(
                        aspectRatio: _controller!.value.aspectRatio,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(_controller!),
                            GestureDetector(
                              onTap: _togglePlayPause,
                              child: Container(
                                color: Colors.transparent,
                                child: _isPlaying
                                    ? const SizedBox.shrink()
                                    : const Icon(
                                        Icons.play_circle_filled,
                                        color: Colors.white,
                                        size: 80,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
    );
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

class FeedVideo {
  final int id;
  final String title;
  final String description;
  final double duration;
  final int fileSize;
  final Map<String, dynamic> metadata;
  final int viewsCount;
  final int location;
  final int locationId;
  final String locationName;
  final bool isActive;
  final String dateCreated;
  final String? videoUrl;
  final String? videoFile;
  final String? thumbnail;
  final String? thumbnailUrl;

  FeedVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.duration,
    required this.fileSize,
    required this.metadata,
    required this.viewsCount,
    required this.location,
    required this.locationId,
    required this.locationName,
    required this.isActive,
    required this.dateCreated,
    this.thumbnail,
    this.thumbnailUrl,
    this.videoUrl,
    this.videoFile,
  });

  factory FeedVideo.fromJson(Map<String, dynamic> json) {
    // Extract video URL from direct field or metadata
    String? videoUrl;
    if (json['video_url'] != null) {
      videoUrl = json['video_url'] as String?;
    } else if (json['metadata'] != null && json['metadata'] is Map) {
      final metadata = json['metadata'] as Map<String, dynamic>;
      videoUrl =
          metadata['video_url'] as String? ?? metadata['videoUrl'] as String?;
    }

    return FeedVideo(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      duration: (json['duration'] ?? 0).toDouble(),
      fileSize: json['file_size'] ?? 0,
      metadata: json['metadata'] ?? {},
      viewsCount: json['views_count'] ?? 0,
      location: json['location'] ?? 0,
      locationId: json['location_id'] ?? 0,
      locationName: json['location_name'] ?? '',
      isActive: json['is_active'] ?? false,
      dateCreated: json['date_created'] ?? '',
      videoUrl: videoUrl,
      videoFile: json['video_file'] as String?,
      thumbnail: json['thumbnail'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? '',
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
  final double latitude;
  final double longitude;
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
      latitude:
          double.tryParse(json['latitude'].toString()) ?? json['latitude'],
      longitude:
          double.tryParse(json['longitude'].toString()) ?? json['longitude'],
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
  featured_image,
  new_video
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
  final FeedVideo? video;

  FeedItem(
      {required this.id,
      required this.type,
      required this.title,
      required this.description,
      this.image,
      this.user,
      required this.dateCreated,
      required this.metadata,
      this.video,
      this.location,
      this.submission,
      this.isBookmarked});

  factory FeedItem.fromJson(Map<String, dynamic> json) {
    return FeedItem(
      id: json['id']?.toString() ?? '',
      isBookmarked: json['is_bookmarked'] ?? false,
      type: _parseFeedItemType(json['type']),
      title: json['title'] ?? '',
      video: json['video'] != null ? FeedVideo.fromJson(json['video']) : null,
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
      case 'new_video':
        return FeedItemType.new_video;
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
