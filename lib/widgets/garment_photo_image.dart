import 'package:flutter/widgets.dart';
import 'package:clozt/widgets/garment_photo_image_web.dart'
    if (dart.library.io) 'package:clozt/widgets/garment_photo_image_file.dart'
    as implementation;

Widget garmentPhotoImage(String path, {double? height, BoxFit fit = BoxFit.cover}) =>
    implementation.garmentPhotoImage(path, height: height, fit: fit);
