import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:eres_bala_zaal/attendance.dart';
import 'package:eres_bala_zaal/components/counter_card.dart';
import 'package:eres_bala_zaal/dashboard.dart';
import 'package:eres_bala_zaal/models/guest.dart';
import 'package:eres_bala_zaal/models/wedding.dart';
import 'package:eres_bala_zaal/seating.dart';
import 'package:eres_bala_zaal/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'toast_test_helpers.dart';

void main() {
  Future<void> openScreen(
    WidgetTester tester,
    Widget screen, {
    double width = 393,
    double height = 852,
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

  Guest addGuest(Wedding wedding, int table, String name, String group) {
    final target = wedding.tables[table - 1];
    expect(
      wedding.addGuest(
        table: target,
        firstName: name,
        lastName: 'Haddad',
        group: group,
      ),
      isNull,
    );
    return target.guests.last;
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  List<int> counters(WidgetTester tester) => tester
      .widgetList<CounterCard>(find.byType(CounterCard))
      .map((card) => card.value)
      .toList();

  LinearProgressIndicator progress(WidgetTester tester) => tester
      .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));

  testWidgets('Empty attendance has zeros and explains how to add guests', (
    tester,
  ) async {
    final wedding = Wedding(totalGuests: 20, seatsPerTable: 4);
    await openScreen(tester, Attendance(wedding: wedding));
    expect(find.text('مين شرّفنا؟'), findsOneWidget);
    expect(find.text('الفرحة ما بتكمل إلا بالمعازيم!'), findsOneWidget);
    expect(counters(tester), [0, 0, 0]);
    expect(progress(tester).value, 0.0);
    expect(progress(tester).semanticsValue, '0%');
    expect(find.textContaining('بعد ما سجّلنا معازيم'), findsOneWidget);
    expect(find.text('وصل!'), findsNothing);
  });

  testWidgets('Arrival and cancellation update counters and animate progress', (
    tester,
  ) async {
    final wedding = Wedding(totalGuests: 20, seatsPerTable: 4);
    final ali = addGuest(wedding, 1, 'Ali', 'Family');
    addGuest(wedding, 2, 'Maya', 'Friends');
    await openScreen(tester, Attendance(wedding: wedding));
    final card = find.byKey(ValueKey(ali.id));
    Finder action(String text) =>
        find.descendant(of: card, matching: find.text(text));

    expect(counters(tester), [2, 0, 2]);
    expect(action('بعده ما وصل'), findsOneWidget);
    await tester.ensureVisible(action('وصل!'));
    await tester.tap(action('وصل!'));
    await tester.pump();
    expect(ali.hasArrived, isTrue);
    expect(counters(tester), [2, 1, 1]);
    expect(progress(tester).value, 0.0);
    expect(progress(tester).semanticsValue, '50%');
    await tester.pump(const Duration(milliseconds: 90));
    expect(progress(tester).value, allOf(greaterThan(0.0), lessThan(0.5)));
    await tester.pumpAndSettle();
    expect(progress(tester).value, 0.5);
    expect(action('واصل'), findsOneWidget);
    expect(find.text('تسجّل الوصول! يا أهلا وسهلا.'), findsOneWidget);

    await tap(tester, action('إلغاء الوصول'));
    expect(ali.hasArrived, isFalse);
    expect(counters(tester), [2, 0, 2]);
    expect(progress(tester).value, 0.0);
    expect(find.text('لغينا تسجيل الوصول.'), findsOneWidget);
    await closeToast(tester);
  });

  testWidgets(
    'Search combines name, group or exact table with the selected filter',
    (tester) async {
      final wedding = Wedding(totalGuests: 48, seatsPerTable: 4);
      final arrived = addGuest(wedding, 2, 'Ali', 'Family');
      addGuest(wedding, 12, 'Maya', 'Friends');
      addGuest(wedding, 2, 'Ziad', 'Work');
      wedding.setGuestArrival(arrived, true);
      await openScreen(tester, Attendance(wedding: wedding));
      final search = find.byType(TextFormField);

      Future<void> query(String value) async {
        await tester.enterText(search, value);
        await tester.pumpAndSettle();
      }

      await query('ALI HADDAD');
      expect(find.text('Ali Haddad'), findsOneWidget);
      expect(find.text('Ziad Haddad'), findsNothing);
      await query('friends');
      expect(find.text('Maya Haddad'), findsOneWidget);
      expect(find.text('Ali Haddad'), findsNothing);
      await query('طاولة رقم ٢');
      expect(find.text('Ali Haddad'), findsOneWidget);
      expect(find.text('Ziad Haddad'), findsOneWidget);
      expect(find.text('Maya Haddad'), findsNothing);

      await tap(tester, find.widgetWithText(ChoiceChip, 'وصلوا'));
      expect(find.text('Ali Haddad'), findsOneWidget);
      expect(find.text('Ziad Haddad'), findsNothing);
      await tap(tester, find.widgetWithText(ChoiceChip, 'بعدن بالطريق'));
      expect(find.text('Ziad Haddad'), findsOneWidget);
      expect(find.text('Ali Haddad'), findsNothing);
      await query('missing');
      expect(find.text('ما لقينا معازيم بهالبحث.'), findsOneWidget);
      expect(counters(tester), [3, 1, 2]);
      await tap(tester, find.byTooltip('امسح البحث'));
      await tap(tester, find.widgetWithText(ChoiceChip, 'الكل'));
      expect(find.text('Maya Haddad'), findsOneWidget);
    },
  );

  for (final (width, dark) in [
    (320.0, false),
    (393.0, true),
    (768.0, false),
    (1440.0, true),
  ]) {
    testWidgets(
      'Attendance fits ${width.toInt()} px and uses the selected theme',
      (tester) async {
        final wedding = Wedding(totalGuests: 12, seatsPerTable: 4);
        const name = 'عبد الرحمن الطويل للتأكد من التفاف الاسم';
        addGuest(wedding, 1, name, 'مجموعة طويلة للاختبار');
        await openScreen(
          tester,
          Attendance(wedding: wedding),
          width: width,
          height: 680,
          dark: dark,
        );
        final label = find.text('$name Haddad');
        await tester.scrollUntilVisible(
          label,
          100,
          scrollable: find.ancestor(
            of: find.byType(TextFormField),
            matching: find.byType(Scrollable),
          ),
        );
        final card = find.ancestor(of: label, matching: find.byType(Card));
        final theme = dark ? AppTheme.dark : AppTheme.light;
        expect(tester.widget<Card>(card).color, theme.colorScheme.surface);
        expect(Directionality.of(tester.element(label)), TextDirection.rtl);
        expect(tester.getRect(card).left, greaterThanOrEqualTo(0));
        expect(tester.getRect(card).right, lessThanOrEqualTo(width));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Theme toggle keeps the search and attendance status', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final wedding = Wedding(totalGuests: 12, seatsPerTable: 4);
    final guest = addGuest(wedding, 1, 'Ali', 'Family');
    wedding.setGuestArrival(guest, true);
    await openScreen(tester, Attendance(wedding: wedding));
    final search = find.byType(TextFormField);
    await tester.enterText(search, 'Family');
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Change theme'));

    expect(Theme.of(tester.element(search)).brightness, Brightness.dark);
    expect(tester.widget<TextFormField>(search).controller!.text, 'Family');
    expect(guest.hasArrived, isTrue);
    expect(find.text('واصل'), findsOneWidget);
  });

  testWidgets(
    'Dashboard opens Attendance with the current wedding and refreshes on return',
    (tester) async {
      await openScreen(tester, const Dashboard(), width: 768);
      final attendanceCard = find.text('مين وصل؟');
      await tap(tester, attendanceCard);
      expect(find.byType(Attendance), findsNothing);
      expect(find.text('جهّزي العرس أول شي لنسجّل مين وصل!'), findsOneWidget);
      await closeToast(tester);

      await tap(tester, find.text('هندسة المعازيم'));
      final inputs = find.byType(TextFormField);
      await tester.enterText(inputs.at(0), '12');
      await tester.enterText(inputs.at(1), '4');
      await tester.pumpAndSettle();
      await tap(tester, find.text('وزّع قبل ما يزعلوا'));
      final wedding = tester.widget<Seating>(find.byType(Seating)).wedding;
      final guest = addGuest(wedding, 1, 'Ali', 'Family');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('وصلوا 0 من 1 معزوم'), findsOneWidget);

      await tap(tester, attendanceCard);
      expect(
        tester.widget<Attendance>(find.byType(Attendance)).wedding,
        same(wedding),
      );
      await tap(tester, find.text('وصل!'));
      expect(guest.hasArrived, isTrue);
      await closeToast(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('وصلوا 1 من 1 معزوم'), findsOneWidget);
    },
  );
}
