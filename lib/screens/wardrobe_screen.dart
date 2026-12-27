import 'package:clozt/models/garment.dart';
import 'package:clozt/state/wardrobe_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:clozt/widgets/garment_photo_image.dart';

class WardrobeScreen extends ConsumerWidget {
  const WardrobeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wardrobe = ref.watch(wardrobeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Clozt Wardrobe')),
      body: wardrobe.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Could not load your wardrobe. Restart the app and try again.'),
          ),
        ),
        data: (garments) => _WardrobeList(garments: garments),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add garment'),
      ),
    );
  }
}

class _WardrobeList extends StatelessWidget {
  const _WardrobeList({required this.garments});

  final List<Garment> garments;

  @override
  Widget build(BuildContext context) {
    final inLaundryCount = garments.where((g) => g.isInLaundry).length;
    final availableCount = garments.length - inLaundryCount;
    if (garments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.checkroom_outlined, size: 64),
              const SizedBox(height: 12),
              const Text('Your closet is empty. Add your first piece of clothing.'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.go('/add'),
                icon: const Icon(Icons.add),
                label: const Text('Add garment'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Total: ${garments.length} · Available: $availableCount · In laundry: $inLaundryCount',
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final garment in garments)
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: garment.photoPath == null
                  ? const CircleAvatar(child: Icon(Icons.checkroom_outlined))
                  : SizedBox.square(
                      dimension: 48,
                      child: ClipOval(
                        child: garmentPhotoImage(garment.photoPath!),
                      ),
                    ),
              title: Text(garment.name),
              subtitle: Text('${garment.category} · ${garment.color} · ${garment.warmth}'),
              trailing: Chip(
                label: Text(garment.isInLaundry ? 'In laundry' : 'Available'),
              ),
              onTap: () => context.go('/garments/${garment.id}'),
            ),
          ),
      ],
    );
  }
}
