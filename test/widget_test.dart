import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clozt/main.dart';
import 'package:clozt/router.dart';

void main() {

  // test 1: retrieve initial list 
  testWidgets('toggling laundry in detail updates the wardrobe screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: CloztApp(router: createRouter())),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Total: 4 · Available: 3 · In laundry: 1'),
      findsOneWidget,
    );

    await tester.tap(find.text('Oxford shirt'));
    await tester.pumpAndSettle();

    expect(find.text('Status: Available'), findsOneWidget);
    await tester.tap(find.text('Mark as in laundry'));
    await tester.pumpAndSettle();

    expect(find.text('Status: In laundry'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(
      find.text('Total: 4 · Available: 2 · In laundry: 2'),
      findsOneWidget,
    );
  });

  // test 2: add a garment with a custom color 
  testWidgets('adding a garment with a custom color shows it in the wardrobe', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: CloztApp(router: createRouter())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add garment'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Linen overshirt',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Color'),
      'Olive',
    );

    await tester.tap(find.text('Save garment'));
    await tester.pumpAndSettle();

    expect(find.text('Linen overshirt'), findsOneWidget);
    expect(find.text('Top · Olive · Medium'), findsOneWidget);
  });

  // test 3: test the "Not Found" scren
  testWidgets('unknown garment ID and unknown route show NotFoundScreen', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: CloztApp(
          router: createRouter(initialLocation: '/garments/unknown-id'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Garment or page not found.'), findsOneWidget);

    await tester.tap(find.text('Back to wardrobe'));
    await tester.pumpAndSettle();

    expect(find.text('Clozt Wardrobe'), findsOneWidget);
  });
}