import 'package:clozt/models/garment.dart';
import 'package:clozt/state/wardrobe_notifier.dart';
import 'package:clozt/widgets/garment_photo_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class WardrobeScreen extends ConsumerStatefulWidget {
  const WardrobeScreen({super.key});

  @override
  ConsumerState<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends ConsumerState<WardrobeScreen> {
  static const _categories = [
    'Everything',
    'Tops',
    'Trousers',
    'Shoes',
    'Coats',
    'Accessories',
  ];

  final _searchController = TextEditingController();
  String _selectedCategory = _categories.first;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = ref.watch(wardrobeProvider);
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search your wardrobe',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  return ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (_) => setState(() => _selectedCategory = category),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: wardrobe.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Could not load your wardrobe. Restart the app and try again.'),
                  ),
                ),
                data: (garments) {
                  final filtered = garments.where(_matches).toList(growable: false);
                  return _WardrobeGrid(
                    garments: filtered,
                    totalCount: filtered.length,
                    closetIsEmpty: garments.isEmpty,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add piece'),
      ),
    );
  }

  bool _matches(Garment garment) {
    final matchesCategory = switch (_selectedCategory) {
      'Tops' => garment.category == 'Top' || garment.category == 'Tops',
      'Trousers' => garment.category == 'Bottom' || garment.category == 'Trousers',
      'Shoes' => garment.category == 'Shoes',
      'Coats' => garment.category == 'Outerwear' || garment.category == 'Coats',
      'Accessories' => garment.category == 'Accessory' || garment.category == 'Accessories',
      _ => true,
    };
    if (!matchesCategory || _query.isEmpty) return matchesCategory;
    return [garment.name, garment.category, garment.color, garment.warmth, garment.formality]
        .any((value) => value.toLowerCase().contains(_query));
  }
}

class _WardrobeGrid extends StatelessWidget {
  const _WardrobeGrid({
    required this.garments,
    required this.totalCount,
    required this.closetIsEmpty,
  });

  final List<Garment> garments;
  final int totalCount;
  final bool closetIsEmpty;

  @override
  Widget build(BuildContext context) {
    final availableCount = garments.where((garment) => !garment.isInLaundry).length;
    final laundryCount = garments.length - availableCount;
    if (garments.isEmpty) {
      return Column(
        children: [
          _WardrobeSummary(
            totalCount: totalCount,
            availableCount: availableCount,
            laundryCount: laundryCount,
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      closetIsEmpty ? Icons.checkroom_outlined : Icons.search_off,
                      size: 56,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      closetIsEmpty
                          ? 'Your wardrobe is empty. Add your first piece.'
                          : 'No pieces match your search or category.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        _WardrobeSummary(
          totalCount: totalCount,
          availableCount: availableCount,
          laundryCount: laundryCount,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / 190).floor().clamp(2, 5).toInt();
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                itemCount: garments.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, index) => _GarmentCard(garment: garments[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WardrobeSummary extends StatelessWidget {
  const _WardrobeSummary({
    required this.totalCount,
    required this.availableCount,
    required this.laundryCount,
  });

  final int totalCount;
  final int availableCount;
  final int laundryCount;

  @override
  Widget build(BuildContext context) {
    final pieceLabel = totalCount == 1 ? 'piece' : 'pieces';
    return Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        '$totalCount $pieceLabel · $availableCount available · $laundryCount in laundry',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ),
  );
  }
}

class _GarmentCard extends StatelessWidget {
  const _GarmentCard({required this.garment});

  final Garment garment;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    margin: EdgeInsets.zero,
    child: InkWell(
      onTap: () => context.push('/garments/${garment.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                garment.photoPath == null
                    ? ColoredBox(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: Icon(
                          _categoryIcon(garment.category),
                          size: 50,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      )
                    : garmentPhotoImage(garment.photoPath!, fit: BoxFit.cover),
                if (garment.isInLaundry)
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Chip(
                        visualDensity: VisualDensity.compact,
                        label: const Text('Laundry'),
                        avatar: const Icon(Icons.local_laundry_service, size: 16),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(garment.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 3),
                Text('${garment.category} · ${garment.color}',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  IconData _categoryIcon(String category) => switch (category) {
    'Top' || 'Tops' => Icons.checkroom_outlined,
    'Bottom' || 'Trousers' => Icons.straighten,
    'Shoes' => Icons.shopping_bag_outlined,
    'Outerwear' || 'Coats' || 'Coat' => Icons.ac_unit_outlined,
    'Accessory' || 'Accessories' => Icons.watch_outlined,
    _ => Icons.checkroom_outlined,
  };
}
