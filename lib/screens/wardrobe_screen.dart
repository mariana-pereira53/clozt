import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:clozt/state/wardrobe_notifier.dart';

// Wardrobre screen
class WardrobeScreen extends ConsumerWidget {
  const WardrobeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garments = ref.watch(wardrobeProvider);
    final inLaundryCount = garments.where((g) => g.isInLaundry).length;
    final availableCount = garments.length - inLaundryCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Clozt Wardrobe')),
      body: ListView(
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
              child: ListTile(
                title: Text(garment.name),
                subtitle: Text(
                  '${garment.category} · ${garment.color} · ${garment.warmth}',
                ),
                trailing: Chip(
                  label: Text(garment.isInLaundry ? 'In laundry' : 'Available'),
                ),
                onTap: () => context.go('/garments/${garment.id}'),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add garment'),
      ),
    );
  }
}