import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/models/location_collection.dart';
import 'package:qap/screens/map-screens/controller/map_controller.dart';
import 'package:qap/screens/map-screens/widgets/location_card.dart';
import 'package:qap/screens/saved-locations/collection_detail_screen.dart';
import 'package:qap/screens/saved-locations/controller/saved_locations_controller.dart';
import 'package:qap/splash/auth_controller.dart';

class SavedLocationsScreen extends StatefulWidget {
  const SavedLocationsScreen({super.key});

  @override
  State<SavedLocationsScreen> createState() => _SavedLocationsScreenState();
}

class _SavedLocationsScreenState extends State<SavedLocationsScreen> {
  final SavedLocationsController savedController =
      Get.find<SavedLocationsController>();
  final AuthController authController = Get.find<AuthController>();
  final MapController mapController = Get.put(MapController());
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    mapController.fetchRecomededMapLocations();
    savedController.loadCollections();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: RefreshIndicator(
          color: Colors.white,
          onRefresh: () async {
            await Future.wait([
              savedController.refreshCollections(),
              mapController.fetchRecomededMapLocations(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                SizedBox(height: 24.h),
                _buildCollectionsSection(),
                SizedBox(height: 32.h),
                _buildRecommendedSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Saved',
              style: AppStyles.h20Bold(color: Colors.white).copyWith(
                fontSize: 28.sp,
              ),
            ),
            SizedBox(height: 6.h),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.7,
              child: Text(
                'Organize locations just like Instagram collections.',
                maxLines: 2,
                style: AppStyles.h10SemiBold(color: Colors.white60),
              ),
            )
          ],
        ),
        Obx(() => authController.isLoggedIn.value
            ? IconButton(
                onPressed: () => _showCollectionDialog(),
                icon: const Icon(Icons.add, color: Colors.white),
              )
            : const SizedBox.shrink()),
      ],
    );
  }

  Widget _buildCollectionsSection() {
    return Obx(
      () {
        if (!authController.isLoggedIn.value) {
          return _LoginPrompt(onLogin: () {
            GoRouter.of(context).go('/${AppRoutes.loginScreen}');
          });
        }

        if (savedController.collectionsLoading.value &&
            savedController.collections.isEmpty) {
          return const _CollectionsPlaceholder();
        }

        final collections = savedController.collections;
        if (collections.isEmpty) {
          return _EmptyCollections(onCreate: _showCollectionDialog);
        }

        final totalSaved = collections.fold<int>(
            0, (sum, col) => sum + col.savedLocationsCount);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${collections.length} collections • $totalSaved saved',
              style: AppStyles.smallBody(Colors.white60),
            ),
            SizedBox(height: 16.h),
            _CollectionsGrid(
              collections: collections,
              getPreview: (id) =>
                  savedController.collectionPreviews[id] ?? const [],
              onTap: (collection) {
                print("dsdaada");
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            CollectionDetailScreen(collection: collection)));
              },
              onRename: (collection) =>
                  _showCollectionDialog(collection: collection),
              onDelete: (collection) => _confirmDelete(collection),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecommendedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recommended for you',
          style: AppStyles.h20Bold(color: Colors.white),
        ),
        SizedBox(height: 12.h),
        Obx(() {
          if (mapController.mapRecomendedLoading.value) {
            return SizedBox(
              height: 220.h,
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          final items = mapController.recomendedLocations.value.locations;
          if (items == null || items.isEmpty) {
            return const _RecommendationEmptyState();
          }

          return Column(
            children: items
                .map(
                  (location) => Padding(
                    padding: EdgeInsets.only(bottom: 16.h),
                    child: LocationCard(
                      location: location,
                      onTap: () => GoRouter.of(context).go(
                        '/${AppRoutes.savedLocationScreen}/location/${location.slug}',
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        }),
      ],
    );
  }

  Future<void> _showCollectionDialog({LocationCollection? collection}) async {
    _nameController.text = collection?.name ?? '';
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: ColorConsts.kCardsColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
          title:
              Text(collection == null ? 'New collection' : 'Rename collection'),
          content: Form(
            key: _formKey,
            child: TextFormField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Collection name'),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Name is required';
                if (text.toLowerCase() == 'saved') {
                  return '“saved” is reserved for the default collection';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            Obx(() => TextButton(
                  onPressed: savedController.collectionMutationInProgress.value
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          try {
                            if (collection == null) {
                              await savedController
                                  .createCollection(_nameController.text);
                            } else {
                              await savedController.renameCollection(
                                  collection.id, _nameController.text);
                            }
                            if (context.mounted) Navigator.pop(context);
                          } catch (_) {}
                        },
                  child: savedController.collectionMutationInProgress.value
                      ? SizedBox(
                          height: 16.w,
                          width: 16.w,
                          child:
                              const CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(collection == null ? 'Create' : 'Save'),
                )),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(LocationCollection collection) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ColorConsts.kCardsColor,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
        title: const Text('Delete collection'),
        content: const Text(
            'This removes the collection but not the locations inside.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          Obx(() => TextButton(
                onPressed: savedController.collectionMutationInProgress.value
                    ? null
                    : () => Navigator.pop(context, true),
                child: savedController.collectionMutationInProgress.value
                    ? SizedBox(
                        height: 16.w,
                        width: 16.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Delete'),
              )),
        ],
      ),
    );
    if (confirmed == true) {
      await savedController.deleteCollection(collection.id);
    }
  }
}

class _CollectionsGrid extends StatelessWidget {
  final List<LocationCollection> collections;
  final List<String> Function(int id) getPreview;
  final void Function(LocationCollection) onTap;
  final void Function(LocationCollection) onRename;
  final void Function(LocationCollection) onDelete;

  const _CollectionsGrid({
    required this.collections,
    required this.getPreview,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 1100
        ? 4
        : width > 800
            ? 3
            : 2;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 0.78,
      ),
      itemCount: collections.length,
      itemBuilder: (context, index) {
        final collection = collections[index];
        final previews = getPreview(collection.id);
        return _CollectionCard(
          collection: collection,
          previewUrls: previews,
          onTap: () => onTap(collection),
          onMenu: collection.isDefault
              ? null
              : () => _showMenu(
                    context,
                    onRename: () => onRename(collection),
                    onDelete: () => onDelete(collection),
                  ),
        );
      },
    );
  }

  void _showMenu(
    BuildContext context, {
    required VoidCallback onRename,
    required VoidCallback onDelete,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ColorConsts.kCardsColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.white),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(context);
                onRename();
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.delete_outline, color: Colors.redAccent),
              title: const Text('Delete'),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  final LocationCollection collection;
  final List<String> previewUrls;
  final VoidCallback onTap;
  final VoidCallback? onMenu;

  const _CollectionCard({
    required this.collection,
    required this.previewUrls,
    required this.onTap,
    this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        print("njbhvgcfx");
        onTap();
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: Colors.white12),
        ),
        padding: EdgeInsets.all(12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _CollectionPreview(urls: previewUrls),
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    collection.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.bodyBold(color: Colors.white),
                  ),
                ),
                if (onMenu != null)
                  IconButton(
                    onPressed: onMenu,
                    icon: const Icon(Icons.more_horiz, color: Colors.white70),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            SizedBox(height: 4.h),
            Text(
              '${collection.savedLocationsCount} locations',
              style: AppStyles.smallBody(Colors.white54),
            ),
            if (collection.isDefault) ...[
              SizedBox(height: 4.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  'Default',
                  style: AppStyles.smallBody(Colors.white70).copyWith(
                    fontSize: 11.sp,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CollectionPreview extends StatelessWidget {
  final List<String> urls;
  const _CollectionPreview({required this.urls});

  @override
  Widget build(BuildContext context) {
    // Always show 4 images in a 2x2 grid
    final displayUrls = List<String?>.generate(4, (index) {
      return index < urls.length ? urls[index] : null;
    });

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: 2.w, bottom: 2.h),
                    child: _buildImageOrPlaceholder(displayUrls[0], 0),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 2.w, bottom: 2.h),
                    child: _buildImageOrPlaceholder(displayUrls[1], 1),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: 2.w, top: 2.h),
                    child: _buildImageOrPlaceholder(displayUrls[2], 2),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 2.w, top: 2.h),
                    child: _buildImageOrPlaceholder(displayUrls[3], 3),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageOrPlaceholder(String? url, int index) {
    if (url == null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(index == 0 ? 12.r : 0),
            topRight: Radius.circular(index == 1 ? 12.r : 0),
            bottomLeft: Radius.circular(index == 2 ? 12.r : 0),
            bottomRight: Radius.circular(index == 3 ? 12.r : 0),
          ),
        ),
        child: Center(
          child: Icon(
            Icons.image_outlined,
            color: Colors.white.withValues(alpha: 0.25),
            size: 28.sp,
          ),
        ),
      );
    }
    return _buildImage(url, index);
  }

  Widget _buildImage(String url, int index) {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(index == 0 ? 12.r : 0),
        topRight: Radius.circular(index == 1 ? 12.r : 0),
        bottomLeft: Radius.circular(index == 2 ? 12.r : 0),
        bottomRight: Radius.circular(index == 3 ? 12.r : 0),
      ),
      child: Container(
        color: Colors.white.withValues(alpha: 0.05),
        child: CachedNetworkImage(
          imageUrl: url,
          height: 200,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: Colors.white.withValues(alpha: 0.05),
            child: Center(
              child: SizedBox(
                width: 20.w,
                height: 20.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.white.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: Colors.white.withValues(alpha: 0.08),
            child: Icon(
              Icons.broken_image_outlined,
              color: Colors.white.withValues(alpha: 0.3),
              size: 24.sp,
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionsPlaceholder extends StatelessWidget {
  const _CollectionsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 0.78,
      ),
      itemCount: 4,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(24.r),
        ),
      ),
    );
  }
}

