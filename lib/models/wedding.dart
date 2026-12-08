import 'guest.dart';
import 'wedding_table.dart';

class Wedding {
  int _totalGuests;
  int _seatsPerTable;
  late final List<WeddingTable> tables;

  int _nextGuestId = 1;
  void Function()? _undoAction;

  Wedding({required int totalGuests, required int seatsPerTable})
    : _totalGuests = totalGuests,
      _seatsPerTable = seatsPerTable {
    tables = List.generate(
      requiredTableCount(totalGuests, seatsPerTable),
      (index) => WeddingTable(number: index + 1, capacity: seatsPerTable),
    );
  }

  int get totalGuests => _totalGuests;
  int get seatsPerTable => _seatsPerTable;

  static int requiredTableCount(int guests, int seats) =>
      (guests - 1) ~/ seats + 1;

  String? settingsError(int guests, int seats) {
    if (guests <= 0 || seats <= 0) {
      return 'دخل عدد معازيم وعدد كراسي أكبر من صفر.';
    }
    final seated = totalSeated;
    if (guests < seated) {
      return 'عدد المعازيم ما فيه يكون أقل من عدد المعازيم يلي قعدوا ($seated).';
    }
    return null;
  }

  ({int movedGuests, int removedVipTables}) settingsImpact(
    int guests,
    int seats,
  ) {
    final error = settingsError(guests, seats);
    if (error != null) throw ArgumentError(error);

    final newTableCount = requiredTableCount(guests, seats);
    int movedGuests = 0;
    int removedVipTables = 0;

    for (final table in tables) {
      if (table.number > newTableCount) {
        movedGuests += table.occupied;
        if (table.isVip) removedVipTables++;
      } else if (table.occupied > seats) {
        movedGuests += table.occupied - seats;
      }
    }

    return (movedGuests: movedGuests, removedVipTables: removedVipTables);
  }

  void updateSettings(int guests, int seats) {
    final error = settingsError(guests, seats);
    if (error != null) throw ArgumentError(error);
    if (guests == totalGuests && seats == seatsPerTable) return;

    final newTableCount = requiredTableCount(guests, seats);
    if (newTableCount != tableCount || seats != seatsPerTable) {
      final updatedTables = List.generate(
        newTableCount,
        (index) => WeddingTable(number: index + 1, capacity: seats),
      );
      final guestsToMove = <Guest>[];

      // Fill original seats before assigning any displaced guests.
      for (final table in tables) {
        if (table.number > newTableCount) {
          guestsToMove.addAll(table.guests);
          continue;
        }

        final updatedTable = updatedTables[table.number - 1];
        updatedTable.isVip = table.isVip;
        updatedTable.guests.addAll(table.guests.take(seats));
        guestsToMove.addAll(table.guests.skip(seats));
      }

      // Prefer regular tables for overflow and use VIP seats if needed.
      int nextGuest = 0;
      for (final isVip in [false, true]) {
        for (final table in updatedTables) {
          if (table.isVip != isVip) continue;
          while (!table.isFull && nextGuest < guestsToMove.length) {
            final guest = guestsToMove[nextGuest++];
            table.guests.add(guest);
            guest.tableNumber = table.number;
          }
        }
      }

      tables
        ..clear()
        ..addAll(updatedTables);
    }

    _totalGuests = guests;
    _seatsPerTable = seats;
    // An old undo could restore seats or guests that no longer fit.
    _undoAction = null;
  }

  int get tableCount => tables.length;

  Iterable<Guest> get registeredGuests =>
      tables.expand((table) => table.guests);

  ({int registered, int arrived, int pending, double progress}) get attendance {
    int registered = 0;
    int arrived = 0;
    for (final guest in registeredGuests) {
      registered++;
      if (guest.hasArrived) arrived++;
    }
    return (
      registered: registered,
      arrived: arrived,
      pending: registered - arrived,
      progress: registered == 0 ? 0.0 : arrived / registered,
    );
  }

  bool setGuestArrival(Guest guest, bool hasArrived) {
    final table = guest.tableNumber;
    if (table == null || table < 1 || table > tableCount) return false;
    if (!tables[table - 1].guests.contains(guest)) return false;
    if (guest.hasArrived == hasArrived) return false;

    guest.hasArrived = hasArrived;
    return true;
  }

  int get totalSeated {
    int total = 0;

    for (final table in tables) {
      total += table.occupied;
    }

    return total;
  }

  int get remaining => totalGuests - totalSeated;

  double get progress => totalSeated / totalGuests;

  bool get canUndo => _undoAction != null;

