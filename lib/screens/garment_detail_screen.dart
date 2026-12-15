import 'package:clozt/models/garment.dart';
import 'package:clozt/screens/not_found_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clozt/state/wardrobe_notifier.dart';

// Garment Detail screen
class GarmentDetailScreen extends ConsumerWidget {
  const GarmentDetailScreen({super.key, required this.garmentId});

  final String garmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garment = findGarment(ref.watch(wardrobeProvider), garmentId);
    if (garment == null) return const NotFoundScreen();

    return Scaffold(
      appBar: AppBar(title: Text(garment.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category: ${garment.category}'),
            const SizedBox(height: 8),
            Text('Color: ${garment.color}'),
            const SizedBox(height: 8),
            Text('Warmth: ${garment.warmth}'),
            const SizedBox(height: 8),
            Text('Formality: ${garment.formality}'),
            const SizedBox(height: 8),
            Text(
              'Status: ${garment.isInLaundry ? 'In laundry' : 'Available'}',
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                ref.read(wardrobeProvider.notifier).toggleLaundry(garment.id);
              },
              icon: const Icon(Icons.local_laundry_service),
              label: Text(
                garment.isInLaundry
                    ? 'Mark as available'
                    : 'Mark as in laundry',
              ),
            ),
          ],
        ),
      ),
    );
  }
}