class _EmptyCollections extends StatelessWidget {
  final VoidCallback onCreate;
  const _EmptyCollections({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 20.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.bookmark_border, color: Colors.white54, size: 36),
          SizedBox(height: 16.h),
          Text(
            'Organize the spots you love',
            style: AppStyles.h20Bold(color: Colors.white),
          ),
          SizedBox(height: 8.h),
          Text(
            'Tap the button above or hold the bookmark on a location to start a collection.',
            style: AppStyles.smallBody(Colors.white60),
          ),
          SizedBox(height: 20.h),
          OutlinedButton(
            onPressed: onCreate,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white30),
            ),
            child: const Text('Create collection'),
          ),
        ],
      ),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  final VoidCallback onLogin;
  const _LoginPrompt({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 20.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_outline, color: Colors.white54, size: 36),
          SizedBox(height: 16.h),
          Text(
            'Sign in to save locations',
            style: AppStyles.h20Bold(color: Colors.white),
          ),
          SizedBox(height: 8.h),
          Text(
            'Log in to build collections and keep them synced across devices.',
            style: AppStyles.smallBody(Colors.white60),
          ),
          SizedBox(height: 20.h),
          ElevatedButton(
            onPressed: onLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }
}

class _RecommendationEmptyState extends StatelessWidget {
  const _RecommendationEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 20.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        children: [
          const Icon(Icons.explore_outlined, color: Colors.white54, size: 36),
          SizedBox(height: 12.h),
          Text(
            'No recommendations yet',
            style: AppStyles.h20Bold(color: Colors.white),
          ),
          SizedBox(height: 8.h),
          Text(
            'Complete your interests to see curated places for you.',
            textAlign: TextAlign.center,
            style: AppStyles.smallBody(Colors.white60),
          ),
        ],
      ),
    );
  }
}
