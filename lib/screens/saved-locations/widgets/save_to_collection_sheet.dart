import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/models/location_collection.dart';
import 'package:qap/not-used-screen/homescreen/models/mapLocation.dart';
import 'package:qap/screens/saved-locations/controller/saved_locations_controller.dart';
import 'package:qap/backend/analytics.dart';

const LocationCollection _fallbackSavedCollection = LocationCollection(
  id: SavedLocationsController.fallbackDefaultCollectionId,
  name: 'Saved',
  isDefault: true,
  savedLocationsCount: 0,
);

class SaveToCollectionSheet extends StatefulWidget {
  final ExploreLocation location;

  const SaveToCollectionSheet({super.key, required this.location});

  @override
  State<SaveToCollectionSheet> createState() => _SaveToCollectionSheetState();
}

class _SaveToCollectionSheetState extends State<SaveToCollectionSheet> {
  final SavedLocationsController controller =
      Get.find<SavedLocationsController>();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16.h,
          top: 12.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'Save to collection',
              style: AppStyles.h20Bold(color: Colors.white),
            ),
            SizedBox(height: 16.h),
            Flexible(
              child: Obx(() {
                final collections = controller.collections;
                if (collections.isEmpty) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CollectionRow(
                        collection: _fallbackSavedCollection,
                        location: widget.location,
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        'Create your first collection to start saving locations.',
                        style: AppStyles.body(color: Colors.white70),
                      ),
                    ],
                  );
                }
                final hasDefault = collections.any((c) => c.isDefault);
                final totalItems = collections.length + (hasDefault ? 0 : 1);
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: totalItems,
                  physics: const NeverScrollableScrollPhysics(),
                  separatorBuilder: (_, __) => SizedBox(height: 8.h),
                  itemBuilder: (context, index) {
                    final bool isFallbackRow = !hasDefault && index == 0;
                    final collection = isFallbackRow
                        ? _fallbackSavedCollection
                        : collections[index - (!hasDefault ? 1 : 0)];
                    return _CollectionRow(
                      collection: collection,
                      location: widget.location,
                    );
                  },
                );
              }),
            ),
            SizedBox(height: 12.h),
            _buildCreateCollectionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateCollectionButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white24),
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
        onPressed: () {
          Analytics.trackCustomEvent('collection_create_dialog_open', 'profile',
              metadata: {
                'location_id': widget.location.id,
                'location_name': widget.location.name,
              });
          _showCreateDialog();
        },
        icon: const Icon(Icons.add),
        label: const Text('Create new collection'),
      ),
    );
  }

  Future<void> _showCreateDialog() async {
    _nameController.clear();
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: ColorConsts.kCardsColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          title: const Text('New collection'),
          content: Form(
            key: _formKey,
            child: TextFormField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Collection name',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                if (value.trim().toLowerCase() == 'saved') {
                  return '“saved” is reserved';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Analytics.trackCustomEvent(
                    'collection_create_dialog_cancel', 'profile',
                    metadata: {
                      'location_id': widget.location.id,
                    });
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            Obx(() => TextButton(
                  onPressed: controller.collectionMutationInProgress.value
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          try {
                            final created = await controller
                                .createCollection(_nameController.text);
                            Analytics.trackCustomEvent(
                                'collection_create_success', 'profile',
                                metadata: {
                                  'location_id': widget.location.id,
                                  'location_name': widget.location.name,
                                  'collection_id': created?.id,
                                  'collection_name':
                                      _nameController.text.trim(),
                                });
                            if (context.mounted) Navigator.pop(context);
                          } catch (_) {
                            Analytics.trackCustomEvent(
                                'collection_create_failure', 'profile',
                                metadata: {
                                  'location_id': widget.location.id,
                                  'location_name': widget.location.name,
                                  'collection_name':
                                      _nameController.text.trim(),
                                });
                          }
                        },
                  child: controller.collectionMutationInProgress.value
                      ? SizedBox(
                          height: 16.w,
                          width: 16.w,
                          child:
                              const CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create'),
                )),
          ],
        );
      },
    );
  }
}

class _CollectionRow extends StatelessWidget {
  final LocationCollection collection;
  final ExploreLocation location;

  const _CollectionRow({
    required this.collection,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SavedLocationsController>();
    return Obx(() {
      final bool isFallbackDefault =
          collection.id == SavedLocationsController.fallbackDefaultCollectionId;
      final targetCollectionId = isFallbackDefault
          ? SavedLocationsController.fallbackDefaultCollectionId
          : collection.id;
      final isSaved = controller.isLocationSaved(
        location.id,
        collectionId: targetCollectionId,
      );
      final isSaving = controller.isSavingLocation(location.id);
      return InkWell(
        onTap: isSaving
            ? null
            : () {
                Analytics.trackCustomEvent('collection_toggle_save', 'profile',
                    metadata: {
                      'location_id': location.id,
                      'location_name': location.name,
                      'collection_id': collection.id,
                      'collection_name': collection.name,
                      'is_default': collection.isDefault,
                      'action': isSaved ? 'remove' : 'add',
                    });
                controller.toggleCollectionSave(
                  location: location,
                  collection: collection,
                  context: context,
                );
              },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isSaved ? Colors.white : Colors.white24,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                color: Colors.white,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            collection.name,
                            style: AppStyles.bodyBold(color: Colors.white),
                          ),
                        ),
                        if (collection.isDefault)
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              'Default',
                              style:
                                  AppStyles.smallBody(Colors.white70).copyWith(
                                fontSize: 11.sp,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${collection.savedLocationsCount} locations',
                      style: AppStyles.smallBody(Colors.white60),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              if (isSaving)
                SizedBox(
                  height: 18.w,
                  width: 18.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              else
                Icon(
                  isSaved ? Icons.check : Icons.add,
                  color: Colors.white,
                ),
            ],
          ),
        ),
      );
    });
  }
}
