import 'package:image_picker/image_picker.dart';

Future<String> storePickedPhoto(XFile picked) async => picked.path;
