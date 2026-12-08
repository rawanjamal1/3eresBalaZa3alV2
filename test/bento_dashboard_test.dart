import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:eres_bala_zaal/components/counter_card.dart';
import 'package:eres_bala_zaal/components/dashboard_hero.dart';
import 'package:eres_bala_zaal/components/feature.dart';
import 'package:eres_bala_zaal/dashboard.dart';
import 'package:eres_bala_zaal/guest_list.dart';
import 'package:eres_bala_zaal/models/wedding.dart';
import 'package:eres_bala_zaal/seating.dart';
import 'package:eres_bala_zaal/setup.dart';
import 'package:eres_bala_zaal/theme/app_theme.dart';
import 'package:eres_bala_zaal/theme/colors.dart';
import 'package:eres_bala_zaal/welcome.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'toast_test_helpers.dart';

void main() {
  Future<void> openScreen(
    WidgetTester tester, {
    Widget screen = const Dashboard(),
    double width = 768,
    double height = 880,
    bool dark = false,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ThemeProvider(
        initTheme: dark ? AppTheme.dark : AppTheme.light,
        builder: (context, theme) => MaterialApp(theme: theme, home: screen),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final hero = find.byType(DashboardHero);
  final seatingFeature = find.widgetWithText(Feature, 'هندسة المعازيم');
  const labels = {
    'هندسة المعازيم': 'Seating Planner',
    'لائحة المعازيم': 'Guest Management',
    'مين وصل؟': 'Attendance',
    'هندسة القاعة': 'Hall Designer',
    'دعوات بلا زعل': 'Invitations',
    'حسابات العرس': 'Wedding Budget',
    'شو بعد ناقصنا؟': 'Checklist',
  };

  for (final width in [320.0, 390.0, 393.0, 768.0, 1440.0]) {
    testWidgets('Bento displays all seven cards at ${width.toInt()} px', (
      tester,
    ) async {
      final dark = width == 390 || width == 1440;
      const mascot = SizedBox(key: ValueKey('hero mascot'));
      await openScreen(
        tester,
        screen: const Dashboard(mascot: mascot),
        width: width,
        height: width == 393 ? 852 : 880,
        dark: dark,
      );
      expect(find.byType(Feature), findsNWidgets(7));
      expect(find.text('العرس عَ ذوقك!'), findsOneWidget);
      expect(find.text('كل التفاصيل بإيدك... والزعل ممنوع'), findsOneWidget);
      expect(find.textContaining('يلا نبلّش التحضيرات!'), findsOneWidget);
      expect(find.byType(CounterCard), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(Directionality.of(tester.element(hero)), TextDirection.rtl);
      final mascotBounds = tester.getRect(
        find.byKey(const ValueKey('hero mascot')),
      );
      expect(mascotBounds.size, Size.square(width == 320 ? 80 : 117.5));
      final heroBounds = tester.getRect(hero);
      expect(heroBounds.contains(mascotBounds.topLeft), isTrue);
      expect(heroBounds.contains(mascotBounds.bottomRight), isTrue);
      if (width == 1440) {
        final headingBounds = tester.getRect(find.text('العرس عَ ذوقك!'));
        expect(headingBounds.right - mascotBounds.left, lessThanOrEqualTo(570));
      }

      final primarySize = tester.getSize(seatingFeature);
      final primaryArea = primarySize.width * primarySize.height;
      for (final entry in labels.entries) {
        final feature = find.widgetWithText(Feature, entry.key);
        final size = tester.getSize(feature);
        if (entry.key != 'هندسة المعازيم') {
          expect(size.width * size.height, lessThan(primaryArea));
        }
        for (final label in [entry.key, entry.value]) {
          final labelBounds = tester.getRect(find.text(label));
          final cardBounds = tester.getRect(feature).inflate(0.01);
          expect(cardBounds.contains(labelBounds.topLeft), isTrue);
          expect(cardBounds.contains(labelBounds.bottomRight), isTrue);
          expect(labelBounds.left, greaterThanOrEqualTo(0));
          expect(labelBounds.right, lessThanOrEqualTo(width));
        }
      }

      final card = tester.widget<Card>(
        find.descendant(of: seatingFeature, matching: find.byType(Card)),
      );
      final theme = dark ? AppTheme.dark : AppTheme.light;
      expect(card.color, theme.colorScheme.primary);
      for (final title in ['المعازيم', 'التجهيزات', 'التخطيط']) {
        final heading = tester.widget<Text>(find.text(title));
        expect(
          heading.style!.color,
          dark ? theme.colorScheme.primary : AppColors.bronze,
        );
      }
      final hall = find.widgetWithText(Feature, 'هندسة القاعة');
      if (width >= 768) {
        expect(
          tester.getCenter(seatingFeature).dx,
          greaterThan(tester.getCenter(hall).dx),
        );
      } else {
        expect(
          tester.getBottomLeft(seatingFeature).dy,
          lessThan(tester.getTopLeft(hall).dy),
        );
      }
      for (final label in labels.keys) {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        expect(target.hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Dashboard shows real statistics and refreshes them after Seating',
    (tester) async {
      await openScreen(tester, width: 390);
      await tap(tester, find.text('هندسة المعازيم'));
      expect(find.byType(Setup), findsOneWidget);
      final inputs = find.byType(TextFormField);
      await tester.enterText(inputs.at(0), '12');
      await tester.enterText(inputs.at(1), '4');
      await tester.pumpAndSettle();
      await tap(tester, find.text('وزّع قبل ما يزعلوا'));
      final seating = find.byType(Seating);
      final wedding = tester.widget<Seating>(seating).wedding;
      await tap(tester, find.text('طاولة 1'));
      await tester.enterText(inputs.at(0), 'Ali');
      await tester.enterText(inputs.at(1), 'Ahmad');
      await tap(tester, find.text('احجزله كرسي'));
      await tap(tester, find.byTooltip('إغلاق'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      void expectSummary(int total, int seated, int tables, String percentage) {
        final counters = tester.widgetList<CounterCard>(
          find.descendant(of: hero, matching: find.byType(CounterCard)),
        );
        expect(counters.map((counter) => counter.value), [
          total,
          seated,
          tables,
        ]);
        final progress = tester.widget<LinearProgressIndicator>(
          find.descendant(
            of: hero,
            matching: find.byType(LinearProgressIndicator),
          ),
        );
        expect(progress.value, seated / total);
        expect(progress.semanticsValue, percentage);
        expect(find.text(percentage), findsOneWidget);
      }

      expect(tester.widget<DashboardHero>(hero).wedding, same(wedding));
      expectSummary(12, 1, 3, '8%');

      await tap(tester, find.text('هندسة المعازيم'));
      await tap(tester, find.text('عدّل إعدادات العرس'));
      await tester.enterText(inputs.at(0), '10');
      await tester.enterText(inputs.at(1), '5');
      await tester.pumpAndSettle();
      await tap(tester, find.text('احفظ الإعدادات'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expectSummary(10, 1, 2, '10%');
      expect(find.text('انحفظت إعدادات العرس!'), findsOneWidget);
      await closeToast(tester);

      await tap(tester, find.text('لائحة المعازيم'));
      expect(
        tester.widget<GuestList>(find.byType(GuestList)).wedding,
        same(wedding),
      );
      expect(find.text('Ali Ahmad'), findsOneWidget);
    },
  );

  testWidgets(
    'Welcome supplies its mascot and Dashboard keeps the theme toggle',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      const mascot = Icon(Icons.favorite, key: ValueKey('test mascot'));
      await openScreen(tester, screen: const Welcome(mascot: mascot));
      await tap(tester, find.text('يلا بلا مشاكل'));
      expect(tester.widget<DashboardHero>(hero).mascot, same(mascot));
      expect(Theme.of(tester.element(hero)).brightness, Brightness.light);
      final mascotFinder = find.byKey(mascot.key!, skipOffstage: false);
      final welcomeMascot = find.descendant(
        of: find.byType(Welcome, skipOffstage: false),
        matching: mascotFinder,
        skipOffstage: false,
      );
      final dashboardMascot = find.descendant(of: hero, matching: mascotFinder);
      final welcomeElement = tester.element(welcomeMascot);
      final dashboardElement = tester.element(dashboardMascot);

      await tap(tester, find.byTooltip('Change theme'));
      expect(Theme.of(tester.element(hero)).brightness, Brightness.dark);
      expect((await SharedPreferences.getInstance()).getBool('isDark'), isTrue);
      expect(tester.element(welcomeMascot), same(welcomeElement));
      expect(tester.element(dashboardMascot), same(dashboardElement));
    },
  );

  testWidgets(
    'Dashboard features support keyboard activation and coming-soon feedback',
    (tester) async {
      await openScreen(tester);
      // Tab past the theme toggle to the first feature.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(Setup), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tap(tester, find.text('هندسة القاعة'));
      expect(find.text('بعدنا عم نحضّرلك هالقسم!'), findsOneWidget);
      expect(find.byType(Dashboard), findsOneWidget);
      await closeToast(tester);
    },
  );

  testWidgets('Toolbar fits a temporary 1.6 px resize during a theme switch', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await openScreen(tester, width: 393, height: 852);

    final toggle = find.byTooltip('Change theme');
    final controller = ThemeModelInheritedNotifier.of(
      tester.element(toggle),
    ).controller;
    await tester.tap(toggle);
    await tester.pump();
    expect(controller.isAnimating, isTrue);

    tester.view.devicePixelRatio = 2.5;
    tester.view.physicalSize = const Size(4, 4);
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.takeException(), isNull);

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    await tester.pumpAndSettle();
    expect(toggle.hitTestable(), findsOneWidget);
    expect(Theme.of(tester.element(toggle)).brightness, Brightness.dark);
    expect((await SharedPreferences.getInstance()).getBool('isDark'), isTrue);
  });

  testWidgets(
    'Dashboard fits desktop and mobile widths on active theme frames',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await openScreen(
        tester,
        screen: const Welcome(mascot: SizedBox.shrink()),
        width: 1440,
      );
      await tap(tester, find.text('يلا بلا مشاكل'));
      final toggle = find.byTooltip('Change theme');
      final controller = ThemeModelInheritedNotifier.of(
        tester.element(toggle),
      ).controller;

      Future<void> resize(double width) async {
        tester.view.devicePixelRatio = 3;
        tester.view.physicalSize = Size(width * 3, 852 * 3);
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull, reason: 'Viewport width $width');
      }

      for (final width in [1000.0, 768.0, 699.0, 393.0]) {
        await resize(width);
      }
      await tester.tap(toggle);
      await tester.pump();
      expect(controller.isAnimating, isTrue);
      for (final width in [
        393.0,
        320.0,
        160.0,
        130.0,
        90.0,
        48.0,
        2.0,
        393.0,
      ]) {
        await resize(width);
      }
      expect(controller.isAnimating, isTrue);
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(hero)).brightness, Brightness.dark);

      await tester.tap(toggle);
      await tester.pump();
      expect(controller.isAnimating, isTrue);
      for (final width in [393.0, 393.0, 699.0, 700.0, 768.0, 1440.0]) {
        await resize(width);
      }
      expect(controller.isAnimating, isTrue);
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(hero)).brightness, Brightness.light);
      expect(find.byType(Feature), findsNWidgets(7));
      expect(
        (await SharedPreferences.getInstance()).getBool('isDark'),
        isFalse,
      );
    },
  );

  testWidgets('Wedding summary fits narrow constraints and keeps real values', (
    tester,
  ) async {
    final wedding = Wedding(totalGuests: 12, seatsPerTable: 4);
    expect(
      wedding.addGuest(
        table: wedding.tables.first,
        firstName: 'Ali',
        lastName: 'Ahmad',
        group: '',
      ),
      isNull,
    );
    await openScreen(
      tester,
      width: 100,
      screen: Scaffold(
        body: SingleChildScrollView(
          child: DashboardHero(
            wedding: wedding,
            mascot: const SizedBox.shrink(),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widgetList<CounterCard>(find.byType(CounterCard))
          .map((card) => card.value),
      [12, 1, 3],
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      1 / 12,
    );
  });
}
