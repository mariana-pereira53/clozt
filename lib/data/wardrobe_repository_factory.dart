import 'package:clozt/data/wardrobe_repository.dart';
import 'package:clozt/data/wardrobe_repository_factory_memory.dart'
    if (dart.library.io) 'package:clozt/data/wardrobe_repository_factory_local.dart'
    as implementation;

WardrobeRepository createWardrobeRepository() =>
    implementation.createWardrobeRepository();
