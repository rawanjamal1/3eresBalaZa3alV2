import 'package:flutter/material.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'models/guest.dart';
import 'models/wedding.dart';
import 'seating.dart';
import 'theme/styles.dart';
import 'components/app_bar.dart';
import 'components/input.dart';
import 'components/counter_card.dart';
import 'components/guest_card.dart';
import 'components/route.dart';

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
      InstantRoute<void>(
        Seating(
          wedding: widget.wedding,
          initialTable: guest.tableNumber!,
          openInitialPopup: true,
        ),
      ),
    );

    if (!mounted) return;

    setState(() {});
  }

  Widget counter(String label, int value, Color color) {
    return Expanded(
      child: CounterCard(
        label: label,
        value: value,
        numberColor: color,
        width: null,
        numberSize: 28,
        padding: const EdgeInsets.all(15),
        labelStyle: AppTextStyles.body.copyWith(fontSize: 13),
      ),
    );
  }

  Widget guestCard(Guest guest) {
    return GuestCard.directory(
      guest: guest,
      onOpenTable: () => openGuestTable(guest),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final results = filteredGuests;

    return ThemeSwitchingArea(
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,

        appBar: MyAppBar(text: 'لائحة المعازيم'),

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
                      Text(
                        'وين قاعد هالمعزوم؟',
                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontFamily: 'ElMessiri',
                          fontSize: 30,
                          color: colors.onSurface,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          counter(
                            'المعازيم الموزّعين',
                            allGuests.length,
                            colors.primary,
                          ),

                          const SizedBox(width: 12),

                          counter(
                            'نتائج البحث',
                            results.length,
                            colors.secondary,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      CustomInput(
                        label: '',
                        hint: 'فتّش عن اسم معزوم...',
                        controller: searchController,
                        icon: Icons.search,
                        fillColor: colors.surface,

                        textInputAction: TextInputAction.done,

                        onSubmitted: (value) {
                          FocusScope.of(context).unfocus();
                        },

                        onChanged: (value) {
                          setState(() {
                            search = value;
                          });
                        },

                        suffixIcon: search.isNotEmpty
                            ? IconButton(
                                onPressed: clearSearch,

                                icon: Icon(Icons.close, color: colors.primary),
                              )
                            : null,
                      ),

                      const SizedBox(height: 20),

                      Expanded(
                        child: results.isEmpty
                            ? Center(
                                child: Text(
                                  allGuests.isEmpty
                                      ? 'بعد ما وزّعنا معازيم!'
                                      : 'ما لقينا هالمعزوم!',

                                  style: AppTextStyles.goldText.copyWith(
                                    color: colors.primary,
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
      ),
    );
  }
}
