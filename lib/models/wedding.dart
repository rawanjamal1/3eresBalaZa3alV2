import 'guest.dart';
import 'wedding_table.dart';

class Wedding {
  final int totalGuests;
  final int seatsPerTable;
  late final List<WeddingTable> tables;

  int _nextGuestId = 1;
  void Function()? _undoAction;

  Wedding({required this.totalGuests, required this.seatsPerTable}) {
    tables = List.generate(
      (totalGuests / seatsPerTable).ceil(),
      (index) => WeddingTable(number: index + 1, capacity: seatsPerTable),
    );
  }

  int get tableCount => tables.length;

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
