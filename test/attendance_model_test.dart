import 'package:eres_bala_zaal/models/guest.dart';
import 'package:eres_bala_zaal/models/wedding.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Wedding wedding;

  setUp(() {
    wedding = Wedding(totalGuests: 12, seatsPerTable: 4);
  });

  Guest addGuest(String name, {int table = 0}) {
    final target = wedding.tables[table];
    expect(
      wedding.addGuest(
        table: target,
        firstName: name,
        lastName: 'Haddad',
        group: 'Family',
      ),
      isNull,
    );
    return target.guests.last;
  }

  test('Attendance starts empty and counts only registered guests', () {
    expect(wedding.attendance, (
      registered: 0,
      arrived: 0,
      pending: 0,
      progress: 0.0,
    ));
    final first = addGuest('Ali');
    final second = addGuest('Maya', table: 1);
    expect(first.hasArrived, isFalse);
    expect(second.hasArrived, isFalse);
    expect(wedding.attendance, (
      registered: 2,
      arrived: 0,
      pending: 2,
      progress: 0.0,
    ));
  });

  test(
    'Registering and canceling are idempotent and ignore foreign guests',
    () {
      final guest = addGuest('Ali');
      addGuest('Maya');
      final foreign = Guest(
        id: guest.id,
        firstName: 'Ali',
        lastName: 'Haddad',
        tableNumber: 1,
      );

      expect(wedding.setGuestArrival(foreign, true), isFalse);
      expect(wedding.setGuestArrival(guest, true), isTrue);
      expect(wedding.setGuestArrival(guest, true), isFalse);
      expect(wedding.attendance, (
        registered: 2,
        arrived: 1,
        pending: 1,
        progress: 0.5,
      ));

      expect(wedding.setGuestArrival(guest, false), isTrue);
      expect(wedding.setGuestArrival(guest, false), isFalse);
      expect(wedding.attendance, (
        registered: 2,
        arrived: 0,
        pending: 2,
        progress: 0.0,
      ));
    },
  );

  test('Editing, moving and redistributing keep the same arrived guest', () {
    final guest = addGuest('Ali');
    expect(wedding.setGuestArrival(guest, true), isTrue);
    expect(wedding.editGuest(guest, 'Karim', 'Haddad', 'Friends'), isNull);
    expect(guest.hasArrived, isTrue);
    expect(wedding.moveGuest(0, 2, guest), isTrue);
    expect(guest.hasArrived, isTrue);

    wedding.updateSettings(4, 4);

    expect(wedding.registeredGuests.single, same(guest));
    expect(guest.name, 'Karim Haddad');
    expect(guest.group, 'Friends');
    expect(guest.tableNumber, 1);
    expect(guest.hasArrived, isTrue);
    expect(wedding.attendance.progress, 1.0);
  });

  test('Deleting removes attendance from totals and undo restores it', () {
    final guest = addGuest('Ali');
    final other = addGuest('Maya');
    wedding.setGuestArrival(guest, true);
    wedding.removeGuest(wedding.tables.first, 0);
    expect(wedding.setGuestArrival(guest, false), isFalse);
    expect(wedding.attendance, (
      registered: 1,
      arrived: 0,
      pending: 1,
      progress: 0.0,
    ));

    wedding.setGuestArrival(other, true);
    wedding.undo();

    expect(wedding.registeredGuests.first, same(guest));
    expect(guest.hasArrived, isTrue);
    expect(wedding.attendance, (
      registered: 2,
      arrived: 2,
      pending: 0,
      progress: 1.0,
    ));
  });
}