  void undo() {
    _undoAction?.call();
    _undoAction = null;
  }

  Guest? findDuplicate(String name, {int? exceptId}) {
    for (final table in tables) {
      for (final guest in table.guests) {
        if (guest.id != exceptId &&
            guest.name.toLowerCase() == name.trim().toLowerCase()) {
          return guest;
        }
      }
    }

    return null;
  }

  String? addGuest({
    required WeddingTable table,
    required String firstName,
    required String lastName,
    required String group,
  }) {
    if (firstName.trim().isEmpty) {
      return 'ضروري تكتب اسم المعزوم!';
    }

    if (lastName.trim().isEmpty) {
      return 'ضروري تكتب شهرة المعزوم!';
    }

    final name = '${firstName.trim()} ${lastName.trim()}';

    final duplicate = findDuplicate(name);

    if (duplicate != null) {
      return 'هالمعزوم قاعد عالطاولة رقم '
          '${duplicate.tableNumber}، بدّك تقعده مطرحين؟ 😂';
    }

    if (table.isFull) {
      return 'الطاولة فلّت! اختار طاولة تانية.';
    }

    if (remaining <= 0) {
      return 'كل المعازيم صار عندن مطرح!';
    }

    final guest = Guest(
      id: _nextGuestId++,
      firstName: firstName,
      lastName: lastName,
      group: group,
      tableNumber: table.number,
    );

    table.guests.add(guest);

    _undoAction = () {
      table.guests.remove(guest);
      guest.tableNumber = null;
    };

    return null;
  }

  String? editGuest(
    Guest guest,
    String firstName,
    String lastName,
    String group,
  ) {
    if (firstName.trim().isEmpty || lastName.trim().isEmpty) {
      return 'الاسم والشهرة إجباريين!';
    }

    final name = '${firstName.trim()} ${lastName.trim()}';

    if (findDuplicate(name, exceptId: guest.id) != null) {
      return 'هالاسم موجود من قبل!';
    }

    final oldFirstName = guest.firstName;
    final oldLastName = guest.lastName;
    final oldGroup = guest.group;

    guest.updateName(firstName, lastName);
    guest.group = group;

    _undoAction = () {
      guest.updateName(oldFirstName, oldLastName);
      guest.group = oldGroup;
    };

    return null;
  }

  void removeGuest(WeddingTable table, int index) {
    final guest = table.guests.removeAt(index);
    final oldTableNumber = guest.tableNumber;

    guest.tableNumber = null;

    _undoAction = () {
      table.guests.insert(index, guest);
      guest.tableNumber = oldTableNumber;
    };
  }

  bool moveGuest(int source, int target, Guest guest) {
    final sourceTable = tables[source];
    final targetTable = tables[target];

    final index = sourceTable.guests.indexOf(guest);

    if (source == target || targetTable.isFull || index == -1) {
      return false;
    }

    sourceTable.guests.removeAt(index);
    targetTable.guests.add(guest);

    guest.tableNumber = targetTable.number;

    _undoAction = () {
      targetTable.guests.remove(guest);
      sourceTable.guests.insert(index, guest);
      guest.tableNumber = sourceTable.number;
    };

    return true;
  }

  List<int> availableTableIndexes(int source) {
    final available = <int>[];

    for (int i = 0; i < tables.length; i++) {
      if (i != source && !tables[i].isFull) {
        available.add(i);
      }
    }

    return available;
  }

  int nextAvailableTableNumber(int currentNumber) {
    final currentIndex = currentNumber - 1;

    for (int i = 1; i < tables.length; i++) {
      final nextIndex = (currentIndex + i) % tables.length;

      if (!tables[nextIndex].isFull) {
        return tables[nextIndex].number;
      }
    }

    return currentNumber;
  }

  WeddingTable? findBestTable(String group) {
    final normalizedGroup = group.trim().toLowerCase();

    final availableTables = tables.where((table) {
      return !table.isFull && !table.isVip;
    }).toList();

    if (availableTables.isEmpty) {
      return null;
    }

    if (normalizedGroup.isNotEmpty) {
      WeddingTable? bestTable;
      int bestScore = 0;

      for (final table in availableTables) {
        final score = table.guests.where((guest) {
          return guest.group.trim().toLowerCase() == normalizedGroup;
        }).length;

        if (score > bestScore) {
          bestScore = score;
          bestTable = table;
        }
      }

      if (bestTable != null) {
        return bestTable;
      }

      for (final table in availableTables) {
        if (table.guests.isEmpty) {
          return table;
        }
      }
    }

    return availableTables.first;
  }
}
