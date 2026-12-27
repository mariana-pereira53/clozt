import 'package:clozt/data/sample_garments.dart';
import 'package:clozt/data/wardrobe_repository.dart';
import 'package:clozt/models/garment.dart';

class InMemoryWardrobeRepository implements WardrobeRepository {
  InMemoryWardrobeRepository({List<Garment> initialGarments = sampleGarments})
    : _garments = List<Garment>.of(initialGarments);

  final List<Garment> _garments;
  int _nextId = 1;

  @override
  Future<List<Garment>> getAll() async =>
      List<Garment>.unmodifiable(_garments);

  @override
  Future<Garment> add({
    required String name,
    required String category,
    required String color,
    required String warmth,
    required String formality,
    String? photoPath,
  }) async {
    final garment = Garment(
      id: 'garment-${_nextId++}',
      name: name,
      category: category,
      color: color,
      warmth: warmth,
      formality: formality,
      photoPath: photoPath,
    );
    _garments.add(garment);
    return garment;
  }

  @override
  Future<Garment> update(Garment garment) async {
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
