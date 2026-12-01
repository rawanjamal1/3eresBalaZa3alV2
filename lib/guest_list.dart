import 'package:flutter/material.dart';
import 'models/guest.dart';
import 'models/wedding.dart';
import 'seating.dart';

class GuestList extends StatefulWidget {
  final Wedding wedding;

  const GuestList({super.key, required this.wedding});

  @override
  State<GuestList> createState() => _GuestListState();
}

class _GuestListState extends State<GuestList> {
  final searchController = TextEditingController();
  String search = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Guest> get allGuests {
    final List<Guest> guests = [];

    for (final table in widget.wedding.tables) {
      guests.addAll(table.guests);
    }

    return guests;
  }

  List<Guest> get filteredGuests {
    return allGuests.where((guest) {
      return guest.name.toLowerCase().contains(search.trim().toLowerCase());
    }).toList();
  }

  void clearSearch() {
    searchController.clear();

    setState(() {
      search = '';
    });
  }

  Future<void> openGuestTable(Guest guest) async {
    if (guest.tableNumber == null) return;

    FocusScope.of(context).unfocus();

    await Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, animation, secondaryAnimation) {
          return Seating(
            wedding: widget.wedding,
            initialTable: guest.tableNumber!,
            openInitialPopup: true,
          );
        },
      ),
    );

    if (!mounted) return;

    setState(() {});
  }

  Widget counter(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFF123B45),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text('$value', style: TextStyle(color: color, fontSize: 28)),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFF6F0E7), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget guestCard(Guest guest) {
    return Card(
      color: const Color(0xFF123B45),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: const Icon(Icons.person_outline, color: Color(0xFF27B7B2)),
        title: Text(
          guest.name,
          style: const TextStyle(color: Color(0xFFF6F0E7)),
        ),
        subtitle: Text(
          'طاولة رقم ${guest.tableNumber}',
          style: const TextStyle(color: Color(0xFFD8B982)),
        ),
        trailing: IconButton(
          onPressed: () => openGuestTable(guest),
          tooltip: 'دلّني عالمطرح',
          icon: const Icon(Icons.event_seat_outlined, color: Color(0xFFD8B982)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = filteredGuests;

    return Scaffold(
      backgroundColor: const Color(0xFF0D202B),
      appBar: AppBar(
        title: const Text('لائحة المعازيم'),
        backgroundColor: const Color(0xFF123B45),
        foregroundColor: const Color(0xFFD8B982),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  children: [
                    const Text(
                      'وين قاعد هالمعزوم؟',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'ElMessiri',
                        fontSize: 30,
                        color: Color(0xFFF6F0E7),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        counter(
                          'المعازيم الموزّعين',
                          allGuests.length,
                          const Color(0xFFD8B982),
                        ),
                        const SizedBox(width: 12),
                        counter(
                          'نتائج البحث',
                          results.length,
                          const Color(0xFF27B7B2),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    TextField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {
                          search = value;
                        });
                      },
                      style: const TextStyle(color: Color(0xFFF6F0E7)),
                      decoration: InputDecoration(
                        hintText: 'فتّش عن اسم معزوم...',
                        hintStyle: const TextStyle(color: Color(0xFFBFC7D1)),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFFD8B982),
                        ),
                        suffixIcon: search.isNotEmpty
                            ? IconButton(
                                onPressed: clearSearch,
                                icon: const Icon(
                                  Icons.close,
                                  color: Color(0xFFD8B982),
                                ),
                              )
                            : null,
                        filled: true,
                        fillColor: const Color(0xFF123B45),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Color(0xFF526B74),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Color(0xFFD8B982),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Expanded(
                      child: results.isEmpty
                          ? Center(
                              child: Text(
                                allGuests.isEmpty
                                    ? 'بعد ما وزّعنا معازيم!'
                                    : 'ما لقينا هالمعزوم!',
                                style: const TextStyle(
                                  color: Color(0xFFD8B982),
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: results.length,
                              itemBuilder: (context, index) {
                                return guestCard(results[index]);
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
