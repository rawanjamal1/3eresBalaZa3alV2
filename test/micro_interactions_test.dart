import 'dart:ui' show PointerDeviceKind;

import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:eres_bala_zaal/components/counter_card.dart';
import 'package:eres_bala_zaal/components/feature.dart';
import 'package:eres_bala_zaal/components/table_card.dart';
import 'package:eres_bala_zaal/models/wedding.dart';
import 'package:eres_bala_zaal/seating.dart';
import 'package:eres_bala_zaal/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'toast_test_helpers.dart';

void main() {
  Future<void> showWidget(
    WidgetTester tester,
    Widget child, {
    bool reducedMotion = false,
    bool dark = false,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: dark ? AppTheme.dark : AppTheme.light,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: reducedMotion),
            child: child!,
          );
        },
        home: Scaffold(
          body: Center(child: SizedBox(width: 200, child: child)),
        ),
      ),
    );
  }

  double featureScale(WidgetTester tester) {
    final transition = find.descendant(
      of: find.byType(Feature),
      matching: find.byType(ScaleTransition),
    );
    return tester.widget<ScaleTransition>(transition).scale.value;
  }

  testWidgets('Feature press and cancel animate without resizing the card', (
    tester,
  ) async {
    int opened = 0;
    await showWidget(
      tester,
      Feature(
        title: 'هندسة المعازيم',
        subtitle: 'Seating Planner',
        icon: Icons.event_seat_outlined,
        onTap: () => opened++,
      ),
    );
    final card = find.byType(Feature);
    final originalSize = tester.getSize(card);
    final gesture = await tester.startGesture(tester.getCenter(card));
    await tester.pumpAndSettle();
    expect(featureScale(tester), closeTo(0.98, 0.001));
    expect(tester.getSize(card), originalSize);

    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(featureScale(tester), 1.0);
    expect(opened, 0);

    await tester.tap(find.byType(InkWell));
    await tester.pumpAndSettle();
    expect(opened, 1);
  });

  testWidgets('Feature keeps mouse and keyboard feedback with reduced motion', (
    tester,
  ) async {
    int opened = 0;
    await showWidget(
      tester,
      Feature(
        title: 'هندسة المعازيم',
        subtitle: 'Seating Planner',
        icon: Icons.event_seat_outlined,
        onTap: () => opened++,
      ),
      reducedMotion: true,
      dark: true,
    );
    BorderSide border() {
      final shape = tester.widget<Card>(find.byType(Card)).shape;
      return (shape! as RoundedRectangleBorder).side;
    }

    final colors = AppTheme.dark.colorScheme;
    expect(border().color, colors.outlineVariant);
    final ink = tester.widget<InkWell>(find.byType(InkWell));
    expect(ink.hoverColor, colors.primary.withValues(alpha: 0.08));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(Feature)));
    await tester.pumpAndSettle();
    expect(featureScale(tester), 1.0);
    expect(opened, 0);
    await mouse.removePointer();

    final press = await tester.startGesture(
      tester.getCenter(find.byType(Feature)),
    );
    await tester.pumpAndSettle();
    expect(featureScale(tester), 1.0);
    await press.cancel();
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(border(), BorderSide(color: colors.primary, width: 2));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(opened, 1);
  });

  testWidgets('Table selection and visible chairs animate only when changed', (
    tester,
  ) async {
    Future<void> showTable(
      int occupied, {
      bool selected = false,
      bool reduced = false,
    }) {
      return showWidget(
        tester,
        SizedBox(
          height: 190,
          child: TableCard(
            number: 1,
            seats: 40,
            occupied: occupied,
            selected: selected,
            isVip: true,
            onTap: () {},
          ),
        ),
        reducedMotion: reduced,
        dark: true,
      );
    }

    final containers = find.byType(AnimatedContainer);
    BoxDecoration decorationAt(int index) {
      final box = find
          .descendant(
            of: containers.at(index),
            matching: find.byType(DecoratedBox),
          )
          .first;
      return tester.widget<DecoratedBox>(box).decoration as BoxDecoration;
    }

    await showTable(31);
    final empty = decorationAt(32).color;
    final tableColor = decorationAt(0).color;
    final occupiedColor = AppTheme.dark.colorScheme.secondary;
    expect(containers, findsNWidgets(33));
    expect(find.text('عرض 32 من 40 كرسي'), findsOneWidget);
    expect(find.text('VIP 1'), findsOneWidget);
    expect(decorationAt(31).color, occupiedColor);

    await showTable(32, selected: true);
    await tester.pump(const Duration(milliseconds: 90));
    expect(decorationAt(32).color, isNot(anyOf(empty, occupiedColor)));
    expect(decorationAt(0).color, isNot(tableColor));
    expect(decorationAt(31).color, occupiedColor);
    await tester.pumpAndSettle();
    expect(decorationAt(32).color, occupiedColor);
    expect(decorationAt(0).color, const Color(0xFF514354));

    await showTable(33, selected: true);
    expect(find.text('33/40'), findsOneWidget);
    expect(decorationAt(32).color, occupiedColor);
    expect(tester.binding.transientCallbackCount, 0);

    await showTable(31, selected: true);
    await tester.pump(const Duration(milliseconds: 90));
    expect(decorationAt(32).color, isNot(anyOf(empty, occupiedColor)));
    await tester.pumpAndSettle();
    expect(decorationAt(32).color, empty);

    await showTable(32, reduced: true);
    expect(decorationAt(32).color, occupiedColor);
    expect(decorationAt(0).color, tableColor);
  });

  testWidgets(
    'Counter interpolates, retains dimensions, and honors reduced motion',
    (tester) async {
      Future<void> showCounter(int value, {bool reduced = false}) {
        return showWidget(
          tester,
          CounterCard(label: 'كل المعازيم', value: value),
          reducedMotion: reduced,
        );
      }

      final card = find.byType(CounterCard);
      final number = find.descendant(
        of: find.byType(TweenAnimationBuilder<int>),
        matching: find.byType(Text),
      );
      await showCounter(9);
      final size = tester.getSize(card);
      expect(find.text('9'), findsOneWidget);

      await showCounter(123);
      await tester.pump(const Duration(milliseconds: 80));
      final intermediate = int.parse(tester.widget<Text>(number).data!);
      expect(intermediate, allOf(greaterThan(9), lessThan(123)));
      expect(tester.getSize(card), size);
      expect(tester.widget<Text>(number).semanticsLabel, '123');
      await tester.pumpAndSettle();
      expect(find.text('123'), findsOneWidget);
      expect(tester.getSize(card), size);

      await showCounter(0, reduced: true);
      expect(find.text('0'), findsOneWidget);
      expect(tester.getSize(card), size);
    },
  );

  testWidgets(
    'Seating animates progress after booking, deletion, undo and settings edits',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final wedding = Wedding(totalGuests: 8, seatsPerTable: 4);
      await tester.pumpWidget(
        ThemeProvider(
          initTheme: AppTheme.light,
          builder: (context, theme) => MaterialApp(
            theme: theme,
            home: Seating(wedding: wedding, openInitialPopup: true),
          ),
        ),
      );

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      double fill() {
        final bar = find.byType(LinearProgressIndicator);
        return tester.widget<LinearProgressIndicator>(bar).value!;
      }

      final inputs = find.byType(TextFormField);
      await tester.enterText(inputs.at(0), 'Ali');
      await tester.enterText(inputs.at(1), 'Ahmad');
      final book = find.text('احجزله كرسي');
      await tester.ensureVisible(book);
      await tester.tap(book);
      await tester.pump();
      expect(wedding.totalSeated, 1);
      expect(find.text('13%'), findsOneWidget);
      expect(fill(), 0.0);
      await tester.pump(const Duration(milliseconds: 90));
      expect(fill(), allOf(greaterThan(0.0), lessThan(0.125)));
      await tester.pumpAndSettle();
      expect(fill(), 0.125);

      await tap(find.byTooltip('نقل المعزوم'));
      await tap(find.text('طاولة 2 — 0/4'));
      expect(wedding.tables[1].occupied, 1);
      expect(fill(), 0.125);
      await tap(find.byTooltip('إغلاق'));
      await tap(find.byType(TableCard).last);
      await tap(find.byTooltip('حذف المعزوم'));
      await tap(find.text('إلغاء حجز الكرسي'));
      expect(wedding.totalSeated, 0);
      expect(fill(), 0.0);
      await tap(find.byTooltip('إغلاق'));
      await tap(find.text('تراجع عن آخر تعديل'));
      expect(wedding.totalSeated, 1);
      expect(fill(), 0.125);
      await tap(find.text('عدّل إعدادات العرس'));
      await tester.enterText(inputs.at(0), '4');
      await tap(find.text('احفظ الإعدادات'));
      await tap(find.text('أكّد التعديل'));
      expect(find.text('25%'), findsOneWidget);
      expect(fill(), 0.25);
      await closeToast(tester);
    },
  );

  testWidgets(
    'Reduced-motion progress jumps to the correct value and tables stay lazy',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final wedding = Wedding(totalGuests: 100, seatsPerTable: 1);
      late StateSetter refresh;
      await tester.pumpWidget(
        ThemeProvider(
          initTheme: AppTheme.dark,
          builder: (context, theme) => MaterialApp(
            theme: theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: StatefulBuilder(
              builder: (context, setState) {
                refresh = setState;
                return Seating(wedding: wedding);
              },
            ),
          ),
        ),
      );
      expect(
        find.byType(TableCard).evaluate().length,
        allOf(greaterThan(0), lessThan(wedding.tableCount)),
      );

      refresh(() {
        expect(
          wedding.addGuest(
            table: wedding.tables.first,
            firstName: 'Ali',
            lastName: 'Ahmad',
            group: '',
          ),
          isNull,
        );
      });
      await tester.pump();
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 0.01);
      expect(bar.semanticsValue, '1%');
    },
  );
}
