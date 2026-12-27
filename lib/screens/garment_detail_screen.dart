import 'package:clozt/models/garment.dart';
import 'package:clozt/screens/not_found_screen.dart';
import 'package:clozt/state/wardrobe_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:clozt/widgets/garment_photo_image.dart';

class GarmentDetailScreen extends ConsumerWidget {
  const GarmentDetailScreen({super.key, required this.garmentId});

  final String garmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wardrobe = ref.watch(wardrobeProvider);
    return wardrobe.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => const Scaffold(
        body: Center(child: Text('Could not load this garment.')),
      ),
      data: (garments) {
        final garment = findGarment(garments, garmentId);
        if (garment == null) return const NotFoundScreen();
        return Scaffold(
          appBar: AppBar(
            title: Text(garment.name),
            actions: [
              IconButton(
                tooltip: 'Edit garment',
                onPressed: () => context.push('/garments/${garment.id}/edit'),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (garment.photoPath != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: garmentPhotoImage(garment.photoPath!, height: 280),
                ),
                const SizedBox(height: 20),
              ],
              _AttributeRow(label: 'Category', value: garment.category),
              _AttributeRow(label: 'Color', value: garment.color),
              _AttributeRow(label: 'Warmth', value: garment.warmth),
              _AttributeRow(label: 'Formality', value: garment.formality),
              _AttributeRow(
                label: 'Availability',
                value: garment.isInLaundry ? 'In laundry' : 'Available',
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () async {
                  try {
                    await ref.read(wardrobeProvider.notifier).toggleLaundry(garment.id);
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Could not update availability.')),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.local_laundry_service),
                label: Text(
                  garment.isInLaundry ? 'Mark as available' : 'Mark as in laundry',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AttributeRow extends StatelessWidget {
  const _AttributeRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        SizedBox(width: 112, child: Text('$label:')),
        Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyLarge)),
      ],
    ),
  );
}
