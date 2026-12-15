import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:clozt/state/wardrobe_notifier.dart';

class AddGarmentScreen extends ConsumerStatefulWidget {
  const AddGarmentScreen({super.key});

  @override
  ConsumerState<AddGarmentScreen> createState() => _AddGarmentScreenState();
}

class _AddGarmentScreenState extends ConsumerState<AddGarmentScreen> {
  static const _categories = ['Top', 'Bottom', 'Outerwear', 'Shoes'];
  static const _defaultColors = ['Black', 'White', 'Blue', 'Navy', 'Grey', 'Beige'];
  static const _warmthLevels = ['Light', 'Medium', 'Warm'];
  static const _formalityLevels = [
    'Casual',
    'Smart casual',
    'Business casual',
    'Formal',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _colorController = TextEditingController();

  String _category = _categories.first;
  String _warmth = _warmthLevels[1];
  String _formality = _formalityLevels.first;

  @override
  void dispose() {
    _nameController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    ref.read(wardrobeProvider.notifier).add(
      name: _nameController.text.trim(),
      category: _category,
      color: _colorController.text.trim(),
      warmth: _warmth,
      formality: _formality,
    );
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final garments = ref.watch(wardrobeProvider);
    final suggestedColors = {
      ..._defaultColors,
      for (final garment in garments) garment.color,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Add garment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Linen shirt',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a garment name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final category in _categories)
                  DropdownMenuItem(value: category, child: Text(category)),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _category = value);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(
                labelText: 'Color',
                hintText: 'Type a color or pick below',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter or select a color';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final color in suggestedColors)
                  ActionChip(
                    label: Text(color),
                    onPressed: () => _colorController.text = color,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _warmth,
              decoration: const InputDecoration(
                labelText: 'Warmth',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final warmth in _warmthLevels)
                  DropdownMenuItem(value: warmth, child: Text(warmth)),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _warmth = value);
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _formality,
              decoration: const InputDecoration(
                labelText: 'Formality',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final formality in _formalityLevels)
                  DropdownMenuItem(value: formality, child: Text(formality)),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _formality = value);
                }
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Save garment'),
            ),
          ],
        ),
      ),
    );
  }
}