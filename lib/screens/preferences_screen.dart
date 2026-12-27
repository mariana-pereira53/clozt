import 'package:flutter/material.dart';

enum _PreferenceView { manual, discovery }

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  _PreferenceView _view = _PreferenceView.manual;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      Text('Your style, your way', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 6),
      const Text('Help Clozt understand the looks you enjoy.'),
      const SizedBox(height: 20),
      SegmentedButton<_PreferenceView>(
        segments: const [
          ButtonSegment(
            value: _PreferenceView.manual,
            label: Text('Manual'),
            icon: Icon(Icons.tune),
          ),
          ButtonSegment(
            value: _PreferenceView.discovery,
            label: Text('Smart discovery'),
            icon: Icon(Icons.auto_awesome),
          ),
        ],
        selected: {_view},
        onSelectionChanged: (selection) => setState(() => _view = selection.first),
      ),
      const SizedBox(height: 20),
      if (_view == _PreferenceView.manual)
        const _ManualPreferences()
      else
        const _DiscoveryPreview(),
    ],
  );
}

class _ManualPreferences extends StatelessWidget {
  const _ManualPreferences();

  static const _styles = [
    ('#Casual', Icons.weekend_outlined),
    ('#Streetwear', Icons.shopping_bag_outlined),
    ('#Minimal', Icons.crop_square),
    ('#Classic', Icons.star_outline),
    ('#Business', Icons.work_outline),
    ('#Sporty', Icons.sports_basketball_outlined),
    ('#Bohemian', Icons.local_florist_outlined),
    ('#Vintage', Icons.history),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Choose styles you like', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 6),
      const Text('Pick from preset style tags. Your selected tags will guide future outfit suggestions.'),
      const SizedBox(height: 16),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final (label, icon) in _styles)
            FilterChip(label: Text(label), avatar: Icon(icon, size: 18), selected: false, onSelected: null),
        ],
      ),
      const SizedBox(height: 18),
      const Card(
        child: ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Style preferences are a preview'),
          subtitle: Text('Preference saving will be available when recommendation features are connected.'),
        ),
      ),
    ],
  );
}

class _DiscoveryPreview extends StatelessWidget {
  const _DiscoveryPreview();

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Container(
          height: 250,
          width: double.infinity,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Icon(Icons.style_outlined, size: 72, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Text('Discover your style', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text(
                'Explore outfit ideas and tell Clozt which looks you like. It will learn the style tags that fit you.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.close),
                    label: const Text('Not for me'),
                  ),
                  FilledButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.favorite_border),
                    label: const Text('I like it'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Smart discovery is coming soon.', style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ],
    ),
  );
}
