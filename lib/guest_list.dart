import 'package:flutter/material.dart';
import 'models/guest.dart';
import 'models/wedding.dart';
import 'seating.dart';
import 'theme/colors.dart';
import 'theme/styles.dart';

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
    final query = search.trim().toLowerCase();

    return allGuests.where((guest) {
      return guest.name.toLowerCase().contains(query) ||
          guest.group.toLowerCase().contains(query);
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
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text('$value', style: TextStyle(color: color, fontSize: 28)),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.ivory, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget guestCard(Guest guest) {
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: const Icon(Icons.person_outline, color: AppColors.turquoise),
        title: Text(guest.name, style: AppTextStyles.body),
        subtitle: Text(
          guest.group.isEmpty
              ? 'طاولة رقم ${guest.tableNumber}'
              : 'طاولة رقم ${guest.tableNumber} • ${guest.group}',
          style: AppTextStyles.goldText,
        ),
        trailing: IconButton(
          onPressed: () => openGuestTable(guest),
          tooltip: 'دلّني عالمطرح',
          icon: const Icon(Icons.event_seat_outlined, color: AppColors.gold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = filteredGuests;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('لائحة المعازيم'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.gold,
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
                        color: AppColors.ivory,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        counter(
                          'المعازيم الموزّعين',
                          allGuests.length,
                          AppColors.gold,
                        ),
                        const SizedBox(width: 12),
                        counter(
                          'نتائج البحث',
                          results.length,
                          AppColors.turquoise,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    TextField(
                      controller: searchController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (value) {
                        FocusScope.of(context).unfocus();
                      },
                      onChanged: (value) {
                        setState(() {
                          search = value;
                        });
                      },
                      style: AppTextStyles.body,
                      decoration: InputDecoration(
                        hintText: 'فتّش عن اسم معزوم...',
                        hintStyle: const TextStyle(color: AppColors.silver),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.gold,
                        ),
                        suffixIcon: search.isNotEmpty
                            ? IconButton(
                                onPressed: clearSearch,
                                icon: const Icon(
                                  Icons.close,
                                  color: AppColors.gold,
                                ),
                              )
                            : null,
                        filled: true,
                        fillColor: AppColors.surface,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: AppColors.gold),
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
                                style: AppTextStyles.goldText,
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
