import 'package:go_router/go_router.dart';
import 'package:clozt/screens/add_garment_screen.dart';
import 'package:clozt/screens/garment_detail_screen.dart';
import 'package:clozt/screens/not_found_screen.dart';
import 'package:clozt/screens/wardrobe_screen.dart';

GoRouter createRouter({String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const WardrobeScreen(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => const AddGarmentScreen(),
          ),
          GoRoute(
            path: 'garments/:id/edit',
            builder: (context, state) => GarmentEditRoute(
              garmentId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: 'garments/:id',
            builder: (context, state) =>
                GarmentDetailScreen(garmentId: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
}
