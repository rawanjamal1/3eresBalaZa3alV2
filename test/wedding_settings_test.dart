import 'package:eres_bala_zaal/models/guest.dart';
import 'package:eres_bala_zaal/models/wedding.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Wedding wedding;

  setUp(() {
    wedding = Wedding(totalGuests: 12, seatsPerTable: 4);
  });

  Guest addGuest(int tableNumber, String name) {
    final table = wedding.tables[tableNumber - 1];
    expect(
      wedding.addGuest(
        table: table,
        firstName: name,
        lastName: 'Haddad',
        group: 'Family',
      ),
      isNull,
    );
    return table.guests.last;
  }

  test('Increasing capacity keeps guest objects and surviving VIP tables', () {
    final guest = addGuest(2, 'Rana')..hasArrived = true;
    wedding.tables[1].isVip = true;
    expect(wedding.settingsImpact(20, 5), (
      movedGuests: 0,
      removedVipTables: 0,
    ));

    wedding.updateSettings(20, 5);

    expect(wedding.totalGuests, 20);
    expect(wedding.seatsPerTable, 5);
    expect(wedding.tableCount, 4);
    expect(wedding.remaining, 19);
    expect(wedding.tables.map((table) => table.capacity), everyElement(5));
    expect(wedding.tables[1].guests.single, same(guest));
    expect(guest.tableNumber, 2);
    expect(guest.hasArrived, isTrue);
    expect(wedding.tables[1].isVip, isTrue);
  });

  test(
    'Redistribution keeps original seats first and updates displaced guests',
    () {
      final first = addGuest(1, 'Rana');
      final second = addGuest(1, 'Mira');
      final overflow = addGuest(1, 'Tala');
      final alreadySeated = addGuest(2, 'Ali');
      final removedTableGuest = addGuest(3, 'Omar');
      wedding.tables[2].isVip = true;
      wedding.tables[0].isVip = true;
      final originalId = removedTableGuest.id;

      expect(wedding.settingsImpact(6, 3), (
        movedGuests: 1,
        removedVipTables: 1,
      ));
      expect(wedding.settingsImpact(8, 2), (
        movedGuests: 1,
        removedVipTables: 0,
      ));
      expect(wedding.tables[2].guests.single, same(removedTableGuest));
      expect(wedding.canUndo, isTrue);

      wedding.updateSettings(8, 2);

      expect(wedding.tables[0].guests, [first, second]);
      expect(wedding.tables[1].guests, [alreadySeated, overflow]);
      expect(wedding.tables[2].guests, [removedTableGuest]);
      expect(overflow.tableNumber, 2);
      expect(wedding.totalSeated, 5);
      expect(wedding.canUndo, isFalse);

      wedding.updateSettings(6, 3);

      expect(wedding.tables[0].guests, [first, second]);
      expect(wedding.tables[1].guests, [
        alreadySeated,
        overflow,
        removedTableGuest,
      ]);
      expect(wedding.tables[0].isVip, isTrue);
      expect(removedTableGuest.tableNumber, 2);
      expect(removedTableGuest.id, originalId);
      expect(removedTableGuest.name, 'Omar Haddad');
      expect(removedTableGuest.group, 'Family');
      expect(wedding.totalSeated, 5);
      expect(addGuest(1, 'Nour').id, greaterThan(originalId));
    },
  );

  test(
    'Invalid settings and an unchanged save preserve the wedding and undo',
    () {
      final guest = addGuest(1, 'Rana');
      addGuest(1, 'Mira');
      final originalTables = wedding.tables.toList();

      for (final (guests, seats) in [
        (0, 4),
        (-1, 4),
        (12, 0),
        (12, -2),
        (1, 4),
      ]) {
        expect(wedding.settingsError(guests, seats), isNotNull);
        expect(() => wedding.settingsImpact(guests, seats), throwsArgumentError);
        expect(
          () => wedding.updateSettings(guests, seats),
          throwsArgumentError,
        );
      }
      wedding.updateSettings(12, 4);

      expect(wedding.totalGuests, 12);
      expect(wedding.seatsPerTable, 4);
      expect(wedding.tables, originalTables);
      expect(wedding.tables[0].guests.first, same(guest));
      expect(wedding.canUndo, isTrue);
    },
  );

  test(
    'Guest limit changes invalidate undo even when table count stays the same',
    () {
      wedding = Wedding(totalGuests: 3, seatsPerTable: 4);
      addGuest(1, 'Rana');
      addGuest(1, 'Mira');
      addGuest(1, 'Tala');
      wedding.removeGuest(wedding.tables.first, 2);
      expect(wedding.canUndo, isTrue);
      wedding.updateSettings(2, 4);
      wedding.undo();

      expect(wedding.tableCount, 1);
      expect(wedding.totalSeated, 2);
      expect(wedding.canUndo, isFalse);
    },
  );

  test('Overflow uses a free VIP seat when regular tables are full', () {
    final first = addGuest(1, 'Rana');
    final second = addGuest(1, 'Mira');
    final third = addGuest(1, 'Tala');
    final overflow = addGuest(3, 'Omar');
    wedding.tables[1].isVip = true;

    wedding.updateSettings(6, 3);

    expect(wedding.tables.first.guests, [first, second, third]);
    expect(wedding.tables[1].isVip, isTrue);
    expect(wedding.tables[1].guests.single, same(overflow));
    expect(overflow.tableNumber, 2);
  });
}
