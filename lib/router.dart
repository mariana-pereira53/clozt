import 'package:clozt/screens/add_garment_screen.dart';
import 'package:clozt/screens/app_shell.dart';
import 'package:clozt/screens/garment_detail_screen.dart';
import 'package:clozt/screens/history_screen.dart';
import 'package:clozt/screens/not_found_screen.dart';
import 'package:clozt/screens/outfits_screen.dart';
import 'package:clozt/screens/preferences_screen.dart';
import 'package:clozt/screens/profile_screen.dart';
import 'package:clozt/screens/wardrobe_screen.dart';
import 'package:go_router/go_router.dart';

GoRouter createRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  errorBuilder: (context, state) => const NotFoundScreen(),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const WardrobeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/outfits', builder: (context, state) => const OutfitsScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/preferences', builder: (context, state) => const PreferencesScreen()),
          ],
        ),
      ],
    ),
    GoRoute(path: '/add', builder: (context, state) => const AddGarmentScreen()),
    GoRoute(
      path: '/garments/:id/edit',
      builder: (context, state) => GarmentEditRoute(
        garmentId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/garments/:id',
      builder: (context, state) => GarmentDetailScreen(
        garmentId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
  ],
);
