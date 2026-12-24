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

    expect(find.text('Write into the quiet.'), findsOneWidget);
    expect(find.bySemanticsLabel('Firefly mark'), findsWidgets);
    await tester.ensureVisible(find.text('Write a letter'));
    await tester.tap(find.text('Write a letter'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'A small true thing.');
    await tester.pumpAndSettle();
    expect(find.text('19/500'), findsOneWidget);
    await tester.ensureVisible(find.text('Send firefly'));
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(
              of: find.text('Send firefly'),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Send firefly'));
    await tester.pumpAndSettle();
    expect(find.text('Your words are floating…'), findsOneWidget);

    await tester.tap(find.text('Continue preview'));
    await tester.pumpAndSettle();
    expect(find.text('A firefly arrived.'), findsOneWidget);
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
    expect(find.text('That firefly got lost'), findsOneWidget);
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

    expect(find.text('Write into the quiet.'), findsOneWidget);
  });

  testWidgets('home maps unopened letters to animated named fireflies', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await tester.pumpWidget(const TVOYApp());
    await tester.pumpAndSettle();

    expect(find.text('3 unopened letters'), findsOneWidget);
    for (final sender in ['Mira', 'DuskReader', 'River']) {
      expect(
        find.bySemanticsLabel('Unopened letter from $sender'),
        findsOneWidget,
      );
    }

    await tester.tap(find.bySemanticsLabel('Unopened letter from Mira'));
    await tester.pumpAndSettle();
    expect(
      find.text('Sample inbox · not live people or messages.'),
      findsOneWidget,
    );
    for (final sender in ['Mira', 'DuskReader', 'River']) {
      expect(find.text(sender), findsOneWidget);
    }
  });

  testWidgets('profile filters are selectable for age and gender', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await tester.pumpWidget(const TVOYApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Browse prototype screens'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make this yours'));
    await tester.pumpAndSettle();

    expect(find.text('WHO CAN SEND LETTERS TO YOU?'), findsOneWidget);
    await tester.ensureVisible(find.text('Similar age'));
    await tester.tap(find.text('Similar age'));
    await tester.pumpAndSettle();
    var ageChoice = tester.widget<ChoiceChip>(
      find.ancestor(
        of: find.text('Similar age'),
        matching: find.byType(ChoiceChip),
      ),
    );
    expect(ageChoice.selected, isTrue);

    await tester.ensureVisible(find.text('Different gender'));
    await tester.tap(find.text('Different gender'));
    await tester.pumpAndSettle();
    final genderChoice = tester.widget<ChoiceChip>(
      find.ancestor(
        of: find.text('Different gender'),
        matching: find.byType(ChoiceChip),
      ),
    );
    expect(genderChoice.selected, isTrue);
  });

  testWidgets(
    'letters can widen their pool without bypassing recipient filters',
    (tester) async {
      _useReducedMotion(tester);
      await tester.pumpWidget(const TVOYApp());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Write a letter'));
      await tester.tap(find.text('Write a letter'));
      await tester.pumpAndSettle();

      expect(find.text('Similar age'), findsOneWidget);
      expect(find.text('Different gender'), findsOneWidget);
      expect(
        find.textContaining('Their own inbox preferences still apply.'),
        findsOneWidget,
      );
      final broadenSwitch = find.widgetWithText(
        SwitchListTile,
        'Widen the pool if no one fits',
      );
      expect(tester.widget<SwitchListTile>(broadenSwitch).value, isTrue);

      await tester.ensureVisible(broadenSwitch);
      await tester.tap(broadenSwitch);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(broadenSwitch).value, isFalse);
    },
  );
}
