import 'guest.dart';

class WeddingTable {
  final int number;
  final int capacity;
  bool isVip = false;
  final List<Guest> guests = [];

  WeddingTable({required this.number, required this.capacity});

  int get   occupied => guests.length;

  int get remaining => capacity - occupied;

  bool get isFull => occupied >= capacity;
}
