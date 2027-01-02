import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:clozt/services/photo_storage.dart';

final garmentPhotoServiceProvider = Provider<GarmentPhotoService>(
  (ref) => GarmentPhotoService(),
);

class GarmentPhotoService {
  GarmentPhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<String?> pickAndStore(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    if (picked == null) return null;

    return storePickedPhoto(picked);
  }
}
