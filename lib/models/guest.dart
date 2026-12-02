class Guest {
  final int id;
  String _firstName;
  String _lastName;
  String group;
  int? tableNumber;
  bool hasArrived;

  Guest({
    required this.id,
    required String firstName,
    required String lastName,
    this.group = '',
    this.tableNumber,
    this.hasArrived = false,
  }) : _firstName = firstName.trim(),
       _lastName = lastName.trim();

  String get firstName => _firstName;

  String get lastName => _lastName;

  String get name => '$_firstName $_lastName';

  void updateName(String firstName, String lastName) {
    _firstName = firstName.trim();
    _lastName = lastName.trim();
  }
}
