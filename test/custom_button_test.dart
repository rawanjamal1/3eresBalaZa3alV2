import 'package:eres_bala_zaal/components/button.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<MethodCall> hapticRequests;
  late int presses;

  setUp(() {
    presses = 0;
    hapticRequests = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') hapticRequests.add(call);
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });
  });

  Future<void> openButton(
    WidgetTester tester, {
    bool enabled = true,
    bool outlined = false,
    FocusNode? focusNode,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CustomButton(
              label: 'Continue',
              outlined: outlined,
              focusNode: focusNode,
              onPressed: enabled ? () => presses++ : null,
            ),
          ),
        ),
      ),
    );
  }

  final button = find.byType(CustomButton);

  double scale(WidgetTester tester) {
    final transition = find.descendant(
      of: button,
      matching: find.byType(ScaleTransition),
    );
    return tester.widget<ScaleTransition>(transition).scale.value;
  }

  void expectLightImpact() {
    expect(hapticRequests, hasLength(1));
    expect(hapticRequests.single.arguments, 'HapticFeedbackType.lightImpact');
  }

  testWidgets('Press and release animate the button scale', (tester) async {
    await openButton(tester);
    expect(scale(tester), 1.0);

    final gesture = await tester.startGesture(tester.getCenter(button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(scale(tester), allOf(greaterThan(0.96), lessThan(1.0)));
    expect(presses, 0);
    expect(hapticRequests, isEmpty);
    await tester.pumpAndSettle();
    expect(scale(tester), closeTo(0.96, 0.0001));

    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(scale(tester), allOf(greaterThan(0.96), lessThan(1.0)));
    await tester.pumpAndSettle();
    expect(scale(tester), 1.0);
    expect(presses, 1);
    expectLightImpact();
  });

  testWidgets('Canceled press restores scale without activating', (
    tester,
  ) async {
    await openButton(tester, outlined: true);
    final gesture = await tester.startGesture(tester.getCenter(button));
    await tester.pumpAndSettle();
    expect(scale(tester), closeTo(0.96, 0.0001));

    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(scale(tester), 1.0);
    expect(presses, 0);
    expect(hapticRequests, isEmpty);
  });

  for (final outlined in [false, true]) {
    final style = outlined ? 'outlined' : 'filled';
    testWidgets('Disabled $style button ignores pointer and keyboard', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await openButton(
        tester,
        enabled: false,
        outlined: outlined,
        focusNode: focusNode,
      );
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pumpAndSettle();
      expect(scale(tester), 1.0);
      await gesture.up();

      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(presses, 0);
      expect(hapticRequests, isEmpty);
    });
  }

  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    final keyName = key == LogicalKeyboardKey.enter ? 'Enter' : 'Space';
    testWidgets('$keyName activates the focused button once', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await openButton(tester, focusNode: focusNode);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      await tester.sendKeyEvent(key);
      expect(presses, 1);
      expectLightImpact();
    });
  }

  testWidgets('Secondary mouse press does not animate or activate', (
    tester,
  ) async {
    await openButton(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(button),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await tester.pumpAndSettle();
    expect(scale(tester), 1.0);
    await gesture.up();
    expect(presses, 0);
    expect(hapticRequests, isEmpty);
  });
}
