import 'package:clozt/data/in_memory_wardrobe_repository.dart';
import 'package:clozt/main.dart';
import 'package:clozt/router.dart';
import 'package:clozt/state/wardrobe_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app({String initialLocation = '/'}) => ProviderScope(
  overrides: [
    wardrobeRepositoryProvider.overrideWithValue(InMemoryWardrobeRepository()),
  ],
  child: CloztApp(router: createRouter(initialLocation: initialLocation)),
);

void main() {
  testWidgets('laundry status updates in detail and wardrobe', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.text('Total: 4 · Available: 3 · In laundry: 1'), findsOneWidget);

    await tester.tap(find.text('Oxford shirt'));
    await tester.pumpAndSettle();
    expect(find.text('Available'), findsOneWidget);
    await tester.tap(find.text('Mark as in laundry'));
    await tester.pumpAndSettle();
    expect(find.text('In laundry'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Total: 4 · Available: 2 · In laundry: 2'), findsOneWidget);
  });

  testWidgets('adding a garment with a custom color shows it in the wardrobe', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add garment'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Linen overshirt');
    await tester.enterText(find.widgetWithText(TextFormField, 'Color'), 'Olive');
    await tester.tap(find.text('Save garment'));
    await tester.pumpAndSettle();

    expect(find.text('Linen overshirt'), findsOneWidget);
    expect(find.text('Top · Olive · Medium'), findsOneWidget);
  });

  testWidgets('editing a garment saves updated tags', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oxford shirt'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit garment'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Oxford shirt edited');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('Oxford shirt edited'), findsOneWidget);
    expect(find.text('Top'), findsOneWidget);
  });

  testWidgets('unknown garment ID shows NotFoundScreen', (tester) async {
    await tester.pumpWidget(_app(initialLocation: '/garments/unknown-id'));
    await tester.pumpAndSettle();
    expect(find.text('Garment or page not found.'), findsOneWidget);

    await tester.tap(find.text('Back to wardrobe'));
    await tester.pumpAndSettle();
    expect(find.text('Clozt Wardrobe'), findsOneWidget);
  });
}
