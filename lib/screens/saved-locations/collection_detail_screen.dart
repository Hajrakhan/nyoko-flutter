import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/models/location_collection.dart';
import 'package:qap/models/portfolio-images.dart';
import 'package:qap/screens/saved-locations/controller/saved_locations_controller.dart';
import 'package:qap/backend/analytics.dart';

class CollectionDetailScreen extends StatefulWidget {
  final LocationCollection collection;

  const CollectionDetailScreen({super.key, required this.collection});

  @override
  State<CollectionDetailScreen> createState() => _CollectionDetailScreenState();
}

class _CollectionDetailScreenState extends State<CollectionDetailScreen> {
  final SavedLocationsController controller =
      Get.find<SavedLocationsController>();
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Analytics.trackPageView('/collection-detail', 'Collection Detail');
    Analytics.trackCustomEvent('collection_detail_view', 'other', metadata: {
      'collection_id': widget.collection.id,
      'collection_name': widget.collection.name,
      'location_count': widget.collection.savedLocationsCount,
      'is_default': widget.collection.isDefault,
    });
    if (!controller.hasLoadedCollection(widget.collection.id)) {
      controller.loadCollectionLocations(widget.collection.id, refresh: true);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConsts.kBackgroundColor,
      appBar: AppBar(
        title: Text(widget.collection.name),
        actions: [
          if (!widget.collection.isDefault)
            PopupMenuButton<String>(
              color: Colors.black,
              onSelected: (value) {
                if (value == 'rename') {
                  Analytics.trackCustomEvent('collection_detail_menu_rename_click', 'profile', metadata: {
                    'collection_id': widget.collection.id,
                    'source': 'menu',
                  });
                  _showRenameDialog();
                } else if (value == 'delete') {
                  Analytics.trackCustomEvent('collection_detail_menu_delete_click', 'profile', metadata: {
                    'collection_id': widget.collection.id,
                    'source': 'menu',
                  });
                  _confirmDelete();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'rename',
                  child: Text('Rename'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ],
            ),
        ],
      ),
      body: Obx(() {
        final items = controller.collectionItems[widget.collection.id] ?? [];
        final isLoading =
            controller.collectionLoading[widget.collection.id] ?? false;
        if (isLoading && items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (items.isEmpty) {
          return _EmptyCollectionState(
            isDefault: widget.collection.isDefault,
          );
        }
        return RefreshIndicator(
          onRefresh: () {
            Analytics.trackCustomEvent('collection_detail_refresh', 'other', metadata: {
              'collection_id': widget.collection.id,
              'source': 'pull_to_refresh',
            });
            return controller
                .loadCollectionLocations(widget.collection.id, refresh: true);
          },
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.pixels >=
                      notification.metrics.maxScrollExtent - 120 &&
                  controller.canLoadMore(widget.collection.id) &&
                  !(controller.collectionLoading[widget.collection.id] ??
                      false)) {
                controller.loadCollectionLocations(widget.collection.id);
              }
              return false;
            },
            child: GridView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: 0.8,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _SavedLocationTile(
                  item: item,
                  onTap: () {
                    Analytics.trackCustomEvent('collection_location_tap', 'navigation', metadata: {
                      'collection_id': widget.collection.id,
                      'collection_name': widget.collection.name,
                      'location_id': item.location.id,
                      'location_name': item.location.name,
                      'location_slug': item.location.slug,
                    });
                    GoRouter.of(context).go(
                      '/${AppRoutes.savedLocationScreen}/location/${item.location.slug}?place_id=${item.location.googlePlacesId}',
                    );
                  },
                  onLongPress: () => _confirmUnsave(item, context),
                );
              },
            ),
          ),
        );
      }),
    );
  }

  Future<void> _showRenameDialog() async {
    Analytics.trackCustomEvent('collection_rename_dialog_open', 'profile', metadata: {
      'collection_id': widget.collection.id,
      'collection_name': widget.collection.name,
      'source': 'collection_detail',
    });
    _nameController.text = widget.collection.name;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: ColorConsts.kCardsColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
          title: const Text('Rename collection'),
          content: TextField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Collection name'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Analytics.trackCustomEvent('collection_rename_dialog_cancel', 'profile', metadata: {
                  'collection_id': widget.collection.id,
                  'source': 'collection_detail',
                });
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            Obx(() => TextButton(
                  onPressed: controller.collectionMutationInProgress.value
                      ? null
                      : () async {
                          await controller.renameCollection(
                              widget.collection.id, _nameController.text);
                          Analytics.trackCustomEvent('collection_rename_success', 'profile', metadata: {
                            'collection_id': widget.collection.id,
                            'old_name': widget.collection.name,
                            'new_name': _nameController.text.trim(),
                            'source': 'collection_detail',
                          });
                          if (context.mounted) Navigator.pop(context);
                        },
                  child: controller.collectionMutationInProgress.value
                      ? SizedBox(
                          height: 16.w,
                          width: 16.w,
                          child:
                              const CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                )),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete() async {
    Analytics.trackCustomEvent('collection_delete_dialog_open', 'profile', metadata: {
      'collection_id': widget.collection.id,
      'collection_name': widget.collection.name,
      'source': 'collection_detail',
    });
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ColorConsts.kCardsColor,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
        title: const Text('Delete collection'),
        content: const Text(
            'This will remove the collection but not delete the locations.'),
        actions: [
          TextButton(
            onPressed: () {
              Analytics.trackCustomEvent('collection_delete_dialog_cancel', 'profile', metadata: {
                'collection_id': widget.collection.id,
                'source': 'collection_detail',
              });
              Navigator.pop(context, false);
            },
            child: const Text('Cancel'),
          ),
          Obx(() => TextButton(
                onPressed: controller.collectionMutationInProgress.value
                    ? null
                    : () {
                        Analytics.trackCustomEvent('collection_delete_dialog_confirm', 'profile', metadata: {
                          'collection_id': widget.collection.id,
                          'collection_name': widget.collection.name,
                          'source': 'collection_detail',
                        });
                        Navigator.pop(context, true);
                      },
                child: controller.collectionMutationInProgress.value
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
    if (shouldDelete == true) {
      await controller.deleteCollection(widget.collection.id);
      Analytics.trackCustomEvent('collection_delete_success', 'profile', metadata: {
        'collection_id': widget.collection.id,
        'collection_name': widget.collection.name,
        'source': 'collection_detail',
      });
      if (!mounted) return;
      Navigator.pop(context);
    }
  }

  Future<void> _confirmUnsave(SavedLocationItem item, context) async {
    Analytics.trackCustomEvent('collection_location_unsave_dialog_open', 'profile', metadata: {
      'collection_id': widget.collection.id,
      'location_id': item.location.id,
      'location_name': item.location.name,
    });
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ColorConsts.kCardsColor,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
        title: const Text('Remove from collection'),
        content: const Text('Do you want to remove this location?'),
        actions: [
          TextButton(
            onPressed: () {
              Analytics.trackCustomEvent('collection_location_unsave_dialog_cancel', 'profile', metadata: {
                'collection_id': widget.collection.id,
                'location_id': item.location.id,
              });
              Navigator.pop(context, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Analytics.trackCustomEvent('collection_location_unsave_dialog_confirm', 'profile', metadata: {
                'collection_id': widget.collection.id,
                'location_id': item.location.id,
                'location_name': item.location.name,
              });
              Navigator.pop(context, true);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (shouldRemove == true) {
      await controller.toggleCollectionSave(
        location: item.location,
        collection: widget.collection,
        context: context,
      );
      Analytics.trackCustomEvent('collection_location_unsave_success', 'profile', metadata: {
        'collection_id': widget.collection.id,
        'location_id': item.location.id,
        'location_name': item.location.name,
      });
    }
  }
}

class _SavedLocationTile extends StatelessWidget {
  final SavedLocationItem item;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _SavedLocationTile({
    required this.item,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final PortfolioImage? image =
        item.location.images.isNotEmpty ? item.location.images.first : null;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image != null && (image.file?.isNotEmpty ?? false))
              CachedNetworkImage(
                imageUrl: image.file!,
                fit: BoxFit.cover,
              )
            else
              Container(
                color: Colors.grey[900],
                child: const Icon(Icons.location_on_outlined,
                    color: Colors.white54, size: 36),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.center,
                ),
              ),
            ),
            Positioned(
              left: 12.w,
              right: 12.w,
              bottom: 12.h,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.location.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.bodyBold(color: Colors.white),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    item.location.address ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.smallBody(Colors.white70),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _EmptyCollectionState extends StatelessWidget {
  final bool isDefault;
  const _EmptyCollectionState({required this.isDefault});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.bookmark_border,
              size: 48,
              color: Colors.white70,
            ),
            SizedBox(height: 16.h),
            Text(
              isDefault ? 'Nothing saved yet' : 'This collection is empty.',
              style: AppStyles.h20Bold(color: Colors.white),
            ),
            SizedBox(height: 8.h),
            Text(
              isDefault
                  ? 'Tap the bookmark icon on a location to save it here.'
                  : 'Add locations from the Discover map or recommended list.',
              textAlign: TextAlign.center,
              style: AppStyles.smallBody(Colors.white70),
            )
          ],
        ),
      ),
    );
  }
}
