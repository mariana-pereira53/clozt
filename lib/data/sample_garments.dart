import 'package:clozt/models/garment.dart';

const List<Garment> sampleGarments = [
  Garment(
    id: 'sample-1',
    name: 'Oxford shirt',
    category: 'Top',
    color: 'White',
    warmth: 'Light',
    formality: 'Business casual',
  ),
  Garment(
    id: 'sample-2',
    name: 'Dark jeans',
    category: 'Bottom',
    color: 'Indigo',
    warmth: 'Medium',
    formality: 'Casual',
  ),
  Garment(
    id: 'sample-3',
    name: 'Wool cardigan',
    category: 'Outerwear',
    color: 'Navy',
    warmth: 'Warm',
    formality: 'Smart casual',
    isInLaundry: true,
  ),
  Garment(
    id: 'sample-4',
    name: 'Leather sneakers',
    category: 'Shoes',
    color: 'Black',
    warmth: 'Light',
    formality: 'Casual',
  ),
];
