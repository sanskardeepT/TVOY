import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tvoy/main.dart';

void _useReducedMotion(WidgetTester tester) {
  tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
}

Future<void> _reachAgeAndTerms(WidgetTester tester) async {
  await tester.pumpWidget(const TVOYApp());
  await tester.pumpAndSettle();

  await tester.tap(find.text('Enter the night'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('See how it works'));
  await tester.tap(find.text('See how it works'));
  await tester.pumpAndSettle();
}

Future<void> _reachProfileSetup(WidgetTester tester) async {
  await _reachAgeAndTerms(tester);
  await tester.ensureVisible(find.text('I am 18 or older'));
  await tester.tap(find.text('I am 18 or older'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(
    find.text('I accept the preview rules and privacy note'),
  );
  await tester.tap(find.text('I accept the preview rules and privacy note'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Continue'));
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

Future<void> _reachHome(WidgetTester tester) async {
  await _reachProfileSetup(tester);
  await tester.ensureVisible(find.text('Continue with this name'));
  await tester.tap(find.text('Continue with this name'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Skip for now'));
  await tester.tap(find.text('Skip for now'));
  await tester.pumpAndSettle();
}

Future<void> _openComposer(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Write a letter'));
  await tester.tap(find.text('Write a letter'));
  await tester.pumpAndSettle();
}

Future<void> _sendAndReturnToComposer(
  WidgetTester tester,
  String message,
) async {
  await tester.enterText(find.byType(TextField).first, message);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Send firefly'));
  await tester.tap(find.text('Send firefly'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Continue preview'));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Back'));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Back'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('cinematic first screen has no debug navigation controls', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await tester.pumpWidget(const TVOYApp());
    await tester.pumpAndSettle();

    expect(find.text('A quiet place to send a small truth.'), findsOneWidget);
    expect(find.text('Enter the night'), findsOneWidget);
    expect(find.bySemanticsLabel('Firefly mark'), findsWidgets);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byTooltip('Browse prototype screens'), findsNothing);
    expect(find.byTooltip('Preview screen state'), findsNothing);
  });

  testWidgets('adult gate and preview-rules acceptance are required', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await _reachAgeAndTerms(tester);

    expect(find.text('Choose your date of birth'), findsNothing);
    expect(find.text('I am 18 or older'), findsOneWidget);
    final continueButton = find.widgetWithText(FilledButton, 'Continue');
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.ensureVisible(
      find.text('Read terms, privacy, and safety notes'),
    );
    await tester.tap(find.text('Read terms, privacy, and safety notes'));
    await tester.pumpAndSettle();
    expect(find.text('Terms and privacy.'), findsOneWidget);
    expect(
      find.text('This is a product preview, not a legal policy.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('I am 18 or older'));
    await tester.tap(find.text('I am 18 or older'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    await tester.ensureVisible(
      find.text('I accept the preview rules and privacy note'),
    );
    await tester.tap(find.text('I accept the preview rules and privacy note'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);
  });

  testWidgets('setup offers same-or-any matching and original handles', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await _reachProfileSetup(tester);

    expect(find.text('Same age group'), findsOneWidget);
    expect(find.text('Any adult age'), findsOneWidget);
    expect(find.text('Same gender'), findsOneWidget);
    expect(find.text('Any gender'), findsOneWidget);
    expect(find.text('Different gender'), findsNothing);
    expect(find.text('Fernlight'), findsOneWidget);

    final changeHandleButton = find.byTooltip('Choose a different handle');
    await tester.ensureVisible(changeHandleButton);
    await tester.tap(changeHandleButton);
    await tester.pumpAndSettle();
    expect(find.text('PineEcho'), findsOneWidget);
  });

  testWidgets('letter preview flows from writing to arrival', (tester) async {
    _useReducedMotion(tester);
    await _reachHome(tester);
    await _openComposer(tester);

    await tester.enterText(find.byType(TextField).first, 'A small true thing.');
    await tester.pumpAndSettle();
    expect(find.text('19/500'), findsOneWidget);
    await tester.ensureVisible(find.text('Send firefly'));
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Send firefly'),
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

  testWidgets('ambient fireflies settle when reduced motion is enabled', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await _reachHome(tester);

    expect(find.text('Write into the quiet.'), findsOneWidget);
  });

  testWidgets('home maps unopened letters to animated named fireflies', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await _reachHome(tester);

    expect(find.text('3 unopened letters'), findsOneWidget);
    for (final sender in ['Mira', 'PineEcho', 'River']) {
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
    for (final sender in ['Mira', 'PineEcho', 'River']) {
      expect(find.text(sender), findsOneWidget);
    }
  });

  testWidgets('contact details trigger a warning and disable letter sending', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await _reachHome(tester);
    await _openComposer(tester);
    await tester.enterText(
      find.byType(TextField).first,
      'Write to me at hello@example.com',
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Please remove contact details'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Send firefly'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets(
    'five free letters are followed by an optional rewarded preview',
    (tester) async {
      _useReducedMotion(tester);
      await _reachHome(tester);
      await _openComposer(tester);

      for (var index = 0; index < 5; index++) {
        await _sendAndReturnToComposer(tester, 'A brief note number $index.');
      }

      expect(
        find.text('Your five free letters are sent for today.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byType(TextField).first,
        'One more small note.',
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Send firefly'),
            )
            .onPressed,
        isNull,
      );

      await tester.ensureVisible(find.text('Preview an optional rewarded ad'));
      await tester.tap(find.text('Preview an optional rewarded ad'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('No ad plays in this preview.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Grant one preview send'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 preview bonus available'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Send firefly'),
            )
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets('chat shows no online or read-receipt status', (tester) async {
    _useReducedMotion(tester);
    await _reachHome(tester);

    await tester.tap(find.text('Letters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mira'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Seen'), findsNothing);
    expect(find.textContaining('online'), findsNothing);
    expect(find.textContaining('offline'), findsNothing);
    expect(find.text('A sample exchange · not a real chat'), findsOneWidget);
  });

  testWidgets('settings disclose unavailable account and purchase actions', (
    tester,
  ) async {
    _useReducedMotion(tester);
    await _reachHome(tester);

    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Switch Google account'));
    await tester.tap(find.text('Switch Google account'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Google sign-in is not connected, so no account can be switched here.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('TVOY Plus'));
    await tester.tap(find.text('TVOY Plus'));
    await tester.pumpAndSettle();
    expect(find.textContaining('There is no price, purchase'), findsOneWidget);
    expect(find.text('Purchases are not connected'), findsOneWidget);
  });
}
