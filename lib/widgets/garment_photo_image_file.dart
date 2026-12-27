import 'dart:io';

import 'package:flutter/material.dart';

Widget garmentPhotoImage(String path, {double? height, BoxFit fit = BoxFit.cover}) =>
    Image.file(
      File(path),
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => const Center(child: Icon(Icons.broken_image_outlined)),
    );
