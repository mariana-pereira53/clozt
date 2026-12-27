import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:clozt/data/in_memory_wardrobe_repository.dart';
import 'package:clozt/data/wardrobe_repository.dart';
import 'package:clozt/models/garment.dart';

final wardrobeRepositoryProvider = Provider<WardrobeRepository>((ref) {
  return InMemoryWardrobeRepository();
});

final wardrobeProvider = NotifierProvider<WardrobeNotifier, List<Garment>>(
  WardrobeNotifier.new,
);

class WardrobeNotifier extends Notifier<List<Garment>> {
  @override
  List<Garment> build() => ref.watch(wardrobeRepositoryProvider).getAll();

  void add({
    required String name,
    required String category,
    required String color,
    required String warmth,
    required String formality,
  }) {
    final garment = ref.read(wardrobeRepositoryProvider).add(
      name: name,
      category: category,
      color: color,
      warmth: warmth,
      formality: formality,
    );
    state = [...state, garment];
  }

  void toggleLaundry(String id) {
    final garment = findGarment(state, id);
    if (garment == null) {
      return;
    }

    final updatedGarment = ref.read(wardrobeRepositoryProvider).update(
      garment.copyWith(isInLaundry: !garment.isInLaundry),
    );
    state = [
      for (final currentGarment in state)
        if (currentGarment.id == id) updatedGarment else currentGarment,
    ];
  }
}
