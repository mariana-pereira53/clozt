import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:clozt/data/in_memory_wardrobe_repository.dart';
import 'package:clozt/state/wardrobe_notifier.dart';

void main() {
  test('add updates provider state and repository with a new list', () {
    final repository = InMemoryWardrobeRepository(initialGarments: []);
    final container = ProviderContainer.test(
      overrides: [wardrobeRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    final before = container.read(wardrobeProvider);
    container
        .read(wardrobeProvider.notifier)
        .add(
          name: 'Linen shirt',
          category: 'Top',
          color: 'Blue',
          warmth: 'Light',
          formality: 'Casual',
        );

    final after = container.read(wardrobeProvider);
    expect(after, isNot(same(before)));
    expect(after, hasLength(1));
    expect(after.single.id, 'garment-1');
    expect(repository.getAll(), [after.single]);
  });

  test(
    'toggleLaundry updates provider state and repository with a new list',
    () {
      final repository = InMemoryWardrobeRepository(initialGarments: []);
      final container = ProviderContainer.test(
        overrides: [wardrobeRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(wardrobeProvider.notifier);
      notifier.add(
        name: 'Wool coat',
        category: 'Outerwear',
        color: 'Camel',
        warmth: 'Warm',
        formality: 'Smart casual',
      );
      final before = container.read(wardrobeProvider);
      final original = before.single;

      notifier.toggleLaundry(original.id);

      final after = container.read(wardrobeProvider);
      expect(after, isNot(same(before)));
      expect(after.single.id, original.id);
      expect(after.single.isInLaundry, isTrue);
      expect(repository.getAll().single.isInLaundry, isTrue);
    },
  );

  test('toggleLaundry ignores unknown IDs', () {
    final repository = InMemoryWardrobeRepository(initialGarments: []);
    final container = ProviderContainer.test(
      overrides: [wardrobeRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    final before = container.read(wardrobeProvider);

    expect(
      () => container.read(wardrobeProvider.notifier).toggleLaundry('missing'),
      returnsNormally,
    );
    expect(container.read(wardrobeProvider), same(before));
    expect(repository.getAll(), isEmpty);
  });
}
