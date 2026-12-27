class Garment {
  const Garment({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    required this.warmth,
    required this.formality,
    this.isInLaundry = false,
  });

  final String id;
  final String name;
  final String category;
  final String color;
  final String warmth;
  final String formality;
  final bool isInLaundry;

  Garment copyWith({
    String? name,
    String? category,
    String? color,
    String? warmth,
    String? formality,
    bool? isInLaundry,
  }) {
    return Garment(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      color: color ?? this.color,
      warmth: warmth ?? this.warmth,
      formality: formality ?? this.formality,
      isInLaundry: isInLaundry ?? this.isInLaundry,
    );
  }
}

Garment? findGarment(List<Garment> garments, String id) {
  for (final garment in garments) {
    if (garment.id == id) {
      return garment;
    }
  }

  return null;
}
