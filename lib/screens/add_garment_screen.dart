import 'package:clozt/models/garment.dart';
import 'package:clozt/screens/not_found_screen.dart';
import 'package:clozt/services/garment_photo_service.dart';
import 'package:clozt/state/wardrobe_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:clozt/widgets/garment_photo_image.dart';

class AddGarmentScreen extends ConsumerStatefulWidget {
  const AddGarmentScreen({super.key, this.garment});

  final Garment? garment;

  @override
  ConsumerState<AddGarmentScreen> createState() => _AddGarmentScreenState();
}

class _AddGarmentScreenState extends ConsumerState<AddGarmentScreen> {
  static const _categories = ['Top', 'Trousers', 'Shoes', 'Coat', 'Accessory'];
  static const _defaultColors = ['Black', 'White', 'Blue', 'Navy', 'Grey', 'Beige'];
  static const _warmthLevels = ['Light', 'Medium', 'Warm'];
  static const _formalityLevels = ['Casual', 'Smart casual', 'Business casual', 'Formal'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _colorController;
  late String _category;
  late String _warmth;
  late String _formality;
  String? _photoPath;
  bool _isSaving = false;
  bool _isPickingPhoto = false;

  bool get _isEditing => widget.garment != null;

  @override
  void initState() {
    super.initState();
    final garment = widget.garment;
    _nameController = TextEditingController(text: garment?.name ?? '');
    _colorController = TextEditingController(text: garment?.color ?? '');
    _category = garment?.category ?? _categories.first;
    _warmth = garment?.warmth ?? _warmthLevels[1];
    _formality = garment?.formality ?? _formalityLevels.first;
    _photoPath = garment?.photoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    setState(() => _isPickingPhoto = true);
    try {
      final path = await ref.read(garmentPhotoServiceProvider).pickAndStore(source);
      if (mounted && path != null) setState(() => _photoPath = path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not add this photo. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);
    final notifier = ref.read(wardrobeProvider.notifier);
    try {
      if (_isEditing) {
        final original = widget.garment!;
        await notifier.updateGarment(
          Garment(
            id: original.id,
            name: _nameController.text.trim(),
            category: _category,
            color: _colorController.text.trim(),
            warmth: _warmth,
            formality: _formality,
            isInLaundry: original.isInLaundry,
            photoPath: _photoPath,
          ),
        );
        if (mounted) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/garments/${original.id}');
          }
        }
      } else {
        await notifier.add(
          name: _nameController.text.trim(),
          category: _category,
          color: _colorController.text.trim(),
          warmth: _warmth,
          formality: _formality,
          photoPath: _photoPath,
        );
        if (mounted) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save this garment. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final garments = ref.watch(wardrobeProvider).asData?.value ?? const <Garment>[];
    final suggestedColors = {
      ..._defaultColors,
      for (final garment in garments) garment.color,
    };
    final categories = {
      ..._categories,
      if (!_categories.contains(_category)) _category,
    };

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit garment' : 'Add garment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _PhotoCard(
              photoPath: _photoPath,
              isLoading: _isPickingPhoto,
              onChoose: _choosePhoto,
              onRemove: _photoPath == null ? null : () => setState(() => _photoPath = null),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Linen shirt',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a garment name'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
              items: [for (final item in categories) DropdownMenuItem(value: item, child: Text(item))],
              onChanged: (value) { if (value != null) setState(() => _category = value); },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(labelText: 'Color', hintText: 'Type a color or pick below', border: OutlineInputBorder()),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter or select a color'
                  : null,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final color in suggestedColors)
                  ActionChip(label: Text(color), onPressed: () => setState(() => _colorController.text = color)),
              ],
            ),
            const SizedBox(height: 16),
            _tagDropdown('Warmth', _warmth, _warmthLevels, (value) => setState(() => _warmth = value)),
            const SizedBox(height: 16),
            _tagDropdown('Formality', _formality, _formalityLevels, (value) => setState(() => _formality = value)),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving || _isPickingPhoto ? null : _save,
              child: _isSaving
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_isEditing ? 'Save changes' : 'Save garment'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tagDropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
  ) => DropdownButtonFormField<String>(
    initialValue: value,
    decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    items: [for (final option in options) DropdownMenuItem(value: option, child: Text(option))],
    onChanged: (next) { if (next != null) onChanged(next); },
  );
}

class GarmentEditRoute extends ConsumerWidget {
  const GarmentEditRoute({super.key, required this.garmentId});

  final String garmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(wardrobeProvider).when(
    loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
    error: (_, _) => const _WardrobeLoadError(),
    data: (garments) {
      final garment = findGarment(garments, garmentId);
      return garment == null ? const NotFoundScreen() : AddGarmentScreen(garment: garment);
    },
  );
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.photoPath, required this.isLoading, required this.onChoose, required this.onRemove});

  final String? photoPath;
  final bool isLoading;
  final VoidCallback onChoose;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        SizedBox(
          height: 190,
          width: double.infinity,
          child: photoPath == null
              ? const Center(child: Icon(Icons.checkroom_outlined, size: 56))
              : garmentPhotoImage(photoPath!, fit: BoxFit.cover),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(child: OutlinedButton.icon(onPressed: isLoading ? null : onChoose, icon: const Icon(Icons.add_a_photo_outlined), label: Text(photoPath == null ? 'Add photo' : 'Change photo'))),
              if (onRemove != null) ...[
                const SizedBox(width: 8),
                IconButton(tooltip: 'Remove photo', onPressed: onRemove, icon: const Icon(Icons.delete_outline)),
              ],
            ],
          ),
        ),
        if (isLoading) const LinearProgressIndicator(),
      ],
    ),
  );
}

class _WardrobeLoadError extends StatelessWidget {
  const _WardrobeLoadError();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Text('Could not load your wardrobe. Restart the app and try again.')),
  );
}
