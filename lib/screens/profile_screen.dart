import 'package:clozt/state/wardrobe_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wardrobe = ref.watch(wardrobeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Your profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                  child: Icon(Icons.person_outline, size: 44, color: Theme.of(context).colorScheme.onSecondaryContainer),
                ),
                const SizedBox(height: 12),
                Text('Your profile', style: Theme.of(context).textTheme.titleLarge),
                Text('Personal details are not connected yet.', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: const [
                _ProfileRow(icon: Icons.person_outline, label: 'Name', value: 'Not set'),
                Divider(height: 1, indent: 56),
                _ProfileRow(icon: Icons.email_outlined, label: 'Email', value: 'Not connected'),
                Divider(height: 1, indent: 56),
                _ProfileRow(icon: Icons.calendar_today_outlined, label: 'Member since', value: '—'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.checkroom_outlined),
                  title: const Text('Pieces in your wardrobe'),
                  trailing: Text(
                    wardrobe.asData?.value.length.toString() ?? '—',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const Divider(height: 1, indent: 56),
                const ListTile(
                  leading: Icon(Icons.style_outlined),
                  title: Text('Style preferences'),
                  subtitle: Text('Not set'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: null,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
          const SizedBox(height: 8),
          const Center(child: Text('Account access is not available in this preview.')),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: Text(value),
  );
}
