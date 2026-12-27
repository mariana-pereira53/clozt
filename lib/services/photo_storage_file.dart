import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

Future<String> storePickedPhoto(XFile picked) async {
  final documents = await getApplicationDocumentsDirectory();
  final photosDirectory = Directory(
    '${documents.path}${Platform.pathSeparator}clozt${Platform.pathSeparator}photos',
  );
  await photosDirectory.create(recursive: true);

  final dot = picked.name.lastIndexOf('.');
  final candidate = dot < 0 ? '.jpg' : picked.name.substring(dot).toLowerCase();
  final extension = RegExp(r'^\.[a-z0-9]{1,8}$').hasMatch(candidate)
      ? candidate
      : '.jpg';
  final fileName = 'photo-${DateTime.now().microsecondsSinceEpoch}$extension';
  final destination = File(
    '${photosDirectory.path}${Platform.pathSeparator}$fileName',
  );
  await File(picked.path).copy(destination.path);
  return destination.path;
}
