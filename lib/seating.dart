import 'package:flutter/material.dart';
import 'components/table_card.dart';
import 'components/pdf_export.dart';
import 'models/guest.dart';
import 'models/wedding.dart';

class Seating extends StatefulWidget {
  final Wedding wedding;
  final int initialTable;
  final bool openInitialPopup;

  const Seating({
    super.key,
    required this.wedding,
    this.initialTable = 1,
    this.openInitialPopup = false,
  });

  int get guests => wedding.totalGuests;
  int get seats => wedding.seatsPerTable;
  int get tables => wedding.tableCount;

  @override
  State<Seating> createState() => _SeatingState();
}

class _SeatingState extends State<Seating> {
  int selectedTable = 1;
  final guestController = TextEditingController();
  final guestFocusNode = FocusNode();
  bool guestPopupOpen = false;

  late final Wedding wedding;

  @override
  void initState() {
    super.initState();

    wedding = widget.wedding;
    selectedTable = widget.initialTable;
    guestPopupOpen = widget.openInitialPopup;
  }

  @override
  void dispose() {
    guestController.dispose();
    guestFocusNode.dispose();
    super.dispose();
  }

  int get totalSeated => wedding.totalSeated;

  int get remaining => wedding.remaining;

  double get progress => wedding.progress;

