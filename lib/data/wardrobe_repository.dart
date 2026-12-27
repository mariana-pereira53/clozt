import 'package:clozt/models/garment.dart';

abstract interface class WardrobeRepository {
  List<Garment> getAll();

  Garment add({
    required String name,
    required String category,
    required String color,
    required String warmth,
    required String formality,
  });

  Garment update(Garment garment);
}
