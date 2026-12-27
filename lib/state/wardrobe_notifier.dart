import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:clozt/data/wardrobe_repository.dart';
import 'package:clozt/data/wardrobe_repository_factory.dart';
import 'package:clozt/models/garment.dart';

final wardrobeRepositoryProvider = Provider<WardrobeRepository>((ref) {
  return createWardrobeRepository();
});

final wardrobeProvider = AsyncNotifierProvider<WardrobeNotifier, List<Garment>>(
  WardrobeNotifier.new,
);

class WardrobeNotifier extends AsyncNotifier<List<Garment>> {
  @override
  Future<List<Garment>> build() =>
      ref.watch(wardrobeRepositoryProvider).getAll();

  Future<void> add({
    required String name,
    required String category,
    required String color,
    required String warmth,
    required String formality,
    String? photoPath,
  }) {
    return _add(
      name: name,
      category: category,
      color: color,
      warmth: warmth,
      formality: formality,
      photoPath: photoPath,
    );
  }

  Future<void> _add({
    required String name,
    required String category,
    required String color,
    required String warmth,
    required String formality,
    String? photoPath,
  }) async {
    final garment = await ref.read(wardrobeRepositoryProvider).add(
      name: name,
      category: category,
      color: color,
      warmth: warmth,
      formality: formality,
      photoPath: photoPath,
    );
    state = AsyncData([...state.requireValue, garment]);
  }

  Future<void> updateGarment(Garment garment) async {
    final updated = await ref.read(wardrobeRepositoryProvider).update(garment);
    state = AsyncData([
      for (final item in state.requireValue)
        if (item.id == updated.id) updated else item,
    ]);
  }

  Future<void> toggleLaundry(String id) async {
    final current = state.requireValue;
    final garment = findGarment(current, id);
    if (garment == null) {
      return;
    }

    final updatedGarment = await ref.read(wardrobeRepositoryProvider).update(
      garment.copyWith(isInLaundry: !garment.isInLaundry),
    );
    state = AsyncData([
      for (final currentGarment in current)
        if (currentGarment.id == id) updatedGarment else currentGarment,
    ]);
  }
}