  void focusGuestInput() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !guestPopupOpen) return;

      guestFocusNode.requestFocus();
    });
  }

  void addGuest() {
    guestFocusNode.requestFocus();

    final name = guestController.text.trim();
    final currentTable = wedding.tables[selectedTable - 1];

    if (name.isEmpty) {
      showMessage('اكتب اسم المعزوم أول شي!');
      return;
    }

    for (final table in wedding.tables) {
      for (final guest in table.guests) {
        if (guest.name.toLowerCase() == name.toLowerCase()) {
          showMessage(
            'هالمعزوم قاعد عالطاولة رقم ${table.number}، بدّك تقعده مطرحين؟ 😂',
          );
          return;
        }
      }
    }

    if (currentTable.isFull) {
      showMessage('الطاولة فلّت! اختار طاولة تانية.');
      return;
    }

    if (wedding.remaining <= 0) {
      showMessage('كل المعازيم صار عندن مطرح!');
      return;
    }

    setState(() {
      final guest = Guest(
        id: wedding.nextGuestId++,
        name: name,
        tableNumber: currentTable.number,
      );

      currentTable.guests.add(guest);
      wedding.undoAction = () {
        currentTable.guests.remove(guest);
        guest.tableNumber = null;
      };

      if (currentTable.isFull && wedding.remaining > 0) {
        final currentIndex = selectedTable - 1;

        for (int i = 1; i < wedding.tables.length; i++) {
          final nextIndex = (currentIndex + i) % wedding.tables.length;

          if (!wedding.tables[nextIndex].isFull) {
            selectedTable = nextIndex + 1;
            break;
          }
        }
      }
    });

    guestController.clear();
    focusGuestInput();
  }

  void undoLastAction() {
    if (!wedding.canUndo) return;

    setState(() {
      wedding.undo();
    });

    showMessage('رجّعنا الوضع متل ما كان!');
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, textDirection: TextDirection.rtl)),
    );
  }

  Future<void> removeGuest(int index) async {
    final currentGuests = wedding.tables[selectedTable - 1].guests;
    final name = currentGuests[index].name;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF123B45),
          title: const Text(
            'متأكّد بدك تشيل المعزوم؟',
            textDirection: TextDirection.rtl,
            style: TextStyle(color: Color(0xFFD8B982)),
          ),
          content: Text(name, style: const TextStyle(color: Color(0xFFF6F0E7))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('تراجع'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'إلغاء حجز الكرسي',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      final removedGuest = currentGuests.removeAt(index);
      final oldTableNumber = removedGuest.tableNumber;

      removedGuest.tableNumber = null;

      wedding.undoAction = () {
        currentGuests.insert(index, removedGuest);
        removedGuest.tableNumber = oldTableNumber;
      };
    });

    showMessage('صار في كرسي فاضي!');
  }

  Future<void> moveGuest(int index) async {
    final source = selectedTable - 1;
    final guest = wedding.tables[source].guests[index];

    final availableTables = <int>[];

    for (int i = 0; i < wedding.tables.length; i++) {
      if (i != source && !wedding.tables[i].isFull) {
        availableTables.add(i);
      }
    }

    if (availableTables.isEmpty) {
      showMessage('ما في مطرح بطاولة تانية!');
      return;
    }

    final target = await showDialog<int>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          backgroundColor: const Color(0xFF123B45),
          title: const Text(
            'بدنا نغيّرله مطرح؟',
            textDirection: TextDirection.rtl,
            style: TextStyle(color: Color(0xFFD8B982)),
          ),
          children: [
            for (final table in availableTables)
              SimpleDialogOption(
                onPressed: () {
                  Navigator.pop(context, table);
                },
                child: Text(
                  'طاولة ${table + 1} — '
                  '${wedding.tables[table].occupied}/${wedding.tables[table].capacity}',
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(color: Color(0xFFF6F0E7)),
                ),
              ),
          ],
        );
      },
    );

    if (!mounted || target == null) return;

    setState(() {
      wedding.tables[source].guests.remove(guest);
      wedding.tables[target].guests.add(guest);

      guest.tableNumber = wedding.tables[target].number;
      wedding.undoAction = () {
        wedding.tables[target].guests.remove(guest);
        wedding.tables[source].guests.insert(index, guest);
        guest.tableNumber = source + 1;
      };
    });

    showMessage('نقلناه عالطاولة رقم ${target + 1}!');
  }

  void closeGuestPopup() {
    guestFocusNode.unfocus();

    setState(() {
      guestPopupOpen = false;
    });
  }

  Widget guestPanel() {
    final currentGuests = wedding.tables[selectedTable - 1].guests;

    return Center(
      child: Container(
        width: 450,
        margin: const EdgeInsets.only(top: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF123B45),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFD8B982)),
        ),
        child: Column(
          children: [
            Text(
              'معازيم الطاولة $selectedTable',
              style: const TextStyle(
                fontFamily: 'ElMessiri',
                fontWeight: FontWeight.w500,
                fontSize: 25,
                color: Color(0xFFD8B982),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: guestController,
              focusNode: guestFocusNode,

              style: const TextStyle(color: Color(0xFFF6F0E7)),
              decoration: InputDecoration(
                labelText: 'اسم المعزوم الكامل',
                labelStyle: const TextStyle(color: Color(0xFFD8B982)),
                prefixIcon: const Icon(
                  Icons.person_outline,
                  color: Color(0xFFD8B982),
                ),
                filled: true,
                fillColor: const Color(0xFF0D202B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Color(0xFFD8B982),
                    width: 1.5,
                  ),
                ),
              ),
              onSubmitted: (value) {
                addGuest();
              },
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addGuest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD8B982),
                  foregroundColor: const Color(0xFF0D202B),
                  padding: const EdgeInsets.all(16),
                ),
                child: const Text(
                  'احجزله كرسي',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (currentGuests.isEmpty)
              const Text(
                'بعد ما حدا قعد عهالطاولة.',
                style: TextStyle(color: Color(0xFFC8D2D6)),
              ),

            for (int i = 0; i < currentGuests.length; i++)
              Card(
                color: const Color(0xFF0D202B),
                child: ListTile(
                  leading: const Icon(Icons.person, color: Color(0xFF27B7B2)),
                  title: Text(
                    currentGuests[i].name,
                    style: const TextStyle(color: Color(0xFFF6F0E7)),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          moveGuest(i);
                        },
                        icon: const Icon(
                          Icons.swap_horiz,
                          color: Color(0xFFD8B982),
                        ),
                        tooltip: 'نقل المعزوم',
                      ),
                      IconButton(
                        onPressed: () {
                          removeGuest(i);
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        tooltip: 'حذف المعزوم',
                      ),
                    ],
                  ), // Row
                ), // ListTile
              ), // Card
          ],
        ),
      ),
    );
  }

  Widget guestPopup() {
    return Positioned.fill(
      child: Stack(
        children: [
          ModalBarrier(
            color: Colors.black.withAlpha(180),
            dismissible: true,
            onDismiss: closeGuestPopup,
          ),

          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.95, end: 1.0),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Transform.scale(scale: value, child: child);
              },
              child: Material(
                type: MaterialType.transparency,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              onPressed: closeGuestPopup,
                              icon: const Icon(
                                Icons.close,
                                color: Color(0xFFD8B982),
                                size: 28,
                              ),
                              tooltip: 'إغلاق',
                            ),
                          ),

                          guestPanel(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget progressBar() {
    return Center(
      child: Container(
        width: 450,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF123B45),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'قديش خلّصنا؟',
                  style: TextStyle(color: Color(0xFFF6F0E7)),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    color: Color(0xFFD8B982),
                    fontSize: 22,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 12,
                    backgroundColor: const Color(0xFF0D202B),
                    color: const Color(0xFF27B7B2),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            Text(
              remaining == 0
                  ? 'كل واحد صار إلو مطرح... عرس بلا زعل! 🎉'
                  : totalSeated == 0
                  ? 'يلا نبلّش قبل ما يزعلوا!'
                  : 'شوي شوي ومنخلّص بلا زعل! 😂',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFD8B982), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget counter(
    String label,
    int value, {
    Color numberColor = const Color(0xFFD8B982),
  }) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF123B45),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text('$value', style: TextStyle(color: numberColor, fontSize: 25)),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFC8D2D6), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget tablesGrid() {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;

        final columns = width < 400
            ? (width >= 340 ? 2 : 1)
            : (width / 200).floor().clamp(1, 5).toInt();

        final cardWidth = (width / columns - 12).clamp(0.0, 200.0).toDouble();

        final rowCount = (wedding.tableCount / columns).ceil();

        return SliverFixedExtentList(
          itemExtent: 202,
          delegate: SliverChildBuilderDelegate((context, row) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (
                    int index = row * columns;
                    index < (row + 1) * columns && index < wedding.tableCount;
                    index++
                  )
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: SizedBox(
                        width: cardWidth,
                        height: 190,
                        child: TableCard(
                          number: index + 1,
                          seats: widget.seats,
                          occupied: wedding.tables[index].occupied,
                          selected: selectedTable == index + 1,
                          onTap: () {
                            if (selectedTable != index + 1) {
                              guestController.clear();
                            }

                            setState(() {
                              selectedTable = index + 1;
                              guestPopupOpen = true;
                            });

                            focusGuestInput();
                          },
                        ),
                      ),
                    ),
                ],
              ),
            );
          }, childCount: rowCount),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D202B),

      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Directionality(
              textDirection: TextDirection.rtl,
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        children: [
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: AppBar(
                              primary: false,
                              title: const Text('قاعة العرس'),
                              backgroundColor: const Color(0xFF123B45),
                              foregroundColor: const Color(0xFFD8B982),
                            ),
                          ),

                          const SizedBox(height: 15),
                          const Text(
                            'كل واحد إلو مطرح!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'ElMessiri',
                              fontWeight: FontWeight.w500,
                              fontSize: 32,
                              color: Color(0xFFF6F0E7),
                            ),
                          ),

                          const Text(
                            'اختار طاولة وبلّش وزّع المعازيم',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFFD8B982)),
                          ),

                          const SizedBox(height: 20),

                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              counter('كل المعازيم', widget.guests),

                              counter(
                                'صار عندن مطرح',
                                totalSeated,
                                numberColor: const Color(0xFF27B7B2),
                              ),

                              counter(
                                'بعدن ناطرين',
                                remaining,
                                numberColor: const Color(0xFFF6F0E7),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                          Text(
                            '${wedding.tableCount} طاولات • ${widget.seats} كراسي بكل طاولة',
                            style: const TextStyle(
                              color: Color(0xFFD8B982),
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 15),

                          progressBar(),
                          const SizedBox(height: 10),

                          TextButton.icon(
                            onPressed: wedding.canUndo ? undoLastAction : null,
                            icon: const Icon(Icons.undo),
                            label: const Text('تراجع عن آخر تعديل'),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFD8B982),
                              disabledForegroundColor: const Color(0xFF526B74),
                            ),
                          ),
                          const SizedBox(height: 15),

                          ElevatedButton.icon(
                            onPressed: () async {
                              try {
                                await exportWeddingPdf(
                                  guests: widget.guests,
                                  seats: widget.seats,
                                  guestsByTable: wedding.tables
                                      .map(
                                        (table) => table.guests
                                            .map((guest) => guest.name)
                                            .toList(),
                                      )
                                      .toList(),
                                );
                              } catch (e) {
                                if (!mounted) return;
                                showMessage(
                                  'ما زبط تحميل الملف، جرّب مرة تانية!',
                                );
                                debugPrint('$e');
                              }
                            },
                            icon: const Icon(Icons.picture_as_pdf_outlined),
                            label: const Text(
                              'Export PDF',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD8B982),
                              foregroundColor: const Color(0xFF0D202B),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 25,
                                vertical: 16,
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),
                        ],
                      ),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: tablesGrid(),
                  ),
                ],
              ),
            ), // SingleChildScrollView

            if (guestPopupOpen) guestPopup(),
          ],
        ), // Stack
      ), // SafeArea
    ); // Scaffold// Scaffold
  }
}
