import 'wedding_table.dart';

class Wedding {
  final int totalGuests;
  final int seatsPerTable;
  late final List<WeddingTable> tables;
  int nextGuestId = 1;
  void Function()? undoAction;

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
  bool get canUndo => undoAction != null;

  void undo() {
    undoAction?.call();
    undoAction = null;
  }
}
