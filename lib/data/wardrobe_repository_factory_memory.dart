import 'package:clozt/data/in_memory_wardrobe_repository.dart';
import 'package:clozt/data/wardrobe_repository.dart';

WardrobeRepository createWardrobeRepository() =>
    InMemoryWardrobeRepository(initialGarments: []);
