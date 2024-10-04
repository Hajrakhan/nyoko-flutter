import 'package:image_picker/image_picker.dart';

Future<XFile?> pickImage({
  ImageSource source = ImageSource.gallery,
  double maxSizeMB = 20,
  int maxWidth = 1920,
  int maxHeight = 1080,
  int imageQuality = 85,
}) async {
  final XFile? image = await ImagePicker().pickImage(
    source: source,
    requestFullMetadata: false,
    maxWidth: maxWidth.toDouble(),
    maxHeight: maxHeight.toDouble(),
    imageQuality: imageQuality,
  );

  if (image == null) return null;

  final int fileSizeInBytes = await image.length();
  final double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

  if (fileSizeInMB > maxSizeMB) {
    throw Exception('Image size exceeds $maxSizeMB MB limit');
  }

  return image;
}

Future<List<XFile>?> pickImages({
  ImageSource source = ImageSource.gallery,
  double maxSizeMB = 20,
  int maxWidth = 1920,
  int maxHeight = 1080,
  int imageQuality = 85,
}) async {
  final List<XFile> images = await ImagePicker().pickMultiImage(
    maxHeight: maxHeight.toDouble(),
    maxWidth: maxWidth.toDouble(),
    imageQuality: imageQuality,
    requestFullMetadata: false,
  );

  if (images.isEmpty) return null;

  List<XFile> validImages = [];
  for (var image in images) {
    final int fileSizeInBytes = await image.length();
    final double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

    if (fileSizeInMB <= maxSizeMB) {
      validImages.add(image);
    }
  }

  if (validImages.isEmpty) {
    throw Exception('All selected images exceed $maxSizeMB MB limit');
  }

  return validImages;
}
