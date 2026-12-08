import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:eres_bala_zaal/components/button.dart';
import 'package:eres_bala_zaal/components/table_card.dart';
import 'package:eres_bala_zaal/dashboard.dart';
import 'package:eres_bala_zaal/guest_list.dart';
import 'package:eres_bala_zaal/models/wedding.dart';
import 'package:eres_bala_zaal/seating.dart';
import 'package:eres_bala_zaal/setup.dart';
import 'package:eres_bala_zaal/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'toast_test_helpers.dart';

void main() {
  final inputs = find.byType(TextFormField);
  final save = find.widgetWithText(CustomButton, 'احفظ الإعدادات');

  Future<void> openScreen(
    WidgetTester tester,
    Widget screen, {
    bool dark = false,
  }) async {
    tester.view.physicalSize = dark
        ? const Size(400, 760)
        : const Size(1440, 1000);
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

  Future<void> enterSettings(
    WidgetTester tester,
    String guests,
    String seats,
  ) async {
    await tester.enterText(inputs.at(0), guests);
    await tester.enterText(inputs.at(1), seats);
    await tester.pumpAndSettle();
  }

  void addGuest(Wedding wedding, int table, String name) {
    expect(
      wedding.addGuest(
        table: wedding.tables[table - 1],
        firstName: name,
        lastName: 'Haddad',
        group: 'Family',
      ),
      isNull,
    );
  }

  testWidgets(
    'Setup prefills and saves updates to the wedding shared by Dashboard',
    (tester) async {
      await openScreen(tester, const Dashboard());
      await tap(tester, find.text('هندسة المعازيم'));
      await enterSettings(tester, '12', '4');
      await tap(tester, find.text('وزّع قبل ما يزعلوا'));
      final seating = find.byType(Seating);
      final wedding = tester.widget<Seating>(seating).wedding;
      addGuest(wedding, 1, 'Rana');

      await tap(tester, find.text('عدّل إعدادات العرس'));
      expect(tester.widget<Setup>(find.byType(Setup)).wedding, same(wedding));
      expect(tester.widget<TextFormField>(inputs.at(0)).controller!.text, '12');
      expect(tester.widget<TextFormField>(inputs.at(1)).controller!.text, '4');
      await enterSettings(tester, '20', '5');
      expect(find.text('4'), findsOneWidget);
      await tap(tester, save);

      expect(find.byType(AlertDialog), findsNothing);
      await closeToast(tester);
      expect(tester.widget<Seating>(seating).wedding, same(wedding));
      expect(find.text('4 طاولات • 5 كراسي بكل طاولة'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.text('لائحة المعازيم'));
      expect(
        tester.widget<GuestList>(find.byType(GuestList)).wedding,
        same(wedding),
      );
      expect(find.text('Rana Haddad'), findsOneWidget);
      expect(wedding.totalGuests, 20);
    },
  );

  testWidgets(
    'Invalid input disables saving and backing out preserves settings',
    (tester) async {
      final wedding = Wedding(totalGuests: 12, seatsPerTable: 4);
      addGuest(wedding, 1, 'Rana');
      addGuest(wedding, 1, 'Mira');
      await openScreen(tester, Seating(wedding: wedding), dark: true);
      await tap(tester, find.text('عدّل إعدادات العرس'));

      for (final (guests, seats) in [
        ('', '4'),
        ('-12', '4'),
        ('1', '4'),
        ('12', '0'),
        ('12', '-4'),
        ('12', '4x'),
        ('12', '0x4'),
      ]) {
        await enterSettings(tester, guests, seats);
        expect(tester.widget<CustomButton>(save).onPressed, isNull);
      }

      await enterSettings(tester, '20', '5');
      expect(tester.widget<CustomButton>(save).onPressed, isNotNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(wedding.totalGuests, 12);
      expect(wedding.seatsPerTable, 4);
      expect(wedding.totalSeated, 2);
      expect(wedding.canUndo, isTrue);
    },
  );

  testWidgets(
    'Confirmation reports moved guests and VIP removal before applying',
    (tester) async {
      final wedding = Wedding(totalGuests: 12, seatsPerTable: 4);
      addGuest(wedding, 3, 'Rana');
      final guest = wedding.tables[2].guests.single;
      wedding.tables[2].isVip = true;
      await openScreen(tester, Seating(wedding: wedding, initialTable: 3));
      await tap(tester, find.text('عدّل إعدادات العرس'));
      await enterSettings(tester, '8', '4');
      await tap(tester, save);

      expect(find.textContaining('رح يتغيّر مطرح 1'), findsOneWidget);
      expect(find.textContaining('رح تنشال 1'), findsOneWidget);
      await tap(tester, find.text('إلغاء'));
      expect(find.byType(Setup), findsOneWidget);
      expect(wedding.tableCount, 3);
      expect(wedding.tables[2].guests.single, same(guest));
      expect(wedding.tables[2].isVip, isTrue);
      expect(wedding.canUndo, isTrue);

      await tap(tester, save);
      await tap(tester, find.text('أكّد التعديل'));
      expect(wedding.tableCount, 2);
      expect(wedding.tables.first.guests.single, same(guest));
      expect(guest.tableNumber, 1);
      expect(wedding.canUndo, isFalse);
      final selected = tester
          .widgetList<TableCard>(find.byType(TableCard))
          .singleWhere((table) => table.selected);
      expect(selected.number, 2);
      await closeToast(tester);
    },
  );

  testWidgets('Removing an empty VIP table also requires confirmation', (
    tester,
  ) async {
    final wedding = Wedding(totalGuests: 12, seatsPerTable: 4);
    wedding.tables[2].isVip = true;
    await openScreen(tester, Seating(wedding: wedding));
    await tap(tester, find.text('عدّل إعدادات العرس'));
    await enterSettings(tester, '8', '4');
    await tap(tester, save);

    expect(find.textContaining('رح تنشال 1'), findsOneWidget);
    expect(find.textContaining('رح يتغيّر مطرح'), findsNothing);
    expect(wedding.tableCount, 3);
  });
}
