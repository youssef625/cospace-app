import 'package:image_picker/image_picker.dart';
import 'package:cospace_vendor/core/constants/app_enums.dart';
import 'package:cospace_vendor/core/services/image_compressor.dart';

/// Service wrapping [ImagePicker] for camera and gallery acquisition.
class ImagePickerService {
  ImagePickerService._();
  static final ImagePickerService instance = ImagePickerService._();

  final ImagePicker _picker = ImagePicker();

  /// Picks an image from the specified [source] and encodes it as a JPEG Base64 data URI.
  Future<String?> pickImage({required ImageSourceType source}) async {
    final imageSource = source == ImageSourceType.camera
        ? ImageSource.camera
        : ImageSource.gallery;

    final pickedFile = await _picker.pickImage(
      source: imageSource,
      maxWidth: 800,
      maxHeight: 600,
      imageQuality: 65,
    );
    if (pickedFile == null) return null;

    final bytes = await pickedFile.readAsBytes();
    final dataUri = await compressImageToDataUri(
      bytes,
      mimeType: (pickedFile.mimeType ?? '').trim(),
    );
    if (dataUri.length > 750000) {
      throw Exception('Image is too large. Please select a smaller image.');
    }

    return dataUri;
  }
}
