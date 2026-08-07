import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartspend/core/theme/app_theme.dart';
import 'package:smartspend/features/shopping/screens/shopping_list_screen.dart';

Widget _wrap() =>
    MaterialApp(theme: AppTheme.light(), home: const ShoppingListScreen());

/// Types a name/price into the first (Market) add-item form and submits.
Future<void> _addMarketItem(
  WidgetTester tester, {
  required String name,
  required String price,
}) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), name);
  await tester.enterText(fields.at(1), price);
  await tester.tap(find.byIcon(Icons.check_rounded).hitTestable().last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders header, budget and summary cards', (tester) async {
    await tester.pumpWidget(_wrap());

    expect(find.text('Orodha Yangu 🛒'), findsOneWidget);
    expect(find.text('Simamia Manunuzi'), findsOneWidget);
    expect(find.text('Bajeti'), findsOneWidget);
    expect(find.text('Vitu Vyote'), findsOneWidget);
    expect(find.text('Waliochaguliwa'), findsOneWidget);
    expect(find.byIcon(Icons.picture_as_pdf_rounded), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
  });

  testWidgets('starts empty so the user fills in their own plan', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());

    // Market is expanded by default and has nothing in it.
    expect(
      find.text('Hakuna bidhaa bado. Ongeza kwanza kwenye fomu.').hitTestable(),
      findsWidgets,
    );
    // Only the (disabled) header action exists — no per-category Clean yet.
    expect(find.text('Clean'), findsOneWidget);
    final headerClean = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.cleaning_services_rounded),
        matching: find.byType(IconButton),
      ),
    );
    expect(headerClean.onPressed, isNull);
    // The budget is unset until the user enters one.
    expect(find.text('TSh 0'), findsWidgets);
  });

  testWidgets('collapsed categories hide the empty hint until tapped', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());

    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Electronics'),
      300,
      scrollable: list,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Electronics'));
    await tester.pumpAndSettle();
    expect(
      find.text('Hakuna bidhaa bado. Ongeza kwanza kwenye fomu.').hitTestable(),
      findsWidgets,
    );
  });

  testWidgets('checking an item updates the summary count', (tester) async {
    tester.view.physicalSize = const Size(1200, 8000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap());
    await _addMarketItem(tester, name: 'Kabichi', price: '15000');

    final checkbox = find.byType(Checkbox).first;
    await tester.ensureVisible(checkbox);
    await tester.pumpAndSettle();
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    expect(find.text('1'), findsWidgets);
  });

  testWidgets('add-item form appends a new item', (tester) async {
    // Tall viewport so the whole list (including the Market add-item form)
    // is laid out on screen without needing to scroll.
    tester.view.physicalSize = const Size(1200, 8000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap());
    await _addMarketItem(tester, name: 'Mchele', price: '22000');

    expect(find.text('Mchele'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('Clean empties the category it belongs to', (tester) async {
    tester.view.physicalSize = const Size(1200, 8000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap());
    await _addMarketItem(tester, name: 'Nyanya', price: '8000');
    expect(find.text('Nyanya'), findsOneWidget);

    // A second Clean appears on the category once it holds something.
    expect(find.text('Clean'), findsNWidgets(2));
    await tester.tap(find.text('Clean').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Futa').last);
    await tester.pumpAndSettle();

    expect(find.text('Nyanya'), findsNothing);
    expect(find.text('Clean'), findsOneWidget);
  });

  testWidgets('budget is editable via the dialog', (tester) async {
    tester.view.physicalSize = const Size(1200, 8000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap());
    expect(find.text('TSh 0'), findsWidgets);

    await tester.tap(find.text('Bajeti'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);

    final field = find.descendant(of: dialog, matching: find.byType(TextField));
    await tester.enterText(field, '700000');
    await tester.tap(find.text('Hifadhi'));
    await tester.pumpAndSettle();

    expect(find.text('TSh 700,000'), findsOneWidget);
  });
}
