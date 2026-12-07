import 'package:flutter_test/flutter_test.dart';
import 'package:eres_bala_zaal/models/wedding.dart';

void main() {
  late Wedding wedding;

  setUp(() {
    wedding = Wedding(totalGuests: 10, seatsPerTable: 3);
  });

  String? add({
    int table = 0,
    String firstName = 'Ali',
    String lastName = 'Ahmad',
    String group = '',
  }) {
    return wedding.addGuest(
      table: wedding.tables[table],
      firstName: firstName,
      lastName: lastName,
      group: group,
    );
  }

  test('01 - Calculate number of tables', () {
    expect(wedding.tableCount, 4);
  });

  test('02 - Initial wedding state', () {
    expect(wedding.totalSeated, 0);
    expect(wedding.remaining, 10);
    expect(wedding.progress, 0);
    expect(wedding.canUndo, false);
  });

  test('03 - Add guest successfully', () {
    expect(add(), isNull);
    expect(wedding.totalSeated, 1);
    expect(wedding.remaining, 9);
    expect(wedding.tables[0].guests.first.name, 'Ali Ahmad');
    expect(wedding.tables[0].guests.first.tableNumber, 1);
  });

  test('04 - Reject empty first name', () {
    expect(add(firstName: ''), isNotNull);
    expect(wedding.totalSeated, 0);
  });

  test('05 - Reject empty last name', () {
    expect(add(lastName: ' '), isNotNull);
    expect(wedding.totalSeated, 0);
  });

  test('06 - Reject duplicate guest', () {
    add();

    expect(add(table: 1, firstName: 'ali', lastName: 'ahmad'), isNotNull);

    expect(wedding.totalSeated, 1);
  });

  test('07 - Reject booking on full table', () {
    add(firstName: 'Ali');
    add(firstName: 'Omar');
    add(firstName: 'Sara');

    expect(wedding.tables[0].isFull, true);
    expect(add(firstName: 'Rim'), isNotNull);
    expect(wedding.totalSeated, 3);
  });

  test('08 - Find next available table', () {
    add(firstName: 'Ali');
    add(firstName: 'Omar');
    add(firstName: 'Sara');

    expect(wedding.nextAvailableTableNumber(1), 2);
  });

  test('09 - Smart seating matches group', () {
    add(table: 2, group: 'Friends');

    expect(wedding.findBestTable('friends')?.number, 3);
  });

  test('10 - Smart seating avoids VIP tables', () {
    wedding.tables[0].isVip = true;

    add(group: 'Friends');

    expect(wedding.findBestTable('Friends')?.isVip, false);
  });

  test('11 - Smart seating finds empty table for new group', () {
    add(group: 'Friends');

    expect(wedding.findBestTable('Family')?.number, 2);
  });

  test('12 - No available regular tables', () {
    for (final table in wedding.tables) {
      table.isVip = true;
    }

    expect(wedding.findBestTable('Friends'), isNull);
  });

  test('13 - Edit guest information', () {
    add();

    final guest = wedding.tables[0].guests.first;

    expect(wedding.editGuest(guest, 'Mohammad Ali', 'Omar', 'Family'), isNull);

    expect(guest.firstName, 'Mohammad Ali');
    expect(guest.lastName, 'Omar');
    expect(guest.name, 'Mohammad Ali Omar');
    expect(guest.group, 'Family');
  });

  test('14 - Reject duplicate name during editing', () {
    add();
    add(firstName: 'Sara');

    final guest = wedding.tables[0].guests.last;

    expect(wedding.editGuest(guest, 'Ali', 'Ahmad', ''), isNotNull);

    expect(guest.name, 'Sara Ahmad');
  });

  test('15 - Move guest to another table', () {
    add();

    final guest = wedding.tables[0].guests.first;

    expect(wedding.moveGuest(0, 1, guest), true);
    expect(wedding.tables[0].occupied, 0);
    expect(wedding.tables[1].occupied, 1);
    expect(guest.tableNumber, 2);
    expect(wedding.totalSeated, 1);
  });

  test('16 - Reject move to full table', () {
    add();

    final guest = wedding.tables[0].guests.first;

    add(table: 1, firstName: 'Sara');
    add(table: 1, firstName: 'Rim');
    add(table: 1, firstName: 'Omar');

    expect(wedding.moveGuest(0, 1, guest), false);
    expect(guest.tableNumber, 1);
  });

  test('17 - Delete guest', () {
    add();

    final guest = wedding.tables[0].guests.first;

    wedding.removeGuest(wedding.tables[0], 0);

    expect(wedding.totalSeated, 0);
    expect(wedding.remaining, 10);
    expect(guest.tableNumber, isNull);
  });

  test('18 - Undo add guest', () {
    add();

    expect(wedding.canUndo, true);

    wedding.undo();

    expect(wedding.totalSeated, 0);
    expect(wedding.canUndo, false);
  });

  test('19 - Undo edit guest', () {
    add(group: 'Friends');

    final guest = wedding.tables[0].guests.first;

    wedding.editGuest(guest, 'Omar', 'Ali', 'Family');

    wedding.undo();

    expect(guest.name, 'Ali Ahmad');
    expect(guest.group, 'Friends');
  });

  test('20 - Undo move guest', () {
    add();

    final guest = wedding.tables[0].guests.first;

    wedding.moveGuest(0, 1, guest);
    wedding.undo();

    expect(wedding.tables[0].occupied, 1);
    expect(wedding.tables[1].occupied, 0);
    expect(guest.tableNumber, 1);
  });

  test('21 - Undo delete guest', () {
    add();

    final guest = wedding.tables[0].guests.first;

    wedding.removeGuest(wedding.tables[0], 0);
    wedding.undo();

    expect(wedding.totalSeated, 1);
    expect(guest.tableNumber, 1);
    expect(wedding.tables[0].guests.first, same(guest));
  });

  test('22 - Calculate progress correctly', () {
    add();
    add(firstName: 'Sara');

    expect(wedding.progress, closeTo(0.2, 0.001));
    expect(wedding.remaining, 8);
  });

  test('23 - Respect maximum guest limit', () {
    for (int i = 0; i < 10; i++) {
      expect(add(table: i ~/ 3, firstName: 'Guest$i'), isNull);
    }

    expect(wedding.remaining, 0);
    expect(wedding.progress, 1);

    expect(add(table: 3, firstName: 'Extra'), isNotNull);

    expect(wedding.totalSeated, 10);
  });
}
