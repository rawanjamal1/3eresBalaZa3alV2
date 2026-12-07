import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:eres_bala_zaal/components/button.dart';
import 'package:eres_bala_zaal/dashboard.dart';
import 'package:eres_bala_zaal/models/wedding.dart';
import 'package:eres_bala_zaal/seating.dart';
import 'package:eres_bala_zaal/theme/app_theme.dart';
import 'package:eres_bala_zaal/welcome.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<Object?> hapticRequests;

  setUp(() {
    hapticRequests = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        hapticRequests.add(call.arguments);
      }
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });
  });

  for (final dark in [false, true]) {
    final themeName = dark ? 'dark' : 'light';
    testWidgets(
      'Welcome keeps its design and opens Dashboard in $themeName mode',
      (tester) async {
        tester.view.physicalSize = const Size(800, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final theme = dark ? AppTheme.dark : AppTheme.light;
        await tester.pumpWidget(
          ThemeProvider(
            initTheme: theme,
            builder: (context, theme) => MaterialApp(
              theme: theme,
              home: const Welcome(mascot: SizedBox.shrink()),
            ),
          ),
        );

        final button = find.widgetWithText(CustomButton, 'يلا بلا مشاكل');
        final label = find.text('يلا بلا مشاكل');
        expect(
        tester.getSemantics(label),
          containsSemantics(
            label: 'يلا بلا مشاكل',
            isButton: true,
            hasTapAction: true,
          ),
        );
        final arrow = find.descendant(
          of: button,
          matching: find.byIcon(Icons.arrow_back_rounded),
        );
        final heart = find.descendant(
          of: button,
          matching: find.byIcon(Icons.favorite_border_rounded),
        );
        expect(tester.getSize(button), const Size(372, 58));
        expect(
          tester.getCenter(arrow).dx,
          lessThan(tester.getCenter(label).dx),
        );
        expect(
          tester.getCenter(heart).dx,
          greaterThan(tester.getCenter(label).dx),
        );
        expect(tester.widget<Text>(label).style!.fontFamily, 'Alexandria');
        expect(tester.widget<Text>(label).style!.fontSize, 18);

        final materialButton = tester.widget<ElevatedButton>(
          find.descendant(of: button, matching: find.byType(ElevatedButton)),
        );
        const states = <WidgetState>{};
        expect(
          materialButton.style!.backgroundColor!.resolve(states),
          theme.colorScheme.primary,
        );
        expect(
          materialButton.style!.foregroundColor!.resolve(states),
          theme.colorScheme.onPrimary,
        );
        expect(materialButton.style!.elevation!.resolve(states), 0);
        expect(
          materialButton.style!.shape!.resolve(states),
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );

        if (dark) {
          // The theme toggle is above the main button in the tab order.
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        } else {
          await tester.tap(button);
        }
        await tester.pump();
        expect(find.byType(Dashboard), findsOneWidget);
        expect(hapticRequests, ['HapticFeedbackType.lightImpact']);
      },
    );
  }

  testWidgets('Export PDF uses the premium button and shares a generated PDF', (
    tester,
  ) async {
    const printing = MethodChannel('net.nfet.printing');
    final shareCalls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(printing, (
      call,
    ) async {
      shareCalls.add(call);
      return 1;
    });
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        printing,
        null,
      );
    });
    await tester.pumpWidget(
      ThemeProvider(
        initTheme: AppTheme.light,
        builder: (context, theme) => MaterialApp(
          theme: theme,
          home: Seating(wedding: Wedding(totalGuests: 6, seatsPerTable: 3)),
        ),
      ),
    );

    final button = find.widgetWithText(CustomButton, 'Export PDF');
    expect(
      find.descendant(
        of: button,
        matching: find.byIcon(Icons.picture_as_pdf_outlined),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Export PDF')),
      containsSemantics(
        label: 'Export PDF',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(button);
    await tester.pumpAndSettle();
    final call = shareCalls.single;
    expect(call.method, 'sharePdf');
    expect(call.arguments['name'], 'wedding-seating-arrangement.pdf');
    expect(call.arguments['doc'], isA<Uint8List>());
    expect(
      String.fromCharCodes((call.arguments['doc'] as Uint8List).take(5)),
      '%PDF-',
    );
    expect(hapticRequests, ['HapticFeedbackType.lightImpact']);
  });
}
