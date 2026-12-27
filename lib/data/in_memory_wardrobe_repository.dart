import 'package:clozt/data/sample_garments.dart';
import 'package:clozt/data/wardrobe_repository.dart';
import 'package:clozt/models/garment.dart';

class InMemoryWardrobeRepository implements WardrobeRepository {
  InMemoryWardrobeRepository({List<Garment> initialGarments = sampleGarments})
    : _garments = List<Garment>.of(initialGarments);

  final List<Garment> _garments;
  int _nextId = 1;

  @override
  List<Garment> getAll() => List<Garment>.unmodifiable(_garments);

  @override
  Garment add({
    required String name,
    required String category,
    required String color,
    required String warmth,
    required String formality,
  }) {
    final garment = Garment(
      id: 'garment-${_nextId++}',
      name: name,
      category: category,
      color: color,
      warmth: warmth,
      formality: formality,
    );
    _garments.add(garment);
    return garment;
  }

  @override
  Garment update(Garment garment) {
    final index = _garments.indexWhere(
      (existingGarment) => existingGarment.id == garment.id,
    );
    if (index == -1) {
      throw ArgumentError.value(garment.id, 'garment.id', 'Garment not found');
    }

    _garments[index] = garment;
    return garment;
  }
}
