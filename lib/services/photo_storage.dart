import 'package:image_picker/image_picker.dart';
import 'package:clozt/services/photo_storage_web.dart'
    if (dart.library.io) 'package:clozt/services/photo_storage_file.dart'
    as implementation;

Future<String> storePickedPhoto(XFile picked) =>
    implementation.storePickedPhoto(picked);
