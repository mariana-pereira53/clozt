import 'dart:io';

import 'package:clozt/data/wardrobe_repository.dart';
import 'package:clozt/models/garment.dart';
import 'package:path_provider/path_provider.dart';

class LocalWardrobeRepository implements WardrobeRepository {
  Future<File> _dataFile() async {
    final directory = await getApplicationDocumentsDirectory();
    final appDirectory = Directory('${directory.path}${Platform.pathSeparator}clozt');
    await appDirectory.create(recursive: true);
    return File('${appDirectory.path}${Platform.pathSeparator}wardrobe.json');
  }

  Future<List<Garment>> _read() async {
    final file = await _dataFile();
    if (!await file.exists()) return const [];
    return garmentsFromJson(await file.readAsString());
  }

  Future<void> _write(List<Garment> garments) async {
    final file = await _dataFile();
    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString(garmentsToJson(garments), flush: true);
    await temporaryFile.rename(file.path);
  }

  @override
  Future<List<Garment>> getAll() async =>
      List<Garment>.unmodifiable(await _read());

  @override
  Future<Garment> add({
    required String name,
    required String category,
    required String color,
    required String warmth,
    required String formality,
    String? photoPath,
  }) async {
    final garments = await _read();
    var nextId = 1;
    final existingIds = garments.map((garment) => garment.id).toSet();
    while (existingIds.contains('garment-$nextId')) {
      nextId++;
    }
    final garment = Garment(
      id: 'garment-$nextId',
      name: name,
      category: category,
      color: color,
      warmth: warmth,
      formality: formality,
      photoPath: photoPath,
    );
    await _write([...garments, garment]);
    return garment;
  }

  @override
  Future<Garment> update(Garment garment) async {
    final garments = await _read();
    final index = garments.indexWhere((item) => item.id == garment.id);
    if (index == -1) {
      throw ArgumentError.value(garment.id, 'garment.id', 'Garment not found');
    }
    final updated = [...garments]..[index] = garment;
    await _write(updated);
    return garment;
  }
}
