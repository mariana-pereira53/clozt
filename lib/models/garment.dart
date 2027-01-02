import 'dart:convert';

class Garment {
  const Garment({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    required this.warmth,
    required this.formality,
    this.isInLaundry = false,
    this.photoPath,
  });

  final String id;
  final String name;
  final String category;
  final String color;
  final String warmth;
  final String formality;
  final bool isInLaundry;
  final String? photoPath;

  Garment copyWith({
    String? name,
    String? category,
    String? color,
    String? warmth,
    String? formality,
    bool? isInLaundry,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return Garment(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      color: color ?? this.color,
      warmth: warmth ?? this.warmth,
      formality: formality ?? this.formality,
      isInLaundry: isInLaundry ?? this.isInLaundry,
      photoPath: clearPhoto ? null : photoPath ?? this.photoPath,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'color': color,
    'warmth': warmth,
    'formality': formality,
    'isInLaundry': isInLaundry,
    'photoPath': photoPath,
  };

  factory Garment.fromJson(Map<String, Object?> json) => Garment(
    id: json['id']! as String,
    name: json['name']! as String,
    category: json['category']! as String,
    color: json['color']! as String,
    warmth: json['warmth']! as String,
    formality: json['formality']! as String,
    isInLaundry: json['isInLaundry'] as bool? ?? false,
    photoPath: json['photoPath'] as String?,
  );
}

List<Garment> garmentsFromJson(String source) => (jsonDecode(source) as List)
    .map((item) => Garment.fromJson(item as Map<String, Object?>))
    .toList(growable: false);

String garmentsToJson(List<Garment> garments) => jsonEncode(
  garments.map((garment) => garment.toJson()).toList(growable: false),
);

Garment? findGarment(List<Garment> garments, String id) {
  for (final garment in garments) {
    if (garment.id == id) {
      return garment;
    }
  }

  return null;
}
