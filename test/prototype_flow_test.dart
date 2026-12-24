import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tvoy/main.dart';

void _useReducedMotion(WidgetTester tester) {
  tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
}

void main() {
  testWidgets('letter preview flows from writing to arrival', (tester) async {
    _useReducedMotion(tester);
    await tester.pumpWidget(const TVOYApp());
    await tester.pumpAndSettle();

    expect(find.text('The night is yours.'), findsOneWidget);
    await tester.ensureVisible(find.text('Write a letter'));
    await tester.tap(find.text('Write a letter'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'A small true thing.');
    await tester.pumpAndSettle();
    expect(find.text('19/500'), findsOneWidget);
    await tester.ensureVisible(find.text('Send lantern'));
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(
              of: find.text('Send lantern'),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Send lantern'));
    await tester.pumpAndSettle();
    expect(find.text('Your words are floating…'), findsOneWidget);

    await tester.tap(find.text('Continue preview'));
    await tester.pumpAndSettle();
    expect(find.text('A lantern arrived.'), findsOneWidget);
    expect(find.text('SAMPLE INTERACTION · NOT A LIVE LETTER'), findsOneWidget);
  });

  testWidgets('prototype state menu previews offline and error states', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await tester.pumpWidget(const TVOYApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Preview screen state'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offline state'));
    await tester.pumpAndSettle();
    expect(find.text('The wind stopped'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Preview screen state'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Error state'));
    await tester.pumpAndSettle();
    expect(find.text('That lantern got lost'), findsOneWidget);
  });

  testWidgets('chat safety menu opens the report sheet', (tester) async {
    _useReducedMotion(tester);
    await tester.pumpWidget(const TVOYApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Browse prototype screens'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('A quiet conversation'),
      320,
      scrollable: find.descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.text('A quiet conversation'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Conversation safety'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report or block'));
    await tester.pumpAndSettle();

    expect(find.text('Keep the night kind.'), findsOneWidget);
    expect(find.text('Harassment or bullying'), findsOneWidget);
  });

  testWidgets('ambient fireflies settle when reduced motion is enabled', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await tester.pumpWidget(const TVOYApp());
    await tester.pumpAndSettle();

    expect(find.text('The night is yours.'), findsOneWidget);
  });
}
