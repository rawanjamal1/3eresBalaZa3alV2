class Guest {
  final int id;
  String name;
  String group;
  int? tableNumber;
  bool hasArrived;

  Guest({
    required this.id,
    required this.name,
    this.group = '',
    this.tableNumber,
    this.hasArrived = false,
  });
}
