import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 4,
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Recent'),
              Tab(text: 'Worn'),
              Tab(text: 'Favorites'),
              Tab(text: 'Reserved'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            children: [
              _HistoryEmptyState(
                icon: Icons.history,
                title: 'No outfits yet',
                message: 'Newly generated outfits will appear here.',
              ),
              _HistoryEmptyState(
                icon: Icons.check_circle_outline,
                title: 'No outfits marked as worn',
                message: 'Outfits you wear can be kept here.',
              ),
              _HistoryEmptyState(
                icon: Icons.favorite_border,
                title: 'No favorites yet',
                message: 'Save outfits you love to find them again.',
              ),
              _HistoryEmptyState(
                icon: Icons.event_available_outlined,
                title: 'No reserved outfits',
                message:
                    'Reserve an outfit for a specific event when outfit planning is available.',
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _HistoryEmptyState extends StatelessWidget {
  const _HistoryEmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
