import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';

import 'package:eres_bala_zaal/dashboard.dart';
import 'package:eres_bala_zaal/setup.dart';
import 'package:eres_bala_zaal/seating.dart';
import 'package:eres_bala_zaal/guest_list.dart';
import 'package:eres_bala_zaal/models/wedding.dart';
import 'package:eres_bala_zaal/components/edit_dialog.dart';
import 'package:eres_bala_zaal/components/table_card.dart';
import 'package:eres_bala_zaal/theme/app_theme.dart';
import 'toast_test_helpers.dart';

void main() {
  late Wedding wedding;

  setUp(() {
    wedding = Wedding(totalGuests: 20, seatsPerTable: 5);
  });

  Future<void> openScreen(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ThemeProvider(
        initTheme: AppTheme.light,
        builder: (context, theme) {
          return MaterialApp(theme: theme, home: page);
        },
      ),
    );

    await tester.pumpAndSettle();
  }

  void addSampleGuest({
    String firstName = 'Ali',
    String lastName = 'Ahmad',
    String group = 'Friends',
    int table = 0,
  }) {
    expect(
      wedding.addGuest(
        table: wedding.tables[table],
        firstName: firstName,
        lastName: lastName,
        group: group,
      ),
      isNull,
    );
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final widget = find.text(text);

    await tester.ensureVisible(widget);
    await tester.tap(widget);
    await tester.pumpAndSettle();
  }

  testWidgets('01 - Dashboard opens Setup', (tester) async {
    await openScreen(tester, const Dashboard());

    await tapText(tester, 'هندسة المعازيم');

    expect(find.byType(Setup), findsOneWidget);
  });

  testWidgets('02 - Setup opens Seating', (tester) async {
    await openScreen(tester, const Dashboard());

    await tapText(tester, 'هندسة المعازيم');

    final inputs = find.byType(TextFormField);

    await tester.enterText(inputs.at(0), '20');
    await tester.enterText(inputs.at(1), '5');
    await tester.pumpAndSettle();

    await tapText(tester, 'وزّع قبل ما يزعلوا');

    expect(find.byType(Seating), findsOneWidget);

    final seating = tester.widget<Seating>(find.byType(Seating));

    expect(seating.wedding.tableCount, 4);
  });

  testWidgets('03 - Open and close guest popup', (tester) async {
    await openScreen(tester, Seating(wedding: wedding));

    final table = find.byType(TableCard).first;

    await tester.ensureVisible(table);
    await tester.tap(table);
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(3));

    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('04 - Add guest using UI', (tester) async {
    await openScreen(tester, Seating(wedding: wedding, openInitialPopup: true));

    final inputs = find.byType(TextFormField);

    await tester.enterText(inputs.at(0), 'Ali');
    await tester.enterText(inputs.at(1), 'Ahmad');
    await tester.enterText(inputs.at(2), 'Friends');

    await tapText(tester, 'احجزله كرسي');

    expect(wedding.totalSeated, 1);
    expect(find.text('Ali Ahmad'), findsOneWidget);
    expect(find.text('انحجز الكرسي!'), findsOneWidget);
    await closeToast(tester);
  });

  testWidgets('05 - Edit guest using dialog', (tester) async {
    addSampleGuest();

    await openScreen(tester, Seating(wedding: wedding, openInitialPopup: true));

    await tapText(tester, 'Ali Ahmad');

    expect(find.byType(EditDialog), findsOneWidget);

    final inputs = find.descendant(
      of: find.byType(EditDialog),
      matching: find.byType(TextFormField),
    );

    await tester.enterText(inputs.at(0), 'Omar');
    await tester.enterText(inputs.at(1), 'Hassan');

    await tapText(tester, 'احفظ التعديل');

    expect(find.byType(EditDialog), findsNothing);
    expect(find.text('Omar Hassan'), findsOneWidget);

    expect(wedding.tables[0].guests.first.name, 'Omar Hassan');

    expect(tester.takeException(), isNull);
    await closeToast(tester);
  });

  testWidgets('06 - Cancel guest editing', (tester) async {
    addSampleGuest();

    await openScreen(tester, Seating(wedding: wedding, openInitialPopup: true));

    await tapText(tester, 'Ali Ahmad');

    final inputs = find.descendant(
      of: find.byType(EditDialog),
      matching: find.byType(TextFormField),
    );

    await tester.enterText(inputs.at(0), 'Omar');

    await tapText(tester, 'إلغاء');

    expect(find.byType(EditDialog), findsNothing);
    expect(find.text('Ali Ahmad'), findsOneWidget);

    expect(wedding.tables[0].guests.first.name, 'Ali Ahmad');

    expect(tester.takeException(), isNull);
  });

  testWidgets('07 - Search guests by name', (tester) async {
    addSampleGuest();

    addSampleGuest(firstName: 'Sara', lastName: 'Omar');

    await openScreen(tester, GuestList(wedding: wedding));

    expect(find.text('Ali Ahmad'), findsOneWidget);
    expect(find.text('Sara Omar'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Sara');

    await tester.pumpAndSettle();

    expect(find.text('Ali Ahmad'), findsNothing);
    expect(find.text('Sara Omar'), findsOneWidget);
  });

  testWidgets('08 - Search guests by group', (tester) async {
    addSampleGuest(group: 'Friends');

    addSampleGuest(firstName: 'Sara', lastName: 'Omar', group: 'Family');

    await openScreen(tester, GuestList(wedding: wedding));

    await tester.enterText(find.byType(TextFormField), 'Family');

    await tester.pumpAndSettle();

    expect(find.text('Ali Ahmad'), findsNothing);
    expect(find.text('Sara Omar'), findsOneWidget);
  });

  testWidgets('09 - Guest list opens correct table', (tester) async {
    addSampleGuest(table: 1);

    await openScreen(tester, GuestList(wedding: wedding));

    await tester.tap(find.byIcon(Icons.event_seat_outlined));

    await tester.pumpAndSettle();

    expect(find.byType(Seating), findsOneWidget);

    final seating = tester.widget<Seating>(find.byType(Seating));

    expect(seating.initialTable, 2);
    expect(seating.openInitialPopup, true);
    expect(find.text('Ali Ahmad'), findsOneWidget);
  });
}
