import 'package:clozt/models/garment.dart';

abstract interface class WardrobeRepository {
  Future<List<Garment>> getAll();

  Future<Garment> add({
    required String name,
    required String category,
    required String color,
    required String warmth,
    required String formality,
    String? photoPath,
  });

  Future<Garment> update(Garment garment);
}
