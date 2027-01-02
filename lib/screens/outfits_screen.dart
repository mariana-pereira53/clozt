import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OutfitsScreen extends StatelessWidget {
  const OutfitsScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      Text('Your day at a glance', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 4),
      Text(_todayLabel(), style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 16),
      const _ContextCard(
        icon: Icons.cloud_outlined,
        title: 'Today’s weather',
        detail: 'Weather is not connected yet.',
        action: 'Location not set',
      ),
      const SizedBox(height: 12),
      const _ContextCard(
        icon: Icons.calendar_month_outlined,
        title: 'Calendar',
        detail: 'Connect Google Calendar to check for events today.',
        action: 'Not connected',
      ),
      const SizedBox(height: 20),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text('Recommended outfit', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 28),
              Center(
                child: Column(
                  children: [
                    Icon(Icons.checkroom_outlined, size: 60, color: Theme.of(context).colorScheme.outline),
                    const SizedBox(height: 12),
                    Text(
                      'Your outfit will appear here',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'AI recommendations are coming soon. Your wardrobe is ready when they are.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Generate new'),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: () => context.go('/history'),
                  icon: const Icon(Icons.history),
                  label: const Text('View outfit history'),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  String _todayLabel() {
    final now = DateTime.now();
    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }
}

class _ContextCard extends StatelessWidget {
  const _ContextCard({required this.icon, required this.title, required this.detail, required this.action});

  final IconData icon;
  final String title;
  final String detail;
  final String action;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(child: Icon(icon)),
      title: Text(title),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(detail),
      ),
      trailing: Text(action, style: Theme.of(context).textTheme.labelSmall),
      isThreeLine: true,
    ),
  );
}
